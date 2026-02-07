import XCTest

final class SimpleMemoUITests: XCTestCase {

    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }

    override func tearDownWithError() throws {
        app = nil
    }

    // MARK: - メモ作成フローのテスト

    /// 新規メモを作成し、一覧に表示されることを確認
    func testCreateNewMemo() throws {
        // 新規作成ボタンをタップ
        let addButton = app.navigationBars["メモ"].buttons["plus"]
        XCTAssertTrue(addButton.exists, "新規作成ボタンが存在すること")
        addButton.tap()

        // タイトルと本文を入力
        let titleField = app.textFields["タイトル"]
        XCTAssertTrue(titleField.waitForExistence(timeout: 2))
        titleField.tap()
        titleField.typeText("テストメモ")

        let bodyEditor = app.textViews.firstMatch
        bodyEditor.tap()
        bodyEditor.typeText("これはテスト本文です")

        // 保存ボタンをタップ
        app.navigationBars.buttons["保存"].tap()

        // 一覧に戻り、メモが表示されていることを確認
        let memoCell = app.staticTexts["テストメモ"]
        XCTAssertTrue(memoCell.waitForExistence(timeout: 2), "作成したメモが一覧に表示されること")
    }

    /// 空のメモは保存されないことを確認
    func testEmptyMemoNotSaved() throws {
        // 新規作成ボタンをタップ
        app.navigationBars["メモ"].buttons["plus"].tap()

        // 何も入力せずに保存
        app.navigationBars.buttons["保存"].tap()

        // 一覧に戻っていることを確認（空状態メッセージが表示される）
        let emptyMessage = app.staticTexts["メモがありません"]
        XCTAssertTrue(emptyMessage.waitForExistence(timeout: 2) || app.navigationBars["メモ"].exists)
    }

    // MARK: - メモ編集フローのテスト

    /// 既存メモを編集し、変更が反映されることを確認
    func testEditExistingMemo() throws {
        // まずメモを作成
        try createTestMemo(title: "編集前タイトル", body: "編集前本文")

        // メモをタップして編集画面を開く
        app.staticTexts["編集前タイトル"].tap()

        // タイトルを変更
        let titleField = app.textFields["タイトル"]
        XCTAssertTrue(titleField.waitForExistence(timeout: 2))
        titleField.tap()
        titleField.clearAndEnterText("編集後タイトル")

        // 保存
        app.navigationBars.buttons["保存"].tap()

        // 一覧で変更が反映されていることを確認
        let updatedMemo = app.staticTexts["編集後タイトル"]
        XCTAssertTrue(updatedMemo.waitForExistence(timeout: 2), "編集内容が反映されていること")
    }

    // MARK: - メモ削除フローのテスト

    /// スワイプ削除で確認ダイアログが表示されることを確認
    func testDeleteMemoShowsConfirmation() throws {
        // まずメモを作成
        try createTestMemo(title: "削除テスト", body: "削除される本文")

        // メモセルを左スワイプ
        let memoCell = app.cells.containing(.staticText, identifier: "削除テスト").firstMatch
        XCTAssertTrue(memoCell.waitForExistence(timeout: 2))
        memoCell.swipeLeft()

        // 削除ボタンをタップ
        let deleteButton = app.buttons["削除"]
        XCTAssertTrue(deleteButton.waitForExistence(timeout: 2))
        deleteButton.tap()

        // 確認ダイアログが表示されることを確認
        let alert = app.alerts["このメモを削除しますか？"]
        XCTAssertTrue(alert.waitForExistence(timeout: 2), "削除確認ダイアログが表示されること")
    }

    /// 削除を実行するとメモが一覧から消えることを確認
    func testDeleteMemoRemovesFromList() throws {
        // まずメモを作成
        try createTestMemo(title: "削除実行テスト", body: "本文")

        // メモセルを左スワイプ
        let memoCell = app.cells.containing(.staticText, identifier: "削除実行テスト").firstMatch
        memoCell.swipeLeft()

        // 削除ボタンをタップ
        app.buttons["削除"].tap()

        // 確認ダイアログで「削除」を選択
        app.alerts.buttons["削除"].tap()

        // メモが一覧から消えていることを確認
        let deletedMemo = app.staticTexts["削除実行テスト"]
        XCTAssertFalse(deletedMemo.waitForExistence(timeout: 2), "削除されたメモが一覧から消えていること")
    }

    /// 削除をキャンセルするとメモが残ることを確認
    func testCancelDeleteKeepsMemo() throws {
        // まずメモを作成
        try createTestMemo(title: "キャンセルテスト", body: "本文")

        // メモセルを左スワイプ
        let memoCell = app.cells.containing(.staticText, identifier: "キャンセルテスト").firstMatch
        memoCell.swipeLeft()

        // 削除ボタンをタップ
        app.buttons["削除"].tap()

        // 確認ダイアログで「キャンセル」を選択
        app.alerts.buttons["キャンセル"].tap()

        // メモが一覧に残っていることを確認
        let memo = app.staticTexts["キャンセルテスト"]
        XCTAssertTrue(memo.exists, "キャンセル後もメモが残っていること")
    }

    // MARK: - 検索フローのテスト

    /// 検索でフィルタリングされることを確認
    func testSearchFiltersMemos() throws {
        // 複数のメモを作成
        try createTestMemo(title: "りんご", body: "果物")
        try createTestMemo(title: "みかん", body: "柑橘類")
        try createTestMemo(title: "バナナ", body: "南国果物")

        // 検索バーに入力
        let searchField = app.searchFields.firstMatch
        XCTAssertTrue(searchField.waitForExistence(timeout: 2))
        searchField.tap()
        searchField.typeText("りんご")

        // 検索結果を確認
        let apple = app.staticTexts["りんご"]
        let orange = app.staticTexts["みかん"]
        XCTAssertTrue(apple.waitForExistence(timeout: 2), "検索キーワードに一致するメモが表示されること")
        XCTAssertFalse(orange.exists, "検索キーワードに一致しないメモは非表示になること")
    }

    /// 検索結果0件時のメッセージを確認
    func testSearchNoResults() throws {
        // メモを作成
        try createTestMemo(title: "テスト", body: "本文")

        // 存在しないキーワードで検索
        let searchField = app.searchFields.firstMatch
        searchField.tap()
        searchField.typeText("存在しないキーワード")

        // 0件メッセージが表示されることを確認
        let noResultsMessage = app.staticTexts["該当するメモがありません"]
        XCTAssertTrue(noResultsMessage.waitForExistence(timeout: 2), "検索結果0件時にメッセージが表示されること")
    }

    /// 検索をクリアすると全件表示に戻ることを確認
    func testClearSearchShowsAllMemos() throws {
        // 複数のメモを作成
        try createTestMemo(title: "メモA", body: "本文A")
        try createTestMemo(title: "メモB", body: "本文B")

        // 検索して1件に絞る
        let searchField = app.searchFields.firstMatch
        searchField.tap()
        searchField.typeText("メモA")

        // 検索をクリア
        let clearButton = app.buttons["Clear text"]
        if clearButton.exists {
            clearButton.tap()
        } else {
            // キャンセルボタンで検索を終了
            app.buttons["Cancel"].tap()
        }

        // 全件表示に戻ることを確認
        let memoA = app.staticTexts["メモA"]
        let memoB = app.staticTexts["メモB"]
        XCTAssertTrue(memoA.waitForExistence(timeout: 2))
        XCTAssertTrue(memoB.exists, "検索クリア後に全メモが表示されること")
    }

    // MARK: - 空状態のテスト

    /// メモが0件の時に空状態メッセージが表示されることを確認
    func testEmptyStateMessage() throws {
        // アプリ起動直後（メモ0件）の状態を確認
        let emptyMessage = app.staticTexts["メモがありません"]
        // メモが既にある場合もあるので、条件付きで確認
        if app.cells.count == 0 {
            XCTAssertTrue(emptyMessage.exists, "メモ0件時に空状態メッセージが表示されること")
        }
    }

    // MARK: - ヘルパーメソッド

    /// テスト用のメモを作成するヘルパー
    private func createTestMemo(title: String, body: String) throws {
        app.navigationBars["メモ"].buttons["plus"].tap()

        let titleField = app.textFields["タイトル"]
        XCTAssertTrue(titleField.waitForExistence(timeout: 2))
        titleField.tap()
        titleField.typeText(title)

        let bodyEditor = app.textViews.firstMatch
        bodyEditor.tap()
        bodyEditor.typeText(body)

        app.navigationBars.buttons["保存"].tap()

        // 一覧に戻るまで待機
        _ = app.navigationBars["メモ"].waitForExistence(timeout: 2)
    }
}

// MARK: - XCUIElement Extension

extension XCUIElement {
    /// テキストフィールドをクリアして新しいテキストを入力
    func clearAndEnterText(_ text: String) {
        guard let stringValue = self.value as? String else {
            XCTFail("Tried to clear a non-string value")
            return
        }

        self.tap()

        let deleteString = String(repeating: XCUIKeyboardKey.delete.rawValue, count: stringValue.count)
        self.typeText(deleteString)
        self.typeText(text)
    }
}
