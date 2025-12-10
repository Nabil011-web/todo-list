import Foundation

struct TodoItem: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    var isCompleted: Bool
    var createdAt: Date
    var priority: Priority
    var notes: String

    enum Priority: Int, Codable, CaseIterable {
        case low = 0
        case medium = 1
        case high = 2

        var label: String {
            switch self {
            case .low: return "Low"
            case .medium: return "Medium"
            case .high: return "High"
            }
        }

        var color: String {
            switch self {
            case .low: return "green"
            case .medium: return "orange"
            case .high: return "red"
            }
        }
    }

    init(id: UUID = UUID(), title: String, isCompleted: Bool = false, createdAt: Date = Date(), priority: Priority = .medium, notes: String = "") {
        self.id = id
        self.title = title
        self.isCompleted = isCompleted
        self.createdAt = createdAt
        self.priority = priority
        self.notes = notes
    }
}
