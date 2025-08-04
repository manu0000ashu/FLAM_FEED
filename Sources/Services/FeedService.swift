import Foundation
import Combine

enum APIError: Error {
    case invalidURL
    case requestFailed(Error)
    case invalidResponse
    case decodingFailed(Error)
}

protocol FeedServiceProtocol {
    func fetchFeed(page: Int, pageSize: Int) -> AnyPublisher<[Post], APIError>
}

class MockFeedService: FeedServiceProtocol {
    private let mockData: [Post]
    
    init() {
        // Initialize with mock data
        self.mockData = Post.mockPosts
    }
    
    func fetchFeed(page: Int, pageSize: Int) -> AnyPublisher<[Post], APIError> {
        // Simulate network delay
        let delay = Double.random(in: 0.5...1.5)
        
        return Future<[Post], APIError> { promise in
            DispatchQueue.global().asyncAfter(deadline: .now() + delay) {
                // Simulate pagination
                let startIndex = (page - 1) * pageSize
                let endIndex = min(startIndex + pageSize, self.mockData.count)
                
                if startIndex < self.mockData.count {
                    let posts = Array(self.mockData[startIndex..<endIndex])
                    promise(.success(posts))
                } else {
                    promise(.success([]))
                }
            }
        }
        .eraseToAnyPublisher()
    }
}

// MARK: - Real API Implementation (for future use)
class FeedService: FeedServiceProtocol {
    private let baseURL = "https://api.example.com/feed"
    
    func fetchFeed(page: Int, pageSize: Int) -> AnyPublisher<[Post], APIError> {
        // Implementation for real API calls
        // This is a placeholder for future implementation
        return Empty<[Post], APIError>().eraseToAnyPublisher()
    }
}
