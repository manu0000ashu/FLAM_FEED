import Foundation
import Combine

class FeedViewModel: ObservableObject {
    @Published private(set) var posts: [Post] = []
    @Published private(set) var isLoading = false
    @Published private(set) var error: APIError?
    @Published var hasMoreData = true
    
    private let feedService: FeedServiceProtocol
    private var currentPage = 1
    private let pageSize = 5
    private var cancellables = Set<AnyCancellable>()
    
    init(feedService: FeedServiceProtocol = MockFeedService()) {
        self.feedService = feedService
    }
    
    func fetchFeed(refreshing: Bool = false) {
        guard !isLoading else { return }
        
        if refreshing {
            currentPage = 1
            hasMoreData = true
        }
        
        isLoading = true
        error = nil
        
        feedService.fetchFeed(page: currentPage, pageSize: pageSize)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    if case .failure(let error) = completion {
                        self?.error = error
                    }
                },
                receiveValue: { [weak self] newPosts in
                    guard let self = self else { return }
                    
                    if refreshing {
                        self.posts = newPosts
                    } else {
                        self.posts.append(contentsOf: newPosts)
                    }
                    
                    self.hasMoreData = !newPosts.isEmpty
                    if !newPosts.isEmpty {
                        self.currentPage += 1
                    }
                }
            )
            .store(in: &cancellables)
    }
    
    func refresh() {
        fetchFeed(refreshing: true)
    }
    
    func toggleLike(for postId: String) {
        if let index = posts.firstIndex(where: { $0.id == postId }) {
            var post = posts[index]
            post.isLiked.toggle()
            post.likeCount += post.isLiked ? 1 : -1
            posts[index] = post
        }
    }
    
    func loadMoreContentIfNeeded(currentItem item: Post?) {
        guard let item = item else {
            fetchFeed()
            return
        }
        
        let thresholdIndex = posts.index(posts.endIndex, offsetBy: -2)
        if posts.firstIndex(where: { $0.id == item.id }) == thresholdIndex {
            fetchFeed()
        }
    }
}
