import Foundation

struct User: Codable, Identifiable {
    let id: String
    let name: String
    let avatar: String
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case avatar
    }
}
