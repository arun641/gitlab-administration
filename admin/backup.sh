#!/usr/bin/env bash
#
# backup.sh — back up a containerised GitLab: application data + config.
# Keeps the most recent N backups.
#
set -euo pipefail

CONTAINER="${CONTAINER:-gitlab}"
BACKUP_DIR="${BACKUP_DIR:-/srv/gitlab/backups}"
KEEP="${KEEP:-7}"

command -v docker >/dev/null || { echo "docker not found" >&2; exit 1; }
mkdir -p "$BACKUP_DIR"

echo "1/3 creating GitLab application backup..."
docker exec -t "$CONTAINER" gitlab-backup create STRATEGY=copy

echo "2/3 backing up /etc/gitlab (config + secrets)..."
stamp="$(date +%Y%m%d-%H%M%S)"
docker exec -t "$CONTAINER" tar czf "/var/opt/gitlab/backups/etc-gitlab-${stamp}.tgz" -C /etc gitlab
docker cp "${CONTAINER}:/var/opt/gitlab/backups/." "$BACKUP_DIR/"

echo "3/3 pruning old backups (keeping ${KEEP})..."
ls -1t "$BACKUP_DIR"/*_gitlab_backup.tar 2>/dev/null | tail -n +$((KEEP+1)) | xargs -r rm -f
ls -1t "$BACKUP_DIR"/etc-gitlab-*.tgz     2>/dev/null | tail -n +$((KEEP+1)) | xargs -r rm -f

echo "backup complete -> $BACKUP_DIR"
