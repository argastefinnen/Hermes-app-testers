#!/usr/bin/env bash
# Decrypts artifacts fetched by `tools/gh-testers download <run> <dir>` (no gh CLI needed).
# Same checks as scripts/collect.sh: relative regular files only.
# Usage: bash tools/decrypt.sh <dir with *.zip> [private key]
set -euo pipefail
DIR=$1; PRIV=${2:-$HOME/.config/app-testers/results_private.pem}
cd "$DIR"
for z in *.zip; do n=${z%.zip}; mkdir -p "enc/$n"; python3 -m zipfile -e "$z" "enc/$n"; done
for key in enc/*/*.key.bin; do
  name=$(basename "$key" .key.bin); d=$(dirname "$key"); tgz="$d/$name.tgz"
  pass=$(openssl pkeyutl -decrypt -inkey "$PRIV" -pkeyopt rsa_padding_mode:oaep -in "$key")
  printf '%s\n' "$pass" | openssl enc -d -aes-256-cbc -pbkdf2 -in "$d/$name.tgz.enc" -pass stdin -out "$tgz"
  if tar tzf "$tgz" | grep -E '(^|/)\.\.(/|$)|^/' >/dev/null || tar tvzf "$tgz" | grep -Ev '^[-d]' >/dev/null; then
    echo "refusing $name: unsafe archive member"; rm -f "$tgz"; exit 1
  fi
  mkdir -p "$name"; tar xzf "$tgz" -C "$name"; rm -f "$tgz"
  echo "decrypted $name: $(find "$name" -type f | wc -l) files"
done
