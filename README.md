# travelMap

訪れた場所を地図に記録する旅の記録アプリです。場所ごとに写真・短い動画のアルバム、訪問統計、フレンドとランキングの機能があります。

## 構成

| ディレクトリ | 内容 |
| --- | --- |
| `backend/` | Go（標準 `net/http`）のAPIサーバ。DBは PostgreSQL（pgx）、認証は bcrypt と JWT の HttpOnly Cookie |
| `frontend/` | Next.js（App Router）。地図は Google Maps（`@vis.gl/react-google-maps`） |

```
ブラウザ ──> Next.js (:3000) ──fetch──> Go API (:8080) ──> PostgreSQL (:5432)
                                            └─> ./uploads（写真・動画）
```

## ローカルでの起動

前提：Docker と Docker Compose、make、openssl

```bash
make up
```

http://localhost:3000 を開きます（API は http://localhost:8080）。

- 初回は `deploy/compose/.env` が作られ、`JWT_SECRET` がランダムに設定されます。地図を表示するには、このファイルに Google Maps の API キーを書いて、もう一度 `make up` を実行します
- テーブルは API の起動時に自動で作成されます
- `make logs` でログを表示、`make down` で停止、`make clean` で DB と写真のデータも削除します

### Docker を使わずに動かす場合

前提：Go 1.26 以降、Node.js 20 以降、PostgreSQL 16 以降

```bash
# API
cd backend
cp .env.example .env   # JWT_SECRET に `openssl rand -hex 32` の出力を設定する（未設定だと起動しない）
set -a; . ./.env; set +a
go run .

# フロントエンド（別のターミナルで）
cd frontend
cp .env.example .env.local   # Google Maps の API キーを設定する
npm ci && npm run dev
```

**テスト**

```bash
cd backend && go test ./...
```
