FROM postgres:16-alpine

# Copiar script de inicialización
# Se ejecutará automáticamente al iniciar el contenedor por primera vez
COPY init.sql /docker-entrypoint-initdb.d/
