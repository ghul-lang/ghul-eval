#!/bin/sh

# Runs the example and compares what it prints with run.expected. The
# example's evaluations are compiled for the same target as the example.
#
#   ./check.sh llvm
#   ./check.sh dotnet

set -eu

cd "$(dirname "$0")"

EVAL_TARGET="$1" ghul run --target "$1" | diff run.expected -
