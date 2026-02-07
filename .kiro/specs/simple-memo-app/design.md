# 技術設計ドキュメント

## Overview

**Purpose**: 本フィーチャーは、iOSユーザーに対してシンプルで直感的なメモ帳アプリを提供する。メモのCRUD操作（作成・閲覧・編集・削除）とキーワード検索を、SwiftUIのネイティブUIパターンで実現する。

**Users**: iOSデバイスを利用する一般ユーザーが、日常的なメモの記録・管理に使用する。

### Goals
- メモのCRUD操作を直感的なUIで提供する
- キーワードによるメモ検索機能を提供する
- SwiftDataによるローカルデータの永続化を実現する
- iOSの標準UIパターン（NavigationStack、List、searchable）に準拠する

### Non-Goals
- クラウド同期・iCloud連携
- メモのカテゴリ分類やタグ機能
- リッチテキスト編集（太字、画像埋め込み等）
- 他ユーザーとのメモ共有機能
- ウィジェット対応

## Architecture

### Architecture Pattern & Boundary Map

SwiftUI + SwiftData 直接バインドパターンを採用する。シンプルなCRUDアプリのため、ViewModelレイヤーは設けず、SwiftUIのViewが `@Query` マクロを介してSwiftDataに直接アクセスする。

```mermaid
graph TB
    subgraph App
        AppEntry[MemoApp Entry Point]
        AppEntry --> ModelContainer[ModelContainer]
    end

    subgraph Views
        MemoListView[MemoListView]
        MemoEditView[MemoEditView]
    end

    subgraph Data
        MemoModel[Memo Model]
        SwiftDataStore[SwiftData Store - SQLite]
    end

    ModelContainer --> MemoListView
    MemoListView --> MemoEditView
    MemoListView --> MemoModel
    MemoEditView --> MemoModel
    MemoModel --> SwiftDataStore
```

**Architecture Integration**:
- 選択パターン: SwiftUI + SwiftData 直接バインド（シンプルなCRUDアプリに最適、詳細は `research.md` 参照）
- 責務分離: View層（表示・操作）とData層（永続化・モデル）の2層構成
- 新規コンポーネント: MemoListView（一覧・検索）、MemoEditView（作成・編集）、Memo Model（データモデル）

### Technology Stack

| レイヤー | 選択 / バージョン | 役割 | 備考 |
|---------|-----------------|------|------|
| UI | SwiftUI / iOS 17+ | 宣言的UI構築 | NavigationStack, List, searchable |
| データ永続化 | SwiftData / iOS 17+ | ローカルデータ永続化 | @Model, @Query マクロ |
| ランタイム | iOS 17.0+ / Swift 5.9+ | アプリ実行環境 | Xcode 15+ |

## System Flows

### メモ作成・編集フロー

```mermaid
sequenceDiagram
    actor User as ユーザー
    participant List as MemoListView
    participant Edit as MemoEditView
    participant Data as SwiftData

    User->>List: 新規作成ボタンタップ
    List->>Edit: 空のMemoEditView表示
    User->>Edit: タイトル・本文入力
    User->>Edit: 保存タップ
    Edit->>Edit: バリデーション（空チェック）
    alt タイトルまたは本文が存在
        Edit->>Data: modelContext.insert(memo)
        Data-->>List: @Queryが自動更新
        Edit->>List: 一覧に戻る
    else 両方空
        Edit->>List: 保存せず閉じる
    end
```

### メモ削除フロー

```mermaid
sequenceDiagram
    actor User as ユーザー
    participant List as MemoListView
    participant Dialog as 確認ダイアログ
    participant Data as SwiftData

    User->>List: メモを左スワイプ
    List->>List: 削除ボタン表示
    User->>List: 削除ボタンタップ
    List->>Dialog: 確認ダイアログ表示
    alt 削除を選択
        Dialog->>Data: modelContext.delete(memo)
        Data-->>List: @Queryが自動更新
    else キャンセルを選択
        Dialog->>List: 元の状態に戻す
    end
```

## Requirements Traceability

