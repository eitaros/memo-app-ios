# リサーチ & 設計判断記録

## サマリー
- **フィーチャー**: `simple-memo-app`
- **ディスカバリースコープ**: 新規フィーチャー（グリーンフィールド）
- **主な発見**:
  - SwiftData の `@Model` マクロと `@Query` マクロにより、最小限のコードで永続化とリアクティブなUI更新が実現可能
  - SwiftUI の `NavigationStack` + `List` + `.searchable` で、要件の一覧・検索・ナビゲーションをネイティブに実装可能
  - `.swipeActions` と `.onDelete` で削除UIを標準的なiOSパターンで提供可能

## リサーチログ

### SwiftData による永続化
- **背景**: メモデータのローカル永続化手段の選定
- **参照ソース**: Apple Developer Documentation - SwiftData
- **発見**:
  - `@Model` マクロでSwiftクラスを永続化対応モデルに変換可能
  - `@Query` マクロでViewから直接フェッチ・ソート・フィルタリングが可能
  - `ModelContainer` はアプリのエントリポイントで `.modelContainer()` 修飾子により注入
  - `@Environment(\.modelContext)` でCRUD操作用のコンテキストを取得
  - `#Predicate` マクロで型安全なフィルタリングが可能
- **設計への影響**: ViewModelパターンは不要。SwiftUIのViewが `@Query` で直接データを購読し、リアクティブに更新される

### SwiftUI のリスト・ナビゲーション・検索
- **背景**: メモ一覧・検索・画面遷移のUI実装方法の調査
- **参照ソース**: Apple Developer Documentation - SwiftUI
- **発見**:
  - `NavigationStack` で宣言的な画面遷移が可能
  - `List` + `ForEach` でメモ一覧をリスト表示
  - `.searchable(text:)` 修飾子で検索バーを標準的に追加可能
  - `.swipeActions(edge: .trailing)` でスワイプ削除ボタンを実装
  - `.onDelete(perform:)` でIndexSet経由の削除も可能
- **設計への影響**: iOSネイティブの検索・削除パターンをそのまま活用できる

## アーキテクチャパターン評価

| オプション | 説明 | 強み | リスク/制限 | 備考 |
|-----------|------|------|-----------|------|
| SwiftUI + SwiftData 直接バインド | ViewがSwiftDataの@Queryで直接データを購読 | 最小コード量、Appleの推奨パターン | 大規模アプリでは責務分離が不足する場合あり | シンプルなCRUDアプリに最適 |
| MVVM + SwiftData | ViewModelを介してデータアクセス | テスト容易性、責務分離 | コード量増加、SwiftDataの利点を活かしきれない | 今回のスコープでは過剰 |

## 設計判断

### 判断: SwiftData 直接バインドパターンの採用
- **背景**: シンプルなメモアプリに適切なアーキテクチャの選定
- **検討した代替案**:
  1. MVVM + SwiftData — ViewModelでデータアクセスを抽象化
  2. SwiftUI + SwiftData 直接バインド — ViewがSwiftDataに直接アクセス
- **選択したアプローチ**: SwiftUI + SwiftData 直接バインド
- **理由**: CRUDのみのシンプルなアプリであり、SwiftDataの `@Query` マクロがリアクティブ更新を自動で処理するため、ViewModelレイヤーは不要な複雑さを追加するだけ
- **トレードオフ**: コードの簡潔さを優先し、テスト容易性は若干犠牲にする
- **フォローアップ**: アプリの複雑さが増した場合はMVVMへの移行を検討

### 判断: SwiftData を永続化フレームワークとして採用
- **背景**: ローカルデータの永続化手段の選定
- **検討した代替案**:
  1. Core Data — 従来のApple永続化フレームワーク
  2. SwiftData — Swift ネイティブの最新永続化フレームワーク
  3. UserDefaults — 簡易的なキーバリューストア
- **選択したアプローチ**: SwiftData
- **理由**: Swift 5.9+ で利用可能、`@Model` マクロによる宣言的モデル定義、SwiftUI との深い統合、Core Dataの上に構築されているため信頼性が高い
- **トレードオフ**: iOS 17+ が最低対応バージョンとなる
- **フォローアップ**: iOS 17未満のサポートが必要な場合は Core Data へのフォールバックを検討

## リスクと対策
- リスク1: iOS 17+の要件 → 対策: 最新OSターゲットを明確に設定
- リスク2: SwiftDataのバグや制限 → 対策: Apple公式ドキュメントとリリースノートを随時確認
- リスク3: 検索パフォーマンス（大量データ時） → 対策: SwiftDataの `#Predicate` によるフィルタリングはSQLiteベースで効率的

## 参照
- [SwiftData Documentation](https://developer.apple.com/documentation/swiftdata) — 永続化フレームワーク公式ドキュメント
- [SwiftUI Documentation](https://developer.apple.com/documentation/swiftui) — UIフレームワーク公式ドキュメント
