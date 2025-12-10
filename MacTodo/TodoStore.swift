import Foundation
import SwiftUI

@MainActor
class TodoStore: ObservableObject {
    @Published var todos: [TodoItem] = []
    @Published var searchText: String = ""
    @Published var filterOption: FilterOption = .all

    enum FilterOption: String, CaseIterable {
        case all = "All"
        case active = "Active"
        case completed = "Completed"
    }

    enum SortOption: String, CaseIterable {
        case dateCreated = "Date Created"
        case priority = "Priority"
        case alphabetical = "Alphabetical"
    }

    @Published var sortOption: SortOption = .dateCreated

    private let saveKey = "MacTodoItems"

    var filteredTodos: [TodoItem] {
        var result = todos

        // Apply search filter
        if !searchText.isEmpty {
            result = result.filter { $0.title.localizedCaseInsensitiveContains(searchText) }
        }

        // Apply completion filter
        switch filterOption {
        case .all:
            break
        case .active:
            result = result.filter { !$0.isCompleted }
        case .completed:
            result = result.filter { $0.isCompleted }
        }

        // Apply sorting
        switch sortOption {
        case .dateCreated:
            result.sort { $0.createdAt > $1.createdAt }
        case .priority:
            result.sort { $0.priority.rawValue > $1.priority.rawValue }
        case .alphabetical:
            result.sort { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
        }

        return result
    }

    var completedCount: Int {
        todos.filter { $0.isCompleted }.count
    }

    var activeCount: Int {
        todos.filter { !$0.isCompleted }.count
    }

    init() {
        loadTodos()
    }

    func addTodo(_ todo: TodoItem) {
        todos.append(todo)
        saveTodos()
    }

    func deleteTodo(_ todo: TodoItem) {
        todos.removeAll { $0.id == todo.id }
        saveTodos()
    }

    func deleteTodos(at offsets: IndexSet) {
        let todosToDelete = offsets.map { filteredTodos[$0] }
        for todo in todosToDelete {
            todos.removeAll { $0.id == todo.id }
        }
        saveTodos()
    }

    func toggleCompletion(_ todo: TodoItem) {
        if let index = todos.firstIndex(where: { $0.id == todo.id }) {
            todos[index].isCompleted.toggle()
            saveTodos()
        }
    }

    func updateTodo(_ todo: TodoItem) {
        if let index = todos.firstIndex(where: { $0.id == todo.id }) {
            todos[index] = todo
            saveTodos()
        }
    }

    func clearCompleted() {
        todos.removeAll { $0.isCompleted }
        saveTodos()
    }

    private func saveTodos() {
        if let encoded = try? JSONEncoder().encode(todos) {
            UserDefaults.standard.set(encoded, forKey: saveKey)
        }
    }

    private func loadTodos() {
        if let data = UserDefaults.standard.data(forKey: saveKey),
           let decoded = try? JSONDecoder().decode([TodoItem].self, from: data) {
            todos = decoded
        }
    }
}
