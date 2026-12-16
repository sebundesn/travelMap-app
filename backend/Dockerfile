# --- build stage -------------------------------------------------------------
FROM golang:1.26-alpine AS builder
WORKDIR /src

# pgx is a pure-Go Postgres driver (no cgo), so we can build a fully static,
# distroless-compatible binary.
ENV CGO_ENABLED=0

COPY go.mod go.sum ./
RUN go mod download

COPY . .
RUN go build -trimpath -ldflags="-s -w" -o /out/travelmap-backend . && \
    mkdir -p /out/uploads

# --- runtime stage -----------------------------------------------------------
FROM gcr.io/distroless/static-debian12:nonroot
WORKDIR /app

COPY --from=builder /out/travelmap-backend ./travelmap-backend
# distroless has no shell, so the upload mount point is created in the build
# stage and copied with the nonroot (65532) owner.
COPY --from=builder --chown=nonroot:nonroot /out/uploads ./uploads

# DATABASE_URL and JWT_SECRET must be supplied at runtime.
ENV UPLOAD_DIR=/app/uploads \
    PORT=8080

EXPOSE 8080
USER nonroot:nonroot
ENTRYPOINT ["/app/travelmap-backend"]
