import Foundation

struct Debt: Identifiable, Codable {
    var id: UUID = UUID()
    var name: String
    var balance: Double
    var rate: Double
}
