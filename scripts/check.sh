#!/usr/bin/env sh
# Gate for FlowDrop: type check, tests, lint. Requires `blood` on PATH (see README.md).
set -eu
cd "$(dirname "$0")/.."
blood check
blood test --engine native
blood lint
