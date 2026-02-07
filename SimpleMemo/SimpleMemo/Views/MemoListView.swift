import SwiftUI
import SwiftData

struct MemoListView: View {
    @Query(sort: \Memo.updatedAt, order: .reverse)
    private var memos: [Memo]

    @Environment(\.modelContext) private var modelContext
    @State private var searchText: String = ""
    @State private var memoToDelete: Memo? = nil
    @State private var showDeleteConfirmation: Bool = false

    /// 検索テキストでフィルタリングしたメモ一覧
    private var filteredMemos: [Memo] {
        if searchText.isEmpty {
            return memos
        }
        let query = searchText.lowercased()
        return memos.filter { memo in
            memo.title.lowercased().contains(query)
                || memo.body.lowercased().contains(query)
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if memos.isEmpty {
                    ContentUnavailableView(
                        "メモがありません",
                        systemImage: "note.text",
                        description: Text("右上の＋ボタンからメモを作成しましょう")
                    )
                } else if filteredMemos.isEmpty {
                    ContentUnavailableView(
                        "該当するメモがありません",
                        systemImage: "magnifyingglass",
                        description: Text("別のキーワードで検索してください")
                    )
                } else {
                    List {
                        ForEach(filteredMemos) { memo in
                            NavigationLink(value: memo) {
                                MemoRowView(memo: memo)
                            }
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    memoToDelete = memo
                                    showDeleteConfirmation = true
                                } label: {
                                    Label("削除", systemImage: "trash")
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("メモ")
            .searchable(text: $searchText, prompt: "メモを検索")
            .navigationDestination(for: Memo.self) { memo in
                MemoEditView(memo: memo)
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink {
                        MemoEditView()
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .alert("このメモを削除しますか？", isPresented: $showDeleteConfirmation) {
                Button("キャンセル", role: .cancel) {
                    memoToDelete = nil
                }
                Button("削除", role: .destructive) {
                    if let memo = memoToDelete {
                        modelContext.delete(memo)
                        memoToDelete = nil
                    }
                }
            }
        }
    }
}
