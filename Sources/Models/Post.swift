import Foundation

enum PostType: String, Codable {
    case text
    case image
    case video
    // Add more post types as needed
}

struct Post: Codable, Identifiable {
    let id: String
    let user: User
    let type: PostType
    let content: String
    let mediaURL: String?
    let timestamp: Date
    var isLiked: Bool = false
    var likeCount: Int
    var commentCount: Int
    
    enum CodingKeys: String, CodingKey {
        case id
        case user
        case type
        case content
        case mediaURL
        case timestamp
        case likeCount
        case commentCount
    }
}

// MARK: - Mock Data
#if DEBUG
extension Post {
    static var mockPosts: [Post] {
        [
            Post(
                id: "post_001",
                user: User(id: "user_01", name: "Ashirwad", avatar: "https://picsum.photos/200"),
                type: .image,
                content: "Exploring the MVVM architecture in iOS!",
                mediaURL: "https://picsum.photos/800/1000",
                timestamp: Date(),
                likeCount: 42,
                commentCount: 7
            ),
            Post(
                id: "post_002",
                user: User(id: "user_02", name: "iOS Developer", avatar: "https://picsum.photos/201"),
                type: .video,
                content: "Check out this cool video!",
                mediaURL: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4",
                timestamp: Date().addingTimeInterval(-3600),
                likeCount: 128,
                commentCount: 24
            )
        ]
    }
}
#endif