| 要件 | 概要 | コンポーネント | インターフェース | フロー |
|------|------|--------------|----------------|--------|
| 1.1 | 新規作成ボタンで編集画面表示 | MemoListView, MemoEditView | NavigationLink | メモ作成フロー |
| 1.2 | タイトル・本文を保存 | MemoEditView, Memo | modelContext.insert | メモ作成フロー |
| 1.3 | 保存後に一覧に戻る | MemoEditView, MemoListView | dismiss, @Query | メモ作成フロー |
| 1.4 | 空メモは保存しない | MemoEditView | バリデーションロジック | メモ作成フロー |
| 2.1 | 起動時にメモ一覧表示 | MemoListView | @Query | - |
| 2.2 | タイトル・本文先頭・更新日時を表示 | MemoListView | List, MemoRowView | - |
| 2.3 | 更新日時降順でソート | MemoListView | @Query sort | - |
| 2.4 | 空状態メッセージ表示 | MemoListView | ContentUnavailableView | - |
| 3.1 | メモタップで編集画面表示 | MemoListView, MemoEditView | NavigationLink | - |
| 3.2 | 変更内容を上書き保存 | MemoEditView | modelContext.save | メモ作成フロー |
| 3.3 | 更新日時を現在時刻に更新 | MemoEditView, Memo | Date() 代入 | - |
| 4.1 | 左スワイプで削除ボタン表示 | MemoListView | .swipeActions | メモ削除フロー |
| 4.2 | 削除確認ダイアログ表示 | MemoListView | .alert | メモ削除フロー |
| 4.3 | 確認後にメモ削除 | MemoListView | modelContext.delete | メモ削除フロー |
| 4.4 | キャンセルで削除中止 | MemoListView | .alert dismiss | メモ削除フロー |
| 5.1 | 検索バー表示 | MemoListView | .searchable | - |
| 5.2 | キーワードでフィルタリング | MemoListView | #Predicate フィルタ | - |
| 5.3 | 検索結果0件メッセージ | MemoListView | ContentUnavailableView | - |
| 5.4 | 検索クリアで全件表示 | MemoListView | searchText 空文字判定 | - |
| 6.1 | ローカルストレージに永続保存 | Memo, ModelContainer | SwiftData | - |
| 6.2 | 再起動時にメモ復元 | MemoListView, ModelContainer | @Query | - |
| 6.3 | タイトル・本文・作成/更新日時保存 | Memo | @Model プロパティ | - |
| 7.1 | NavigationStack準拠UI | MemoListView | NavigationStack | - |
| 7.2 | ダークモード・ライトモード対応 | 全View | SwiftUI自動対応 | - |
| 7.3 | 保存中のUI応答性維持 | MemoEditView | メインスレッド非ブロック | - |

## Components and Interfaces

| コンポーネント | レイヤー | 役割 | 要件カバレッジ | 主要依存 | コントラクト |
|-------------|--------|------|-------------|---------|------------|
| MemoApp | App | アプリエントリポイント・ModelContainer注入 | 6.1, 6.2 | SwiftData (P0) | - |
| Memo | Data | メモデータモデル | 6.3, 1.2, 3.3 | SwiftData (P0) | State |
| MemoListView | UI | メモ一覧・検索・削除 | 2.1-2.4, 4.1-4.4, 5.1-5.4, 7.1 | Memo (P0), MemoEditView (P1) | State |
| MemoEditView | UI | メモ作成・編集 | 1.1-1.4, 3.1-3.2, 3.3, 7.3 | Memo (P0) | State |

### Data Layer

#### Memo

| フィールド | 詳細 |
|-----------|------|
| 役割 | メモデータの永続化モデル |
| 要件 | 1.2, 3.2, 3.3, 6.1, 6.3 |

**責務と制約**
- メモのタイトル、本文、作成日時、更新日時を保持する
- SwiftDataの `@Model` マクロにより自動的にSQLiteに永続化される
- 一意識別にはSwiftDataが自動付与する `PersistentIdentifier` を使用する

**コントラクト**: State [x]

##### State Management

```swift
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
}
```

- 永続化: SwiftData `ModelContainer` によりSQLiteに自動保存
- 一貫性: `modelContext.save()` でトランザクション的に保存
- 並行性: SwiftDataが `@MainActor` でメインスレッド上の操作を保証

### UI Layer

#### MemoListView

| フィールド | 詳細 |
|-----------|------|
| 役割 | メモ一覧表示・検索・削除操作のメイン画面 |
| 要件 | 2.1, 2.2, 2.3, 2.4, 4.1, 4.2, 4.3, 4.4, 5.1, 5.2, 5.3, 5.4, 7.1 |

**責務と制約**
- `@Query` マクロでメモ一覧を更新日時降順で取得・表示する
- `.searchable` 修飾子で検索バーを提供する
- 検索テキストに基づいてメモをフィルタリングする
- `.swipeActions` でスワイプ削除UIを提供する
- `.alert` で削除確認ダイアログを表示する
- メモが0件の場合は `ContentUnavailableView` で空状態を表示する

**依存**
- Inbound: MemoApp — NavigationStack経由の画面表示 (P0)
- Outbound: MemoEditView — メモ作成・編集画面への遷移 (P1)
- External: SwiftData — `@Query` によるデータフェッチ (P0)

**コントラクト**: State [x]

