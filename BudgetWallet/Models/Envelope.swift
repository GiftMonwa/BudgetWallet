import Foundation

struct Envelope: Identifiable, Codable {
    var id: UUID = UUID()
    var name: String
    var allocated: Double
    var spent: Double = 0

    var remaining: Double { allocated - spent }
    var isOver: Bool { remaining < 0 }
    var progress: Double {
        guard allocated > 0 else { return 0 }
        return min(1.0, spent / allocated)
    }
}
