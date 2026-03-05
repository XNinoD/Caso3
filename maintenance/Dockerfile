FROM alpine:3.19

# Instalar cliente de PostgreSQL para ejecutar pg_dump
# Instalar bash para la ejecución confiable de scripts
RUN apk add --no-cache postgresql-client bash tzdata

# Crear directorio de trabajo
WORKDIR /usr/local/bin

# Copiar los scripts de la máquina host al contenedor
COPY backup.sh .
COPY clean.sh .
COPY entrypoint.sh .

# Dar permisos de ejecución
RUN chmod +x backup.sh clean.sh entrypoint.sh

# Configurar el script de entrada (entrypoint)
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
