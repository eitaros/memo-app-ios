import SwiftUI

struct MemoRowView: View {
    let memo: Memo

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(memo.title.isEmpty ? "無題" : memo.title)
                .font(.headline)
                .lineLimit(1)

            Text(memo.body)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(2)

            Text(memo.updatedAt, style: .date)
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 2)
    }
}
