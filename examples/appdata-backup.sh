#!/bin/bash
# Nightly app backup: dump live databases, then copy everything.
# Needs sqlite3 and rsync. Run as root from a systemd timer or cron.
# Adapted from the script I run; test it on your own setup.
set -euo pipefail

SRC=/opt/appdata
DEST_MOUNT=/mnt/files
DEST=$DEST_MOUNT/appdata
DUMPS=$SRC/db-dumps

# Listing the path wakes an on-demand mount. Without this check, a missing
# mount would send the backup to the boot drive.
ls "$DEST_MOUNT" >/dev/null
if ! findmnt -t nfs,nfs4,ext4 --mountpoint "$DEST_MOUNT" >/dev/null; then
  echo "$DEST_MOUNT is not mounted" >&2
  exit 1
fi

umask 077
mkdir -p "$DUMPS" "$DEST"

# SQLite apps
sqlite3 "$SRC/vaultwarden/data/db.sqlite3" ".backup '$DUMPS/vaultwarden.sqlite3.tmp'"
mv "$DUMPS/vaultwarden.sqlite3.tmp" "$DUMPS/vaultwarden.sqlite3"

# Postgres apps, for example Immich
# docker exec immich_postgres pg_dump -U postgres immich > "$DUMPS/immich.sql.tmp"
# mv "$DUMPS/immich.sql.tmp" "$DUMPS/immich.sql"

# Exit code 24 means a file vanished mid-copy, which is normal for live apps.
# --no-owner/group/perms is for NFS shares that squash root, so note file
# ownership yourself: a restore will need it set again.
# --delete mirrors deletions too, so this alone is not version history.
rc=0
rsync -a --delete --no-owner --no-group --no-perms --omit-dir-times \
  --exclude='*-wal' --exclude='*-shm' \
  --exclude='plex/config/Library/Application Support/Plex Media Server/Cache/' \
  "$SRC/" "$DEST/" || rc=$?
[ "$rc" -eq 0 ] || [ "$rc" -eq 24 ] || exit "$rc"
