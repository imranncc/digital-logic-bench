#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
for bench in tests/*.sv; do
    name=$(basename "$bench" .sv)
    iverilog -g2012 -Wall -s "${name}_test" -o "$work/test" rtl/*.sv "$bench"
    vvp "$work/test"
done
