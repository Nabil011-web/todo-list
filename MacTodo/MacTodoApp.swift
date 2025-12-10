import SwiftUI

@main
struct MacTodoApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .windowStyle(.automatic)
        .defaultSize(width: 800, height: 600)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("New Todo") {
                    NotificationCenter.default.post(name: .addNewTodo, object: nil)
                }
                .keyboardShortcut("n", modifiers: .command)
            }
        }

        #if os(macOS)
        Settings {
            SettingsView()
        }
        #endif
    }
}

extension Notification.Name {
    static let addNewTodo = Notification.Name("addNewTodo")
}

struct SettingsView: View {
    @AppStorage("showCompletedTodos") private var showCompletedTodos = true

    var body: some View {
        Form {
            Toggle("Show completed todos by default", isOn: $showCompletedTodos)
        }
        .padding()
        .frame(width: 350, height: 100)
    }
}
