#!/usr/bin/env bash
# Upload a file to Azure Blob Storage using the VM's managed identity.
# Usage: upload-to-blob.sh <storage-account> <container> <local-file> [blob-name]

# Azure run-command starts scripts with sh, so re-launch under bash if needed.
if [ -z "${BASH_VERSION:-}" ]; then exec bash "$0" "$@"; fi

set -euo pipefail

ACCOUNT="${1:?storage account name required}"
CONTAINER="${2:?container name required}"
FILE="${3:?local file path required}"
BLOB="${4:-$(hostname)/$(date -u +%Y/%m/%d)/$(basename "$FILE")}"

log() { echo "$(date -u +%FT%TZ) $*"; }

[[ -r "$FILE" ]] || { log "ERROR: cannot read $FILE"; exit 1; }

TOKEN=$(curl -sS -f -H "Metadata: true" \
  "http://169.254.169.254/metadata/identity/oauth2/token?api-version=2018-02-01&resource=https%3A%2F%2Fstorage.azure.com%2F" \
  | python3 -c 'import sys,json; print(json.load(sys.stdin)["access_token"])')

BLOB_ENC=$(python3 -c 'import sys,urllib.parse; print(urllib.parse.quote(sys.argv[1]))' "$BLOB")
URL="https://${ACCOUNT}.blob.core.windows.net/${CONTAINER}/${BLOB_ENC}"
OUT=$(mktemp)

STATUS=$(curl -sS -o "$OUT" -w '%{http_code}' -X PUT "$URL" \
  -H "Authorization: Bearer ${TOKEN}" \
  -H "x-ms-version: 2022-11-02" \
  -H "x-ms-blob-type: BlockBlob" \
  --data-binary @"$FILE")

if [[ "$STATUS" == "201" ]]; then
  log "OK uploaded $FILE -> $URL"
else
  log "FAILED HTTP $STATUS"; cat "$OUT" >&2; rm -f "$OUT"; exit 1
fi
rm -f "$OUT"