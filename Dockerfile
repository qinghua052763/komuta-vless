FROM golang:1.27-alpine AS builder
RUN apk add --no-cache git ca-certificates
WORKDIR /src
RUN git clone --depth 1 --branch v26.11.9 https://github.com/XTLS/Xray-core.git .
RUN go get github.com/pion/dtls/v3@v3.1.16 && go mod tidy
RUN CGO_ENABLED=0 go build -o /xray -trimpath -ldflags="-s -w" ./main
FROM alpine:3.24
RUN apk add --no-cache ca-certificates
COPY --from=builder /xray /usr/bin/xray
COPY config.json /etc/xray/config.json
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh
EXPOSE 8080
CMD ["/entrypoint.sh"]
