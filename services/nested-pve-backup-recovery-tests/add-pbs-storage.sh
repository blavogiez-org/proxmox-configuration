#!/usr/bin/env bash
set -euo pipefail

SECRETS_FILE="$(dirname "$0")/secrets.enc.yml"
TARGET="${1:-admin@192.168.10.17}"

PBS_TOKEN_SECRET="$(sops -d --extract '["pbs_token_secret"]' "$SECRETS_FILE")"
PBS_ENCRYPTION_KEY="$(sops -d --extract '["pbs_encryption_key"]' "$SECRETS_FILE")"

printf '%s' "$PBS_ENCRYPTION_KEY" | ssh "$TARGET" "set -euo pipefail
TMPKEY=\$(mktemp)
trap 'rm -f \"\$TMPKEY\"' EXIT
chmod 600 \"\$TMPKEY\"
cat > \"\$TMPKEY\"
sudo pvesm add pbs remote-pbs-s3 \
  --server 192.168.10.15 \
  --datastore ovh-s3 \
  --username 'pbs-client-pve1@pbs!ovh-s3-backup' \
  --password $(printf '%q' "$PBS_TOKEN_SECRET") \
  --fingerprint '8c:99:93:82:cf:b7:5b:dc:12:90:97:f6:19:4d:c9:77:3a:ef:10:02:64:1b:5d:b5:06:13:c8:e7:23:10:c7:74' \
  --encryption-key \"\$TMPKEY\" \
  --content backup"
