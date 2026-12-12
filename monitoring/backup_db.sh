#!/usr/bin/env bash
set -euo pipefail

# Run this on the DB VM (or via cron) before deploying schema/data changes
BACKUP_DIR="${BACKUP_DIR:-$HOME/db-backups}"
DB_NAME="${DB_NAME:-appdb}"
DB_USER="${DB_USER:-app}"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BACKUP_FILE="${BACKUP_DIR}/${DB_NAME}_${TIMESTAMP}.sql"

mkdir -p "$BACKUP_DIR"
pg_dump -U "$DB_USER" -h localhost -d "$DB_NAME" -F p -f "$BACKUP_FILE"
gzip "$BACKUP_FILE"

echo "Backup created: ${BACKUP_FILE}.gz"
