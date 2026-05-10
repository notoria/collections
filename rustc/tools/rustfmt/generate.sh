#!/bin/sh

echo "["
cargo fmt -- --print-config default | sed -e 's/$/,/'
echo "]."
