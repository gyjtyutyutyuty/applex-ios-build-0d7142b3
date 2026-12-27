import AppIntents
import SwiftUI
import WidgetKit

/// Control Center entries. `OpenURLIntent` brings APPLEX IOS to the front and
/// hands the deep link to the app's `onOpenURL`, so the foreground process runs
/// the same `PatchRunner` path as the button. Nothing is applied from the
/// extension.
@available(iOS 18.0, *)
private enum ControlLink {
    static let holo = URL(string: "applex://patch/holo-blue")!
    static let aim = URL(string: "applex://patch/drag")!
    static let restore = URL(string: "applex://restore/holo-blue")!
}

@available(iOS 18.0, *)
struct ApplyHoloControl: ControlWidget {
    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: "com.applex.external.control.holo") {
            ControlWidgetButton(action: OpenURLIntent(ControlLink.holo)) {
                Label("HOLO BLUE", systemImage: "bolt.shield.fill")
            }
        }
        .displayName("Aplicar HOLO BLUE")
        .description("Abre APPLEX IOS y aplica el parche HOLO BLUE.")
    }
}

@available(iOS 18.0, *)
struct ApplyAimControl: ControlWidget {
    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: "com.applex.external.control.aim") {
            ControlWidgetButton(action: OpenURLIntent(ControlLink.aim)) {
                Label("AIM DRAG", systemImage: "scope")
            }
        }
        .displayName("Aplicar AIM DRAG")
        .description("Abre APPLEX IOS y aplica el parche AIM DRAG.")
    }
}

@available(iOS 18.0, *)
struct RestoreHoloControl: ControlWidget {
    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: "com.applex.external.control.restore") {
            ControlWidgetButton(action: OpenURLIntent(ControlLink.restore)) {
                Label("Restaurar", systemImage: "arrow.uturn.backward.circle.fill")
            }
        }
        .displayName("Restaurar HOLO BLUE")
        .description("Abre APPLEX IOS y devuelve los archivos originales.")
    }
}
