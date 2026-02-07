import Foundation
import SwiftData

@Model
final class Memo {
    var title: String
    var body: String
    var createdAt: Date
    var updatedAt: Date

    init(title: String, body: String) {
        self.title = title
        self.body = body
        let now = Date()
        self.createdAt = now
        self.updatedAt = now
    }

    /// タイトルと本文が両方空かどうかを判定する
    var isEmpty: Bool {
        title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && body.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}
