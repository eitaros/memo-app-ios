import SwiftUI
import SwiftData

struct MemoEditView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    /// nil の場合は新規作成モード、非nil の場合は編集モード
    var memo: Memo? = nil

    @State private var title: String = ""
    @State private var bodyText: String = ""

    /// 編集モードかどうか
    private var isEditing: Bool {
        memo != nil
    }

    var body: some View {
        Form {
            Section {
                TextField("タイトル", text: $title)
            }
            Section {
                TextEditor(text: $bodyText)
                    .frame(minHeight: 200)
            }
        }
        .navigationTitle(isEditing ? "メモを編集" : "新規メモ")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("保存") {
                    saveMemo()
                }
            }
        }
        .onAppear {
            if let memo {
                title = memo.title
                bodyText = memo.body
            }
        }
    }

    private func saveMemo() {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedBody = bodyText.trimmingCharacters(in: .whitespacesAndNewlines)

        // タイトルと本文が両方空の場合は保存せずに閉じる
        if trimmedTitle.isEmpty && trimmedBody.isEmpty {
            dismiss()
            return
        }

        if let memo {
            // 編集モード: 既存メモを更新
            memo.title = trimmedTitle
            memo.body = trimmedBody
            memo.updatedAt = Date()
        } else {
            // 新規作成モード: 新しいメモを挿入
            let newMemo = Memo(title: trimmedTitle, body: trimmedBody)
            modelContext.insert(newMemo)
        }

        dismiss()
    }
}
