# Compiled on the build machine for each target platform (GOOS/GOARCH), and the final stage only copies files: an
# arm64 image needs no emulation.
FROM --platform=$BUILDPLATFORM golang:1.27.5-alpine3.25 AS build
ARG TARGETOS TARGETARCH
WORKDIR /workspace
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 GOOS=$TARGETOS GOARCH=$TARGETARCH go build -trimpath -o webhook -ldflags '-s -w' .

# ------------------------------
FROM alpine:3.25.1
COPY --from=build /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/ca-certificates.crt
COPY --from=build /workspace/webhook /usr/local/bin/webhook
ENTRYPOINT ["webhook"]
