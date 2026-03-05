#!/bin/bash
# clean.sh - Mantiene únicamente el último backup

BACKUP_DIR="/backups"

echo "[$(date)] Iniciando limpieza de backups antiguos en ${BACKUP_DIR}..."

# Contar cuántos archivos de backup hay
BACKUP_COUNT=$(ls -1q ${BACKUP_DIR}/backup_*.sql 2>/dev/null | wc -l)

if [ "$BACKUP_COUNT" -le 1 ]; then
    echo "[$(date)] Hay $BACKUP_COUNT backups. No se requiere limpieza (se mantiene al menos el más reciente)."
else
    # ls -1t: Lista un archivo por línea, ordenado por tiempo (el más nuevo arriba)
    # tail -n +2: Omite la primera línea (el archivo más reciente) y muestra el resto
    # xargs -r rm -f: Borra todos los archivos que pasan por pipe
    ls -1t ${BACKUP_DIR}/backup_*.sql | tail -n +2 | xargs -r rm -f
    
    echo "[$(date)] Limpieza completada. Se mantuvo únicamente el backup más reciente."
fi
