# syntax=docker/dockerfile:1
# phev2mqtt-nxt built from this source tree.
# Cross-compiles on the build machine (BUILDPLATFORM), so building an arm64
# image for a Raspberry Pi on a PC is fast. CGO is off, so the binary is static.

FROM --platform=$BUILDPLATFORM golang:1.26-alpine AS build
ARG TARGETOS
ARG TARGETARCH
ARG TARGETVARIANT
ARG VERSION=dev
# Last v* tag without the "v", shown in the web interface.
ARG RELEASE=
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN GOARM="${TARGETVARIANT#v}" CGO_ENABLED=0 GOOS="$TARGETOS" GOARCH="$TARGETARCH" \
    go build -trimpath \
      -ldflags "-s -w -X github.com/buxtronix/phev2mqtt/cmd.Version=${VERSION} -X github.com/buxtronix/phev2mqtt/cmd.Release=${RELEASE}" \
      -o /out/phev2mqtt .

FROM alpine:3.22
RUN apk add --no-cache ca-certificates tzdata
COPY --from=build /out/phev2mqtt /usr/local/bin/phev2mqtt

# Settings saved from the web interface (settings.yaml) are kept in /data.
ENV STATE_DIRECTORY=/data
VOLUME ["/config", "/data"]

ENTRYPOINT ["/usr/local/bin/phev2mqtt", "--config", "/config/config.yaml"]
CMD ["client", "mqtt"]
