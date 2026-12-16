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

前提：Go 1.26 以降、Node.js 20 以降、PostgreSQL 16 以降（Docker でも可）

**1. PostgreSQL**

```bash
docker run -d --name travelmap-db -p 5432:5432 \
  -e POSTGRES_USER=travelmap -e POSTGRES_PASSWORD=travelmap -e POSTGRES_DB=travelmap \
  postgres:16
```

**2. API**

```bash
cd backend
cp .env.example .env
# .env の JWT_SECRET に `openssl rand -base64 48` の出力を設定する（未設定だと起動しない）
set -a; . ./.env; set +a
go run .
```

テーブルは起動時に自動で作成されます。

**3. フロントエンド**

```bash
cd frontend
cp .env.example .env.local   # Google Maps の API キーを設定する
npm ci
npm run dev
```

http://localhost:3000 を開きます。

**テスト**

```bash
cd backend && go test ./...
```
