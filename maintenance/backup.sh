#!/bin/bash
# backup.sh - Realiza el dump de la base de datos

BACKUP_DIR="/backups"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BACKUP_FILE="${BACKUP_DIR}/backup_${TIMESTAMP}.sql"

echo "[$(date)] Iniciando backup en ${BACKUP_FILE}..."

# pg_dump usa automáticamente las variables de entorno (PGHOST, PGUSER, etc.)
pg_dump -h "$PGHOST" -U "$PGUSER" -d "$PGDATABASE" -f "$BACKUP_FILE"

if [ $? -eq 0 ]; then
    echo "[$(date)] Backup completado exitosamente."
else
    echo "[$(date)] Error al realizar el backup."
    exit 1
fi
