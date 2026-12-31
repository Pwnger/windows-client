#!/bin/sh
# Builds lyrebird of the Tor Project: the helper that disguises bridges (obfs4, webtunnel, snowflake, meek).
#     tools/lyrebird.sh <lyrebird.exe>
# Needs Go. The program works without it, but cannot use such bridges.
set -e
VERSION=0.10.2 # newest: https://gitlab.torproject.org/tpo/anti-censorship/pluggable-transports/lyrebird.git
COMMIT=0b5d00a0abb2ba558b242713be19a96b377a64fd
# The same compiler everywhere: `go` fetches it itself and checks its sum.
GO=1.27.5 # newest: https://go.googlesource.com/go
export GOTOOLCHAIN=go$GO
mkdir -p "$(dirname "$1")"
out=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
src=$(mktemp -d)
trap 'rm -rf "$src"' EXIT
git clone -q --depth 1 -b "$VERSION" -c advice.detachedHead=false \
    https://gitlab.torproject.org/tpo/anti-censorship/pluggable-transports/lyrebird.git "$src"
cd "$src"
[ "$(git rev-parse HEAD)" = "$COMMIT" ] || { echo "the tag $VERSION points to other code" >&2; exit 1; }
# windowsgui: otherwise a black window of the console opens together with it. checklinkname=0 is asked for by the anet library.
CGO_ENABLED=0 GOOS=windows GOARCH="$(go env GOHOSTARCH)" go build -trimpath -buildvcs=false \
    -ldflags="-s -w -H=windowsgui -checklinkname=0 -X main.lyrebirdVersion=$VERSION" -o "$out" ./cmd/lyrebird
