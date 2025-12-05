# Drupal Docker環境

Docker Composeを使用したDrupal 10の開発環境です。

## 構成

- **Drupal 10**: PHP 8.2 + PHP-FPM
- **MariaDB 10.11**: データベース
- **Nginx**: Webサーバー

## 前提条件

- Docker
- Docker Compose

## 起動方法

### 1. 環境変数の設定

`.env`ファイルを確認し、必要に応じてデータベースの認証情報を変更してください。

### 2. コンテナのビルドと起動

```bash
docker compose up -d --build
```

初回起動時はDrupalのダウンロードとビルドに時間がかかります（5〜10分程度）。

### 3. Drupalのインストール

ブラウザで http://localhost:8080 にアクセスし、Drupalのインストールウィザードを完了させてください。

**データベース設定:**
- データベース名: `drupal`
- ユーザー名: `drupal`
- パスワード: `drupal`
- ホスト: `db`
- ポート: `3306`

### または、Drushを使用してインストール

```bash
docker compose exec drupal ./vendor/bin/drush site:install standard \
  --db-url=mysql://drupal:drupal@db:3306/drupal \
  --site-name="My Drupal Site" \
  --account-name=admin \
  --account-pass=admin \
  -y
```

## コマンド

### コンテナの起動
```bash
docker compose up -d
```

### コンテナの停止
```bash
docker compose down
```

### ログの確認
```bash
docker compose logs -f
```

### Drushコマンドの実行
```bash
docker compose exec drupal ./vendor/bin/drush <command>
```

例: キャッシュクリア
```bash
docker compose exec drupal ./vendor/bin/drush cr
```

### データベースへの接続
```bash
docker compose exec db mysql -u drupal -pdrupal drupal
```

## ディレクトリ構造

```
.
├── docker-compose.yml    # Docker Compose設定
├── Dockerfile            # Drupalコンテナの設定
├── nginx/
│   └── default.conf      # Nginx設定
├── modules/              # カスタムモジュール用ディレクトリ
├── themes/               # カスタムテーマ用ディレクトリ
└── .env                  # 環境変数
```

## カスタムモジュール・テーマの開発

- カスタムモジュールは `modules/` ディレクトリに配置してください
- カスタムテーマは `themes/` ディレクトリに配置してください

これらのディレクトリはコンテナ内の対応するパスにマウントされます。

## トラブルシューティング

### パーミッションエラーが発生する場合

```bash
docker compose exec drupal chmod -R 777 /var/www/html/web/sites/default/files
```

### データベース接続エラーが発生する場合

MariaDBコンテナが完全に起動するまで待ってください。ヘルスチェックが設定されていますが、初回起動時は少し時間がかかることがあります。

```bash
docker compose logs db
```

### 完全にリセットしたい場合

```bash
docker compose down -v
docker compose up -d --build
```

**注意:** `-v`オプションを使用するとすべてのデータが削除されます。

