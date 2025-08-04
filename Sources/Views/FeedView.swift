import SwiftUI

struct FeedView: View {
    @StateObject private var viewModel = FeedViewModel()
    @State private var isRefreshing = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(viewModel.posts) { post in
                        FeedItemView(post: post) {
                            viewModel.toggleLike(for: post.id)
                        }
                        .onAppear {
                            viewModel.loadMoreContentIfNeeded(currentItem: post)
                        }
                        .padding(.vertical, 8)
                        .background(Color(.systemBackground))
                    }
                    
                    if viewModel.isLoading && !isRefreshing {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                            .padding()
                    }
                }
                .background(Color(.systemGray6))
            }
            .refreshable {
                await refresh()
            }
            .navigationTitle("Social Feed")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                if viewModel.posts.isEmpty {
                    viewModel.fetchFeed()
                }
            }
            .alert("Error", isPresented: .constant(viewModel.error != nil)) {
                Button("OK", role: .cancel) {}
                Button("Retry") {
                    viewModel.fetchFeed()
                }
            } message: {
                Text(viewModel.error?.localizedDescription ?? "An unknown error occurred")
            }
        }
    }
    
    private func refresh() async {
        isRefreshing = true
        viewModel.refresh()
        // Simulate network delay
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        isRefreshing = false
    }
}

#if DEBUG
struct FeedView_Previews: PreviewProvider {
    static var previews: some View {
        FeedView()
    }
}
#endif
