#!/bin/bash
# entrypoint.sh - Configura cron y arranca el demonio

# 1. Guardar las variables de entorno de BD para que los scripts cron las vean
if [ -n "$PGHOST" ]; then
    echo "export PGHOST=${PGHOST}" > /root/pg_env.sh
    echo "export PGUSER=${PGUSER}" >> /root/pg_env.sh
    echo "export PGPASSWORD=${PGPASSWORD}" >> /root/pg_env.sh
    echo "export PGDATABASE=${PGDATABASE}" >> /root/pg_env.sh
fi

SERVICE_TYPE=$1
LOG_FILE="/var/log/cron_task.log"
touch $LOG_FILE

# 2. Configurar el crontab según el tipo de servicio especificado en docker-compose.yml
if [ "$SERVICE_TYPE" = "backup" ]; then
    echo "Configurando servicio CRON para realizar BACKUP (cada 2 horas)..."
    # * */2 * * * = minuto 0, cada 2 horas
    echo "0 */2 * * * bash -c 'source /root/pg_env.sh && /usr/local/bin/backup.sh >> ${LOG_FILE} 2>&1'" > /etc/crontabs/root
elif [ "$SERVICE_TYPE" = "clean" ]; then
    echo "Configurando servicio CRON para LIMPIEZA (cada 4 horas)..."
    # * */4 * * * = minuto 0, cada 4 horas
    echo "0 */4 * * * bash -c '/usr/local/bin/clean.sh >> ${LOG_FILE} 2>&1'" > /etc/crontabs/root
else
    echo "Error: Tipo de servicio desconocido ($SERVICE_TYPE). Usa 'backup' o 'clean'."
    exit 1
fi

# 3. Redirigir los logs de las tareas cron a la salida estándar de Docker
tail -f $LOG_FILE &

# 4. Iniciar el demonio cron en primer plano
echo "Iniciando crond..."
exec crond -f -l 8
