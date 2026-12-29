#!/usr/bin/env sh
# End-to-end check on loopback with a built binary: starts a receiver, pairs a second device with
# it (both sides confirm the same code), sends a random 3 MiB file and compares SHA-256 digests.
# Everything lives in a temporary directory; the real home directory is not touched.
#
#   blood build -o /tmp/flowdrop && FD_BIN=/tmp/flowdrop sh scripts/smoke.sh
set -eu

BIN=${FD_BIN:-flowdrop}
WORK=$(mktemp -d)
SERVER=""
cleanup() {
    exec 3>&- 2>/dev/null || true
    if [ -n "$SERVER" ]; then kill "$SERVER" 2>/dev/null || true; fi
    if [ -z "${FD_KEEP:-}" ]; then rm -rf "$WORK"; else echo "smoke: kept $WORK" >&2; fi
}
trap cleanup EXIT

mkdir -p "$WORK/home"
mkfifo "$WORK/in"
# The receiver reads its confirmation from this pipe; holding fd 3 open keeps the pipe alive.
exec 3<>"$WORK/in"
HOME="$WORK/home" FLOWDROP_HOME="$WORK/a" "$BIN" serve < "$WORK/in" > "$WORK/server.log" 2>&1 &
SERVER=$!
sleep 2

# Pairing: the device "Portable" confirms; the receiver confirms through the pipe.
(sleep 1; echo o >&3) &
printf 'o\n' | HOME="$WORK/home" FLOWDROP_HOME="$WORK/b" timeout 60 "$BIN" pair 127.0.0.1 > "$WORK/pair.log"
grep -q "Appairé avec" "$WORK/pair.log"
sleep 1
grep -q "Appairé avec" "$WORK/server.log"

# Transfer.
head -c 3145745 /dev/urandom > "$WORK/data.bin"
HOME="$WORK/home" FLOWDROP_HOME="$WORK/b" timeout 60 "$BIN" send 127.0.0.1 "$WORK/data.bin" > "$WORK/send.log"
sleep 1
sent=$(sha256sum "$WORK/data.bin" | cut -d' ' -f1)
got=$(sha256sum "$WORK/home/FlowDrop/data.bin" | cut -d' ' -f1)
if [ "$sent" != "$got" ]; then
    echo "smoke: SHA-256 mismatch" >&2
    exit 1
fi

# An unpaired device is refused.
if HOME="$WORK/home" FLOWDROP_HOME="$WORK/c" "$BIN" init >/dev/null 2>&1 && \
   HOME="$WORK/home" FLOWDROP_HOME="$WORK/c" timeout 60 "$BIN" send 127.0.0.1 "$WORK/data.bin" >/dev/null 2>&1; then
    echo "smoke: an unpaired device was accepted" >&2
    exit 1
fi

echo "smoke: OK (pairing, transfer with matching SHA-256, unpaired device refused)"
