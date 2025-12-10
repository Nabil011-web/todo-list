import SwiftUI

struct AddTodoView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var store: TodoStore

    @State private var title: String = ""
    @State private var notes: String = ""
    @State private var priority: TodoItem.Priority = .medium

    var editingTodo: TodoItem?

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text(editingTodo == nil ? "New Todo" : "Edit Todo")
                    .font(.headline)
                Spacer()
                Button("Cancel") {
                    dismiss()
                }
                .keyboardShortcut(.escape)
            }
            .padding()

            Divider()

            // Form
            Form {
                TextField("Title", text: $title)
                    .textFieldStyle(.roundedBorder)

                Picker("Priority", selection: $priority) {
                    ForEach(TodoItem.Priority.allCases, id: \.self) { priority in
                        HStack {
                            Circle()
                                .fill(colorForPriority(priority))
                                .frame(width: 8, height: 8)
                            Text(priority.label)
                        }
                        .tag(priority)
                    }
                }

                VStack(alignment: .leading) {
                    Text("Notes")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    TextEditor(text: $notes)
                        .frame(height: 80)
                        .font(.body)
                        .overlay(
                            RoundedRectangle(cornerRadius: 4)
                                .stroke(Color.secondary.opacity(0.3), lineWidth: 1)
                        )
                }
            }
            .formStyle(.grouped)
            .padding()

            Divider()

            // Footer
            HStack {
                Spacer()
                Button(editingTodo == nil ? "Add Todo" : "Save Changes") {
                    saveTodo()
                }
                .keyboardShortcut(.return)
                .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .padding()
        }
        .frame(width: 400, height: 350)
        .onAppear {
            if let todo = editingTodo {
                title = todo.title
                notes = todo.notes
                priority = todo.priority
            }
        }
    }

    private func saveTodo() {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTitle.isEmpty else { return }

        if let existingTodo = editingTodo {
            var updatedTodo = existingTodo
            updatedTodo.title = trimmedTitle
            updatedTodo.notes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
            updatedTodo.priority = priority
            store.updateTodo(updatedTodo)
        } else {
            let newTodo = TodoItem(
                title: trimmedTitle,
                priority: priority,
                notes: notes.trimmingCharacters(in: .whitespacesAndNewlines)
            )
            store.addTodo(newTodo)
        }

        dismiss()
    }

    private func colorForPriority(_ priority: TodoItem.Priority) -> Color {
        switch priority {
        case .low: return .green
        case .medium: return .orange
        case .high: return .red
        }
    }
}

#Preview {
    AddTodoView(store: TodoStore())
}
