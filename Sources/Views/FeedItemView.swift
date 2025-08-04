import SwiftUI
import AVKit

struct FeedItemView: View {
    @StateObject private var imageLoader = ImageLoader()
    @State private var isImageExpanded = false
    @State private var player: AVPlayer?
    let post: Post
    let onLikeTapped: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Header with user info
            HStack {
                if let url = URL(string: post.user.avatar) {
                    AsyncImage(url: url) { image in
                        image
                            .resizable()
                            .scaledToFill()
                    } placeholder: {
                        ProgressView()
                    }
                    .frame(width: 40, height: 40)
                    .clipShape(Circle())
                }
                
                VStack(alignment: .leading) {
                    Text(post.user.name)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                    
                    Text(post.timestamp, style: .relative) + Text(" ago")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                Button(action: {}) {
                    Image(systemName: "ellipsis")
                        .foregroundColor(.primary)
                }
            }
            .padding(.horizontal)
            .padding(.top, 8)
            
            // Post content
            if !post.content.isEmpty {
                Text(post.content)
                    .font(.body)
                    .lineLimit(nil)
                    .padding(.horizontal)
            }
            
            // Media content
            if let mediaURL = post.mediaURL, let url = URL(string: mediaURL) {
                if post.type == .image {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFit()
                                .onTapGesture {
                                    isImageExpanded = true
                                }
                        case .failure(_):
                            Image(systemName: "photo")
                                .resizable()
                                .scaledToFit()
                                .foregroundColor(.gray)
                        case .empty:
                            ProgressView()
                                .frame(maxWidth: .infinity)
                                .frame(height: 300)
                        @unknown default:
                            EmptyView()
                        }
                    }
                } else if post.type == .video {
                    VideoPlayer(player: player)
                        .frame(height: 300)
                        .onAppear {
                            player = AVPlayer(url: url)
                            player?.isMuted = true
                            player?.play()
                        }
                        .onDisappear {
                            player?.pause()
                            player = nil
                        }
                }
            }
            
            // Action buttons
            HStack(spacing: 16) {
                Button(action: onLikeTapped) {
                    Image(systemName: post.isLiked ? "heart.fill" : "heart")
                        .foregroundColor(post.isLiked ? .red : .primary)
                }
                
                Button(action: {}) {
                    Image(systemName: "bubble.right")
                }
                
                Button(action: {}) {
                    Image(systemName: "paperplane")
                }
                
                Spacer()
                
                Button(action: {}) {
                    Image(systemName: "bookmark")
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 4)
            
            // Likes and comments
            VStack(alignment: .leading, spacing: 4) {
                if post.likeCount > 0 {
                    Text("\(post.likeCount) likes")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                }
                
                if post.commentCount > 0 {
                    Text("View all \(post.commentCount) comments")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 8)
        }
        .padding(.vertical, 8)
        .background(Color(.systemBackground))
        .sheet(isPresented: $isImageExpanded) {
            if let mediaURL = post.mediaURL, let url = URL(string: mediaURL) {
                AsyncImage(url: url) { phase in
                    if let image = phase.image {
                        image
                            .resizable()
                            .scaledToFit()
                    }
                }
            }
        }
    }
}

// Helper class for image loading
class ImageLoader: ObservableObject {
    @Published var image: UIImage?
    private var cancellable: AnyCancellable?
    
    func load(from url: URL) {
        cancellable = URLSession.shared.dataTaskPublisher(for: url)
            .map { UIImage(data: $0.data) }
            .replaceError(with: nil)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] in self?.image = $0 }
    }
}

#if DEBUG
struct FeedItemView_Previews: PreviewProvider {
    static var previews: some View {
        FeedItemView(post: Post.mockPosts[0], onLikeTapped: {})
            .previewLayout(.sizeThatFits)
    }
}
#endif
