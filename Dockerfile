# syntax=docker/dockerfile:1

# Builder stage: clone and build the Go application
FROM golang:1.20-alpine AS builder

RUN apk add --no-cache git build-base

WORKDIR /src

# Clone the repo and build the binary
RUN git clone https://github.com/legolasbo/smartmeterBridge.git . \
 && go env -w GOPROXY=https://proxy.golang.org,direct \
 && go build -o /out/smartmeter-bridge .

# Final image based on the original baseimage
FROM ghcr.io/linuxserver/baseimage-alpine:amd64-edge

# Copy the built binary from the builder stage
COPY --from=builder /out/smartmeter-bridge /root/smartmeter-bridge-linux-amd64

RUN chmod 755 /root/smartmeter-bridge-linux-amd64

# copy local files
COPY root/ /

VOLUME /etc/smartmeter-bridge/

# default command
ENTRYPOINT ["/root/smartmeter-bridge-linux-amd64"]
