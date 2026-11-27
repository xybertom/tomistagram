# Tomistagram

結婚披露宴の余興用に作った、写真投稿・投票アプリです。

ゲストがLINEで送った写真が会場のスクリーンにリアルタイムで映り、ゲスト自身がその写真に投票して、得票数の多い写真を表彰します。ゲストはアプリのインストールも会員登録も不要で、LINEの公式アカウントを友だち追加して写真を送るだけで参加できます。

> 自分の結婚式のために短期間で作ったアプリです。当日一度きりの利用を前提にしているので、作り込んでいない部分があります（下の「制限事項」を参照）。

## できること

**ゲスト**

- LINEの公式アカウントに写真を送って投稿する（友だち追加の時点でアカウントが自動作成されます）
- 投票ページで全員の写真を見て、好きな写真に「いいね」で投票する

**運営（新郎新婦）**

- 会場スクリーン用のスライドショー。新しい写真が届くと、投稿者の名前とアイコン付きで5秒間ポップアップ表示します
- ゲスト全員へのLINE一斉配信（投票ページの案内など）
- 特別賞の選定と、結果発表のスライド（第3位 → 第2位 → 第1位 → 特別賞）
- 全写真を投稿者名付きのファイル名でZIP一括ダウンロード

## 技術スタック

- Ruby 3.3.0 / Ruby on Rails 7.1 / Puma
- LINE Messaging API（写真の受信、返信、一斉配信）
- LINEログイン + OmniAuth + Devise（ゲストの認証）、Devise（運営の認証）
- Action Cable（新着写真をスクリーンへプッシュ）
- Active Storage（原寸とプレビューの2種類を保存）
- SQLite（開発）/ PostgreSQL（本番）
- Bootstrap 5 / Swiper.js

## 画面とエンドポイント

| パス | 用途 | 認証 |
| --- | --- | --- |
| `/` | 投票ページ | ゲスト（LINEログイン） |
| `/master` | 運営メニュー | 運営 |
| `/master/pictures` | スライドショー（会場スクリーン用） | 運営 |
| `/master/broadcast/new` | LINE一斉配信 | 運営 |
| `/master/results/new` | 特別賞の選定 | 運営 |
| `/master/results/presentation` | 結果発表 | 運営 |
| `/master/pictures/download` | 全写真のZIPダウンロード | 運営 |
| `/api/line_messaging` | LINEのWebhook受信 | LINEの署名検証 |

## セットアップ

### 必要なもの

- Ruby 3.3.0
- Node.js（アセットのビルドに使うJavaScriptランタイムとして必要です）
- LINE Developers のチャネル2つ（Messaging API と LINEログイン）

### LINE側の設定

[LINE Developers コンソール](https://developers.line.biz/console/)で、同じプロバイダーの下にチャネルを2つ作ります。同じプロバイダーにしないと、投稿したユーザーと投票するユーザーのIDが一致しません。

- **Messaging API チャネル**: Webhook URL に `https://<ドメイン>/api/line_messaging` を設定し、Webhookの利用をオンにします。
- **LINEログイン チャネル**: コールバックURL に `https://<ドメイン>/users/auth/line/callback` を設定します。

### 環境変数

プロジェクト直下に `.env` を作って設定します（`dotenv-rails` が読み込みます）。

| 変数名 | 内容 |
| --- | --- |
| `MESSAGING_CHANNEL_SECRET` | Messaging API チャネルのチャネルシークレット |
| `MESSAGING_CHANNEL_TOKEN` | Messaging API チャネルのチャネルアクセストークン |
| `LOGIN_CHANNEL_ID` | LINEログイン チャネルのチャネルID |
| `LOGIN_CHANNEL_SECRET` | LINEログイン チャネルのチャネルシークレット |

本番環境ではこれに加えて、`SECRET_KEY_BASE` と、PostgreSQLの接続情報（`POSTGRE_HOST`、`POSTGRE_PORT`、`POSTGRE_USER`、`POSTGRE_PASSWORD`、`POSTGRE_DATABASE`、`POSTGRE_SCHEMA`）が必要です。

### 起動

```bash
bundle install
bin/rails db:prepare
bin/rails server
```

LINEのWebhookは公開されたHTTPSのURLにしか届かないので、手元で写真の投稿を試すにはトンネルツールなどでローカルのサーバーを公開する必要があります。

### 運営アカウントの作成

運営アカウントには登録画面がありません。Railsコンソールから作成します。

```bash
bin/rails console
```

```ruby
MasterUser.create!(email: "you@example.com", password: "任意のパスワード")
```

作成後、`/master_users/sign_in` からログインできます。

### 本番で動かす場合

`config/environments/production.rb` に、ドメインが直接書かれています。自分のドメインに書き換えてください。

- `config.hosts`
- `config.action_cable.url`
- `config.action_cable.allowed_request_origins`

## 当日の流れ

1. 受付でQRコードを配り、ゲストに公式アカウントを友だち追加してもらう
2. スクリーンに `/master/pictures` を全画面で映しておく
3. 歓談中、ゲストがLINEで写真を送る
4. `/master/broadcast/new` から投票ページのURLを一斉配信する
5. `/master/results/new` で特別賞を選ぶ
6. `/master/results/presentation` で結果を発表する

## カスタマイズする箇所

- ボットの返信メッセージ: `app/controllers/api/line_messaging_controller.rb`
- ロゴとスライドショーのダミー画像: `app/assets/images/`

## 制限事項

- 投票は1人で何回でも押せます（回数制限はありません）。
- Action Cable のアダプターは `async` なので、サーバーは1プロセスで動かす前提です。
- 画像はサーバーのローカルディスクに保存します。
- 結果発表の画面は、写真が3枚以上あり、特別賞が選ばれている状態で開く必要があります。
- 自動テストはありません。
