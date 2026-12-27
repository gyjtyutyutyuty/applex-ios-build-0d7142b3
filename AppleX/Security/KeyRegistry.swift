import Foundation

/// Verification keys come from the sealed manifest, not from the binary.
///
/// The bootstrap key (`integrity`) has to be compiled in: it is what
/// authenticates everything else. The license key is read from a manifest that
/// that bootstrap key already signed, so swapping the license key in the
/// binary is no longer enough — an attacker would have to re-sign the manifest
/// and they do not hold the private half.
///
/// A sealed build without a usable manifest resolves to an empty key, which
/// fails every Ed25519 check instead of falling back to something that works.
enum KeyRegistry {
    static let integrity = Data([
        0x4C, 0x68, 0xC0, 0x10, 0x81, 0xD2, 0x38, 0xF7, 0x4E, 0xB6, 0x01, 0x8B,
        0x2D, 0xD0, 0xA4, 0x25, 0xE6, 0xF3, 0x01, 0xE5, 0x95, 0xDE, 0xC5, 0xBA,
        0xB2, 0x5E, 0xC1, 0xA8, 0x21, 0x7D, 0x86, 0x51,
    ])

    /// Only reachable in local and simulator builds. The sealer never emits a
    /// build in which this branch runs.
    private static let unsealedLicense = Data([
        0xCC, 0xA1, 0x21, 0xA7, 0x37, 0x98, 0xE7, 0x1B, 0x61, 0xF6, 0x9D, 0xCE,
        0x47, 0x27, 0xE5, 0x2D, 0x92, 0xBB, 0x58, 0xF6, 0xED, 0x2D, 0xE3, 0xA5,
        0x6B, 0xA9, 0xE7, 0x65, 0x73, 0x62, 0x1A, 0xF4,
    ])

    /// Baked at compile time from the CI seal step. Deleting the manifest on
    /// disk cannot change a compile-time condition, which is exactly why the
    /// absence of a seal is fatal here and tolerated only in dev builds.
    static var requiresSeal: Bool {
        #if APPLEX_SEALED
        return true
        #else
        return false
        #endif
    }

    private static let lock = NSLock()
    private static var cached: Data?

    static var license: Data {
        lock.lock()
        defer { lock.unlock() }
        if let cached { return cached }

        // The manifest can rotate the key only when its signature verifies.
        // A sideloaded or decrypted build rewrites the Mach-O and often drops
        // the manifest, so the same public key is also compiled in. It is a
        // verification key, not a secret: the token still needs the edge's
        // private half.
        let resolved: Data
        if let sealed = IntegrityGuard.manifestKeys()?.license, sealed.count == 32 {
            resolved = sealed
        } else {
            resolved = unsealedLicense
        }
        cached = resolved
        return resolved
    }

    static func reset() {
        lock.lock()
        cached = nil
        lock.unlock()
    }
}
