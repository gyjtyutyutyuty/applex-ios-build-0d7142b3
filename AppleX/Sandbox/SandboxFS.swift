import Darwin
import Foundation

/// Filesystem access after a grant from whichever backend is active.
///
/// POSIX only. A sandbox extension is consumed for a vnode, so `open`,
/// `readdir` and `mkdirat` are the calls that carry the token. Foundation's
/// path helpers re-resolve through its own layers and are the first thing a
/// container extension refuses, which is why a directory with a valid token
/// used to list as empty and every container lookup failed.
enum SandboxFS {
    struct Entry {
        let name: String
        let path: String
        let isDirectory: Bool
        let size: Int
    }

    static func isWritable(_ path: String) -> Bool {
        let clean = normalised(path)
        var st = stat()
        guard lstat(clean, &st) == 0 else { return false }
        // faccessat(W_OK) ignores the sandbox extension: with a stale token it
        // reports writable while open still fails EACCES. A real create/open is
        // the only proof that can be trusted here.
        if isDirectory(st.st_mode) {
            let probe = clean + "/.applex-wprobe-" + UUID().uuidString
            let fd = open(probe, O_WRONLY | O_CREAT | O_EXCL | O_CLOEXEC, 0o600)
            guard fd >= 0 else { return false }
            close(fd)
            _ = unlink(probe)
            return true
        }
        let fd = open(clean, O_WRONLY | O_CLOEXEC)
        guard fd >= 0 else { return false }
        close(fd)
        return true
    }

    static func exists(_ path: String) -> Bool {
        let clean = normalised(path)
        var st = stat()
        if lstat(clean, &st) == 0 { return true }
        let fd = open(clean, O_RDONLY | O_NONBLOCK | O_CLOEXEC)
        guard fd >= 0 else { return false }
        close(fd)
        return true
    }

