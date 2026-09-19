#!/bin/bash
# Simple shell script to dump the MariaDB database and zip the wp-content folder

# Determine the absolute path of the script's parent directory (project root)
PROJECT_ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
BACKUP_DIR="${PROJECT_ROOT}/backups"
TIMESTAMP=$(date +"%F_%H-%M-%S")
DB_CONTAINER="wp_db"

# Create backup directory
mkdir -p "$BACKUP_DIR"

# Source the .env file to get variables
if [ -f "${PROJECT_ROOT}/.env" ]; then
    source "${PROJECT_ROOT}/.env"
else
    echo "Error: .env file not found!"
    exit 1
fi

echo "Starting backup process at $TIMESTAMP..."

# 1. Dump database
echo "Dumping the database..."
docker exec "$DB_CONTAINER" mariadb-dump -u root -p"${DB_ROOT_PASSWORD}" "${DB_NAME}" > "${BACKUP_DIR}/db_backup_${TIMESTAMP}.sql"

# 2. Archive wp-content
echo "Zipping wp-content..."
tar -czf "${BACKUP_DIR}/wp_content_${TIMESTAMP}.tar.gz" -C "${PROJECT_ROOT}" wp-content

# 3. Compress DB dump
echo "Compressing the database dump..."
gzip "${BACKUP_DIR}/db_backup_${TIMESTAMP}.sql"

echo "Backup completed successfully! Files are located in: $BACKUP_DIR"
