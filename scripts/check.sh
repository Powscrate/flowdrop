#!/usr/bin/env sh
# Gate for FlowDrop: type check, tests (no verdict cache, so every test really runs), lint.
# Requires `blood` on PATH and the OpenSSL development symlink on Linux (see README.md).
set -eu
cd "$(dirname "$0")/.."
export BLOOD_NO_VERDICT_CACHE=1
blood check
blood test --engine native
blood lint
