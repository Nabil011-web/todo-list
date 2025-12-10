import SwiftUI

struct ContentView: View {
    @StateObject private var store = TodoStore()
    @State private var showingAddSheet = false
    @State private var editingTodo: TodoItem?

    var body: some View {
        NavigationSplitView {
            // Sidebar with filters
            List(selection: $store.filterOption) {
                Section("Filters") {
                    ForEach(TodoStore.FilterOption.allCases, id: \.self) { option in
                        Label {
                            HStack {
                                Text(option.rawValue)
                                Spacer()
                                Text(countForFilter(option))
                                    .foregroundColor(.secondary)
                                    .font(.caption)
                            }
                        } icon: {
                            Image(systemName: iconForFilter(option))
                        }
                        .tag(option)
                    }
                }

                Section("Sort By") {
                    Picker("Sort", selection: $store.sortOption) {
                        ForEach(TodoStore.SortOption.allCases, id: \.self) { option in
                            Text(option.rawValue).tag(option)
                        }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                }
            }
            .listStyle(.sidebar)
            .frame(minWidth: 200)
        } detail: {
            // Main content
            VStack(spacing: 0) {
                // Toolbar area
                HStack {
                    // Search field
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.secondary)
                        TextField("Search todos...", text: $store.searchText)
                            .textFieldStyle(.plain)
                        if !store.searchText.isEmpty {
                            Button(action: { store.searchText = "" }) {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.secondary)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(8)
                    .background(Color.secondary.opacity(0.1))
                    .cornerRadius(8)

                    Spacer()

                    // Stats
                    HStack(spacing: 16) {
                        Label("\(store.activeCount) active", systemImage: "circle")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Label("\(store.completedCount) done", systemImage: "checkmark.circle")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }

                    // Add button
                    Button(action: { showingAddSheet = true }) {
                        Image(systemName: "plus")
                    }
                    .keyboardShortcut("n", modifiers: .command)
                }
                .padding()

                Divider()

                // Todo list
                if store.filteredTodos.isEmpty {
                    emptyStateView
                } else {
                    ScrollView {
                        LazyVStack(spacing: 4) {
                            ForEach(store.filteredTodos) { todo in
                                TodoRowView(
                                    todo: todo,
                                    onToggle: { store.toggleCompletion(todo) },
                                    onDelete: { store.deleteTodo(todo) }
                                )
                                .contextMenu {
                                    Button("Edit") {
                                        editingTodo = todo
                                    }
                                    Button(todo.isCompleted ? "Mark as Active" : "Mark as Completed") {
                                        store.toggleCompletion(todo)
                                    }
                                    Divider()
                                    Button("Delete", role: .destructive) {
                                        store.deleteTodo(todo)
                                    }
                                }
                                .onTapGesture(count: 2) {
                                    editingTodo = todo
                                }
                            }
                        }
                        .padding()
                    }
                }

                // Footer with clear completed button
                if store.completedCount > 0 {
                    Divider()
                    HStack {
                        Spacer()
                        Button("Clear Completed (\(store.completedCount))") {
                            store.clearCompleted()
                        }
                        .buttonStyle(.link)
                        .font(.caption)
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                }
            }
            .frame(minWidth: 400, minHeight: 300)
        }
        .sheet(isPresented: $showingAddSheet) {
            AddTodoView(store: store)
        }
        .sheet(item: $editingTodo) { todo in
            AddTodoView(store: store, editingTodo: todo)
        }
        .navigationTitle("MacTodo")
    }

    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: emptyStateIcon)
                .font(.system(size: 48))
                .foregroundColor(.secondary)
            Text(emptyStateMessage)
                .font(.headline)
                .foregroundColor(.secondary)
            if store.filterOption == .all && store.searchText.isEmpty {
                Button("Add Your First Todo") {
                    showingAddSheet = true
                }
            }
            Spacer()
        }
    }

    private var emptyStateIcon: String {
        if !store.searchText.isEmpty {
            return "magnifyingglass"
        }
        switch store.filterOption {
        case .all:
            return "checklist"
        case .active:
            return "circle"
        case .completed:
            return "checkmark.circle"
        }
    }

    private var emptyStateMessage: String {
        if !store.searchText.isEmpty {
            return "No todos match your search"
        }
        switch store.filterOption {
        case .all:
            return "No todos yet"
        case .active:
            return "No active todos"
        case .completed:
            return "No completed todos"
        }
    }

    private func iconForFilter(_ filter: TodoStore.FilterOption) -> String {
        switch filter {
        case .all: return "tray.full"
        case .active: return "circle"
        case .completed: return "checkmark.circle"
        }
    }

    private func countForFilter(_ filter: TodoStore.FilterOption) -> String {
        switch filter {
        case .all: return "\(store.todos.count)"
        case .active: return "\(store.activeCount)"
        case .completed: return "\(store.completedCount)"
        }
    }
}

#Preview {
    ContentView()
}
