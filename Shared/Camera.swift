import Foundation

struct Camera: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var name: String
    var rtspURL: String
}
