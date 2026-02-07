import Testing
import Foundation
@testable import SimpleMemo

@Suite("Memo モデルテスト")
struct MemoTests {

    @Test("初期化時にタイトルと本文が正しく設定される")
    func initSetsProperties() {
        let memo = Memo(title: "テストタイトル", body: "テスト本文")

        #expect(memo.title == "テストタイトル")
        #expect(memo.body == "テスト本文")
    }

    @Test("初期化時に作成日時と更新日時が現在時刻付近で設定される")
    func initSetsDates() {
        let before = Date()
        let memo = Memo(title: "テスト", body: "本文")
        let after = Date()

        #expect(memo.createdAt >= before)
        #expect(memo.createdAt <= after)
        #expect(memo.updatedAt >= before)
        #expect(memo.updatedAt <= after)
    }

    @Test("初期化時に作成日時と更新日時が同じ値になる")
    func initDatesAreEqual() {
        let memo = Memo(title: "テスト", body: "本文")

        #expect(memo.createdAt == memo.updatedAt)
    }

    @Test("タイトルと本文が両方空の場合isEmptyがtrueを返す")
    func isEmptyWhenBothEmpty() {
        let memo = Memo(title: "", body: "")
        #expect(memo.isEmpty == true)
    }

    @Test("タイトルと本文がスペースのみの場合isEmptyがtrueを返す")
    func isEmptyWhenWhitespaceOnly() {
        let memo = Memo(title: "   ", body: "  \n  ")
        #expect(memo.isEmpty == true)
    }

    @Test("タイトルがある場合isEmptyがfalseを返す")
    func isNotEmptyWhenTitleExists() {
        let memo = Memo(title: "タイトルあり", body: "")
        #expect(memo.isEmpty == false)
    }

    @Test("本文がある場合isEmptyがfalseを返す")
    func isNotEmptyWhenBodyExists() {
        let memo = Memo(title: "", body: "本文あり")
        #expect(memo.isEmpty == false)
    }

    @Test("タイトルと本文の両方がある場合isEmptyがfalseを返す")
    func isNotEmptyWhenBothExist() {
        let memo = Memo(title: "タイトル", body: "本文")
        #expect(memo.isEmpty == false)
    }
}
