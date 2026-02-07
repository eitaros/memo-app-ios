import SwiftUI
import SwiftData

@main
struct SimpleMemoApp: App {
    var body: some Scene {
        WindowGroup {
            MemoListView()
        }
        .modelContainer(for: Memo.self)
    }
}
