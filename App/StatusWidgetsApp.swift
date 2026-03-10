import SwiftUI
import WidgetKit

@main
struct StatusWidgetsApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .onOpenURL { url in
                    // Widget tapped — app opens to settings
                    // URL: statuswidgets://settings
                }
        }
        .windowResizability(.contentSize)
    }
}