    static func list(_ path: String) -> [Entry] {
        let clean = normalised(path)
        let fd = open(clean, O_RDONLY | O_DIRECTORY | O_CLOEXEC)
        guard fd >= 0 else { return [] }
        guard let dir = fdopendir(fd) else {
            close(fd)
            return []
        }
        defer { closedir(dir) }

        let handle = dirfd(dir)
        var entries: [Entry] = []
        while let raw = readdir(dir) {
            // Copy the field once: taking a pointer to the tuple while also
            // reading its size trips exclusivity.
            let name = withUnsafeBytes(of: raw.pointee.d_name) { buffer -> String in
                String(decoding: buffer.prefix { $0 != 0 }, as: UTF8.self)
            }
            guard !name.isEmpty, name != ".", name != ".." else { continue }

            var st = stat()
            let hasStat = name.withCString { fstatat(handle, $0, &st, AT_SYMLINK_NOFOLLOW) } == 0
            let full = (clean as NSString).appendingPathComponent(name)
            entries.append(
                Entry(
                    name: name,
                    path: full,
                    isDirectory: hasStat && isDirectory(st.st_mode),
                    size: hasStat ? Int(st.st_size) : 0
                )
            )
        }
        return entries.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    static func read(_ path: String, limit: Int = 1 << 20) -> Data? {
        let clean = normalised(path)
        let fd = open(clean, O_RDONLY | O_CLOEXEC)
        guard fd >= 0 else { return nil }
        defer { close(fd) }

        let cap = max(1, limit)
        var data = Data()
        data.reserveCapacity(min(cap, 1 << 16))
        var buffer = [UInt8](repeating: 0, count: 64 * 1024)

        while data.count < cap {
            let want = min(buffer.count, cap - data.count)
            let got = buffer.withUnsafeMutableBytes { raw -> Int in
                guard let base = raw.baseAddress else { return 0 }
                return Darwin.read(fd, base, want)
            }
            if got <= 0 { break }
            data.append(contentsOf: buffer[0..<got])
            if got < want { break }
        }
        return data
    }

    @discardableResult
    /// Copy-on-write copy on APFS. The backup must never pay a byte copy of
    /// a large game file on the first apply.
    static func clone(from source: String, to destination: String) -> Bool {
        let src = normalised(source)
        let dst = normalised(destination)
        guard !src.isEmpty, !dst.isEmpty else { return false }
        return clonefile(src, dst, 0) == 0
    }

    /// Writes every byte, returning 0 on success or the errno that stopped it.
    private static func writeAll(_ data: Data, to fd: Int32) -> Int32 {
        guard !data.isEmpty else { return 0 }
        let result: Int32 = data.withUnsafeBytes { raw in
            guard let base = raw.baseAddress else { return EIO }
            var offset = 0
            while offset < raw.count {
                let wrote = Darwin.write(fd, base.advanced(by: offset), raw.count - offset)
                if wrote <= 0 {
                    return errno == 0 ? EIO : errno
                }
                offset += wrote
            }
            return 0
        }
        return result
    }

    static func write(_ data: Data, to path: String) -> Bool {
        let clean = normalised(path)
        let parent = (clean as NSString).deletingLastPathComponent
        guard createDirectory(parent) else { return false }

        // The caller already holds a grant for the container. Asking again on
        // every write was one containermanagerd round-trip per file; only a
        // refused open, which means the token does not cover this parent, has
        // to pay for one.
        var fd = open(clean, O_WRONLY | O_CREAT | O_TRUNC | O_CLOEXEC, 0o644)
        var grant: Int64 = -1
        if fd < 0, errno == EACCES || errno == EPERM {
            // Hold the token until open returns; releasing before the syscall
            // revokes the very access being requested.
            grant = SandboxAccess.grant(parent)
            if grant >= 0 {
                fd = open(clean, O_WRONLY | O_CREAT | O_TRUNC | O_CLOEXEC, 0o644)
            }
        }
        defer {
            if grant >= 0 { SandboxAccess.release(grant) }
        }
        guard fd >= 0 else { return false }
        defer { close(fd) }
        guard !data.isEmpty else { return true }

        let ok: Bool = data.withUnsafeBytes { raw in
            guard let base = raw.baseAddress else { return false }
            var offset = 0
            while offset < raw.count {
                let wrote = Darwin.write(fd, base.advanced(by: offset), raw.count - offset)
                if wrote <= 0 { return false }
                offset += wrote
            }
            return true
        }
        guard ok else { return false }
        _ = fsync(fd)
        return true
    }

    /// Same write shape as TryStore's `atomicWrite`: a staging file next to
    /// the target, the original's permissions and data-protection class
    /// carried over, one synchronise, then `rename`. The live file is never
    /// truncated, and the rename is atomic on APFS. A refused open or rename
    /// means the token does not cover this parent, so it is granted once and
    /// the step is retried.
    static func replace(_ data: Data, at path: String) -> Bool {
        let clean = normalised(path)
        let parent = (clean as NSString).deletingLastPathComponent
        guard createDirectory(parent) else {
            Diagnostics.log(.sandbox, "replace: no se pudo crear la carpeta \(parent)")
            return false
        }

        var mode: mode_t = 0o644
        var info = stat()
        if lstat(clean, &info) == 0 {
            mode = info.st_mode & 0o7777
        }

        func attempt(granted: Bool) -> Int32 {
            var grant: Int64 = -1
            if granted {
                grant = SandboxAccess.grant(parent)
                guard grant >= 0 else {
                    NSLog("[applex] replace grant fallo path=%@ handle=%lld reason=%@", parent, grant, SandboxAccess.lastErrorText())
                    Diagnostics.log(.sandbox, "replace: grant \(parent) falló handle=\(grant) \(SandboxAccess.lastErrorText())")
                    return EACCES
                }
            }
            defer {
                if grant >= 0 { SandboxAccess.release(grant) }
            }
            let staging = parent + "/.applex-patch-" + UUID().uuidString
            let fd = open(staging, O_WRONLY | O_CREAT | O_TRUNC | O_CLOEXEC, mode)
            guard fd >= 0 else {
                let failure = errno == 0 ? EIO : errno
                Diagnostics.log(.sandbox, "replace: open staging falló path=\(staging) errno=\(failure) (\(String(cString: strerror(failure)))) grant=\(grant)")
                return failure
            }
            let written = writeAll(data, to: fd)
            if written != 0 {
                close(fd)
                _ = remove(staging)
                Diagnostics.log(.sandbox, "replace: write falló path=\(staging) errno=\(written) (\(String(cString: strerror(written))))")
                return written
            }
            _ = fsync(fd)
            close(fd)

            guard rename(staging, clean) == 0 else {
                let failure = errno == 0 ? EIO : errno
                _ = remove(staging)
                Diagnostics.log(.sandbox, "replace: rename falló \(staging) → \(clean) errno=\(failure) (\(String(cString: strerror(failure))))")
                return failure
            }
            return 0
        }

        var code = attempt(granted: false)
        if code == 0 { return true }
        NSLog("[applex] replace sin token path=%@ errno=%d", clean, code)
        Diagnostics.log(.sandbox, "replace: sin token falló path=\(clean) errno=\(code) (\(String(cString: strerror(code))))")
        // A refusal cached while the folder did not exist must not poison the
        // retry now that mkdir created it.
        SandboxAccess.resetNegatives()
        code = attempt(granted: true)
        if code == 0 { return true }
        NSLog("[applex] replace con token path=%@ errno=%d", clean, code)
        Diagnostics.log(.sandbox, "replace: con token falló path=\(clean) errno=\(code) (\(String(cString: strerror(code))))")

        // Some cache directories refuse the sibling staging rename while still
        // accepting a direct rewrite. The digest check after replace is what
        // proves the file, so losing atomicity here beats refusing the patch.
        SandboxAccess.resetNegatives()
        let directGrant = SandboxAccess.grant(parent)
        if directGrant < 0 {
            NSLog("[applex] replace directo grant fallo path=%@ handle=%lld reason=%@", parent, directGrant, SandboxAccess.lastErrorText())
            Diagnostics.log(.sandbox, "replace: grant directo \(parent) falló handle=\(directGrant) \(SandboxAccess.lastErrorText())")
        }
        defer {
            if directGrant >= 0 { SandboxAccess.release(directGrant) }
        }
        let direct = open(clean, O_WRONLY | O_CREAT | O_TRUNC | O_CLOEXEC, mode)
        guard direct >= 0 else {
            let failure = errno == 0 ? EIO : errno
            NSLog("[applex] replace directo path=%@ errno=%d", clean, failure)
            Diagnostics.log(.sandbox, "replace: directo falló path=\(clean) errno=\(failure) (\(String(cString: strerror(failure))))")
            return false
        }
        let written = writeAll(data, to: direct)
        if written != 0 {
            close(direct)
            NSLog("[applex] replace directo escritura path=%@ errno=%d", clean, written)
            Diagnostics.log(.sandbox, "replace: directo escritura falló path=\(clean) errno=\(written)")
            return false
        }
        _ = fsync(direct)
        close(direct)
        return true
    }

    /// Creates the exact path first, then falls back to the mkdirat walk only
    /// when the extension does not cover a parent.
    @discardableResult
    static func createDirectory(_ path: String) -> Bool {
        let clean = normalised(path)
        guard clean != "/", !clean.isEmpty else { return true }

        var st = stat()
        if lstat(clean, &st) == 0 { return isDirectory(st.st_mode) }

        // A container extension covers the target path; walking from `/`
        // re-opens components the extension does not cover and is what made
        // 26.5 return "no se pudo crear la carpeta" on folders that already
        // exist. Try the exact path first and treat EEXIST as success.
        if mkdir(clean, 0o755) == 0 { return true }
        if errno == EEXIST { return true }

        let parent = (clean as NSString).deletingLastPathComponent
        guard parent != clean, !parent.isEmpty else { return false }

        // Create the parent before asking for a grant. Asking the daemon for
        // a folder that does not exist yet refused it and cached that refusal
        // for 45 seconds, poisoning every later grant for the same path.
        guard createDirectory(parent) else { return false }

        let parentGrant = SandboxAccess.grant(parent)
        defer {
            if parentGrant >= 0 { SandboxAccess.release(parentGrant) }
        }
        if mkdir(clean, 0o755) == 0 { return true }
        let mkdirErrno = errno
        if mkdirErrno == EEXIST { return true }

        // Last resort: the mkdirat walk, for the cases where the grant only
        // covers `/` traversal.
        var fd = open("/", O_RDONLY | O_DIRECTORY | O_CLOEXEC)
        if fd >= 0 {
            var ok = true
            for part in clean.split(separator: "/").map(String.init) {
                var child = part.withCString {
                    openat(fd, $0, O_RDONLY | O_DIRECTORY | O_CLOEXEC)
                }
                if child < 0 {
                    let made = part.withCString { mkdirat(fd, $0, 0o755) }
                    if made != 0 && errno != EEXIST {
                        ok = false
                        break
                    }
                    child = part.withCString {
                        openat(fd, $0, O_RDONLY | O_DIRECTORY | O_CLOEXEC)
                    }
                }
                close(fd)
                if child < 0 {
                    ok = false
                    fd = -1
                    break
                }
                fd = child
            }
            if fd >= 0 { close(fd) }
            if ok { return true }
        }
        NSLog(
            "[applex] mkdir fallo path=%@ errno=%d (%@) grant=%lld reason=%@",
            clean,
            mkdirErrno,
            String(cString: strerror(mkdirErrno)),
            parentGrant,
            SandboxAccess.lastErrorText()
        )
        return false
    }

    @discardableResult
    static func remove(_ path: String) -> Bool {
        let clean = normalised(path)
        let parent = (clean as NSString).deletingLastPathComponent
        if unlink(clean) == 0 { return true }
        if errno == ENOENT { return true }
        var grant: Int64 = -1
        if errno == EACCES || errno == EPERM {
            grant = SandboxAccess.grant(parent)
        }
        defer {
            if grant >= 0 { SandboxAccess.release(grant) }
        }
        if unlink(clean) == 0 { return true }
        return rmdir(clean) == 0
    }

    private static func isDirectory(_ mode: mode_t) -> Bool {
        (mode & mode_t(S_IFMT)) == mode_t(S_IFDIR)
    }

    private static func normalised(_ path: String) -> String {
        var clean = (path as NSString).standardizingPath
        if clean.hasSuffix("/") && clean.count > 1 {
            clean.removeLast()
        }
        return clean
    }
}
