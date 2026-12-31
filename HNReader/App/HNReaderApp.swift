import SwiftUI

@main
struct HNReaderApp: App {
    /// Shared by every screen so that items fetched once are cached app-wide.
    private let repository = ItemRepository(client: LiveHNClient())

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                FeedView(repository: repository)
            }
        }
    }
}
