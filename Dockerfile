FROM --platform=$BUILDPLATFORM golang:1.27-alpine AS builder
WORKDIR /app
COPY go.mod go.sum ./
RUN go mod download
COPY . .
ARG VERSION=dev
ARG TARGETARCH
RUN CGO_ENABLED=0 GOOS=linux GOARCH=$TARGETARCH go build -trimpath -ldflags="-X main.Version=${VERSION}" -o /migrator .

FROM gcr.io/distroless/static-debian12:nonroot
COPY --from=builder /migrator /migrator
EXPOSE 8080
ENTRYPOINT ["/migrator"]
