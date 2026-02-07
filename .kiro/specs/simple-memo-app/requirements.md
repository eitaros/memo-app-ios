# Requirements Document

## Introduction
本ドキュメントは、iOS向けシンプルなメモ帳アプリの要件を定義する。ユーザーがメモの作成・閲覧・編集・削除を直感的に行えるアプリケーションを目指す。データはローカルに永続化し、シンプルで使いやすいUIを提供する。

## Requirements

### Requirement 1: メモの作成
**Objective:** As a ユーザー, I want 新しいメモを作成したい, so that 思いついたことをすぐに記録できる

#### Acceptance Criteria
1. When ユーザーが新規作成ボタンをタップした時, the メモアプリ shall メモ編集画面を表示する
2. When ユーザーがメモのタイトルと本文を入力して保存をタップした時, the メモアプリ shall メモをローカルストレージに保存する
3. When ユーザーがメモを保存した時, the メモアプリ shall メモ一覧画面に戻り、保存したメモを一覧に表示する
4. If メモのタイトルと本文が両方とも空の状態で保存をタップした場合, the メモアプリ shall メモを保存せずに編集画面を閉じる

### Requirement 2: メモ一覧の表示
**Objective:** As a ユーザー, I want 保存したメモの一覧を見たい, so that 目的のメモをすぐに見つけられる

#### Acceptance Criteria
1. When アプリを起動した時, the メモアプリ shall 保存済みメモの一覧をリスト形式で表示する
2. The メモアプリ shall 各メモのタイトル・本文の先頭部分・更新日時を一覧に表示する
3. The メモアプリ shall メモ一覧を更新日時の降順（新しい順）で表示する
4. When メモが1件も存在しない時, the メモアプリ shall 空の状態を示すメッセージを表示する

### Requirement 3: メモの閲覧・編集
**Objective:** As a ユーザー, I want 既存のメモを閲覧・編集したい, so that 内容を確認したり更新できる

#### Acceptance Criteria
1. When ユーザーが一覧からメモをタップした時, the メモアプリ shall そのメモの編集画面を表示する
2. When ユーザーが既存メモの内容を変更して保存をタップした時, the メモアプリ shall 変更内容をローカルストレージに上書き保存する
3. When メモが保存された時, the メモアプリ shall そのメモの更新日時を現在時刻に更新する

### Requirement 4: メモの削除
**Objective:** As a ユーザー, I want 不要なメモを削除したい, so that メモ一覧を整理できる

#### Acceptance Criteria
1. When ユーザーがメモ一覧でメモを左スワイプした時, the メモアプリ shall 削除ボタンを表示する
2. When ユーザーが削除ボタンをタップした時, the メモアプリ shall 確認ダイアログを表示する
3. When ユーザーが削除確認ダイアログで「削除」を選択した時, the メモアプリ shall そのメモをローカルストレージから完全に削除し、一覧から除去する
4. When ユーザーが削除確認ダイアログで「キャンセル」を選択した時, the メモアプリ shall 削除を中止し元の状態に戻す

### Requirement 5: メモの検索
**Objective:** As a ユーザー, I want メモをキーワードで検索したい, so that 大量のメモから目的のメモを素早く見つけられる

#### Acceptance Criteria
1. The メモアプリ shall メモ一覧画面の上部に検索バーを表示する
2. When ユーザーが検索バーにキーワードを入力した時, the メモアプリ shall タイトルまたは本文にキーワードを含むメモのみを一覧に表示する
3. When 検索結果が0件の時, the メモアプリ shall 該当するメモがない旨のメッセージを表示する
4. When ユーザーが検索バーをクリアした時, the メモアプリ shall 全メモの一覧表示に戻す

### Requirement 6: データの永続化
**Objective:** As a ユーザー, I want アプリを閉じてもメモが消えないようにしたい, so that 安心してメモを保存できる

#### Acceptance Criteria
1. The メモアプリ shall すべてのメモデータをデバイスのローカルストレージに永続的に保存する
2. When アプリを再起動した時, the メモアプリ shall 以前保存したすべてのメモを復元して表示する
3. The メモアプリ shall 各メモに対してタイトル、本文、作成日時、更新日時を保存する

### Requirement 7: UIとユーザビリティ
**Objective:** As a ユーザー, I want 直感的で使いやすいインターフェースを使いたい, so that ストレスなくメモを管理できる

#### Acceptance Criteria
1. The メモアプリ shall iOSの標準的なナビゲーションパターン（NavigationStack）に従ったUIを提供する
2. The メモアプリ shall iOSのダークモードとライトモードの両方に対応する
3. While メモの保存処理中, the メモアプリ shall UIの応答性を維持する