##### State Management

```swift
struct MemoListView: View {
    @Query(sort: \Memo.updatedAt, order: .reverse)
    private var memos: [Memo]

    @Environment(\.modelContext) private var modelContext
    @State private var searchText: String = ""
    @State private var memoToDelete: Memo? = nil
    @State private var showDeleteConfirmation: Bool = false
}
```

- 状態モデル: `searchText` でフィルタリング、`memoToDelete` と `showDeleteConfirmation` で削除フローを管理
- 永続化: `@Query` がSwiftDataの変更を自動的に反映
- フィルタリング: `searchText` が空でない場合、computed propertyでタイトル・本文を部分一致フィルタリング

**実装ノート**
- 検索フィルタリングは `filteredMemos` computed property で実装（`@Query` のPredicate動的変更は複雑なため、View側でフィルタリング）
- 削除操作は `.swipeActions` → `.alert` → `modelContext.delete()` のフローで実装
- 空状態は `ContentUnavailableView` で「メモがありません」メッセージを表示

#### MemoEditView

| フィールド | 詳細 |
|-----------|------|
| 役割 | メモの新規作成・既存メモの編集画面 |
| 要件 | 1.1, 1.2, 1.3, 1.4, 3.1, 3.2, 3.3, 7.3 |

**責務と制約**
- 新規作成モード: 空のタイトル・本文入力フィールドを表示する
- 編集モード: 既存メモのタイトル・本文を表示し、編集可能にする
- 保存時にバリデーション（タイトル・本文両方空の場合は保存しない）を実行する
- 保存後に一覧画面に戻る

**依存**
- Inbound: MemoListView — NavigationLink経由の画面遷移 (P0)
- External: SwiftData — `modelContext` によるCRUD操作 (P0)

**コントラクト**: State [x]

##### State Management

```swift
struct MemoEditView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    var memo: Memo?  // nil = 新規作成, 非nil = 編集

    @State private var title: String = ""
    @State private var bodyText: String = ""
}
```

- 状態モデル: `title` と `bodyText` で編集中のテキストを管理
- 新規/編集判定: `memo` プロパティの nil 判定で切り替え
- 保存ロジック: 新規の場合は `modelContext.insert()`、編集の場合はプロパティ直接更新 + `updatedAt` 更新

**実装ノート**
- `TextEditor` でメモ本文の複数行入力を提供
- `TextField` でタイトル入力を提供
- `.onAppear` で既存メモのデータを `@State` にコピー
- 保存ボタンはナビゲーションバーの `.toolbar` に配置

## Data Models

### Domain Model

```mermaid
classDiagram
    class Memo {
        +String title
        +String body
        +Date createdAt
        +Date updatedAt
        +init(title: String, body: String)
    }
```

- **Aggregate Root**: Memo — 単一エンティティのシンプルなモデル
- **ビジネスルール**: タイトルと本文が両方空の場合は永続化しない
- **不変条件**: `createdAt` は作成時に設定され変更されない、`updatedAt` は保存のたびに更新される

### Logical Data Model

**構造定義**:
- エンティティ: `Memo` （単一テーブル）
- 属性: `title` (String), `body` (String), `createdAt` (Date), `updatedAt` (Date)
- 識別子: SwiftDataが自動付与する `PersistentIdentifier`
- インデックス: `updatedAt` （ソート用）

**一貫性と整合性**:
- トランザクション境界: SwiftDataの `ModelContext` が管理
- カスケードルール: 単一エンティティのため不要
- 時間的側面: `createdAt`（不変）、`updatedAt`（更新時に自動設定）

## Error Handling

### Error Strategy
SwiftDataの操作はメインスレッド上で同期的に実行されるため、複雑なエラーハンドリングは不要。保存失敗時のみ簡易的なエラー表示を行う。

### Error Categories and Responses
**ユーザーエラー**: 空メモの保存試行 → バリデーションで防止（保存せず画面を閉じる）
**システムエラー**: SwiftDataの保存失敗 → アラートでエラーメッセージを表示

## Testing Strategy

### Unit Tests
- Memo モデルの初期化（title, body, createdAt, updatedAt の正しい設定）
- 空メモバリデーションロジック（タイトル・本文両方空の判定）
- 検索フィルタリングロジック（部分一致フィルタの正確性）

### UI Tests
- メモ新規作成フロー（入力 → 保存 → 一覧に表示）
- メモ編集フロー（タップ → 編集 → 保存 → 更新反映）
- メモ削除フロー（スワイプ → 確認 → 削除 → 一覧から除去）
- 検索フロー（キーワード入力 → フィルタ結果表示 → クリア → 全件表示）
- 空状態表示（メモ0件時のメッセージ表示）
