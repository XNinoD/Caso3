# Solución de Caso Técnico - PostgreSQL Containerizado

Este repositorio contiene la arquitectura completa y dockerizada para un entorno PostgreSQL que incluye servicios automatizados de respaldo (backup) y limpieza (clean) usando cron.

## 🏗 Arquitectura

El ecosistema se divide en tres contenedores orquestados mediante `docker-compose.yml`:

1. **`db` (Base de Datos):**
    * Basado en la imagen oficial `postgres:16-alpine`.
    * Ejecuta inicialmente un script `init.sql` para poblar datos de prueba.
    * Persistencia de datos en el volumen administrado `pgdata` (`/var/lib/postgresql/data`).
    * Cuenta con un **Healthcheck** (`pg_isready`) para asegurar que el motor esté listo para recibir conexiones antes de iniciar las tareas de mantenimiento.
2. **`backup` (Servicio de Respaldo):**
    * Imagen personalizada basada en Alpine con cliente PostgreSQL instalado.
    * **No expone puertos** al host, lo que lo aísla de la red externa.
    * Cuenta con un demonio `cron` (`crond`) ejecutándose en primer plano.
    * Realiza un `pg_dump` **cada 2 horas** conectándose internamente al `db` y almacena el archivo en el volumen `pgbackups` con el formato `backup_YYYYMMDD_HHMMSS.sql`.
    * Configurado con dependencia `service_healthy`.
3. **`clean` (Servicio de Limpieza):**
    * Comparte la misma imagen base `custom_pg_maintenance` que el contenedor de backup para optimizar espacio (multiuso mediante un `entrypoint.sh`).
    * **No expone puertos** y también corre su propio `crond`.
    * Se activa **cada 4 horas** y ejecuta un `clean.sh` que evalúa el volumen `pgbackups`. Borra todos los backups antiguos asegurándose de **dejar intacto** el backup más reciente en el volumen compartido.

### 🌐 Red y Volúmenes Persistentes

* **Red:** `exam_network` (Tipo: Bridge). La red aísla el entorno.
* **Volúmenes:** `pgdata` para base de datos y `pgbackups` compartido entre los contenedores de mantenimiento.
* **Restart policies:** Los servicios incorporan `restart: always` y `restart: unless-stopped` para recuperación automática de fallos.

---

## 🚀 Cómo Desplegar el Entorno

Para levantar el entorno asegurando su inicialización desde cero y la construcción de las nuevas imágenes, simplemente ejecuta desde la raíz de este directorio:

```bash
docker-compose up --build -d
```

Validarás en la consola de tu terminal que los 3 contenedores: `postgres_db`, `pg_backup` y `pg_clean` entran en funcionamiento sin errores, lo que significa que el crond local estará planificado y esperando activar.

---

## 🔎 Verificación de Logs de Cron

Todos los outputs de `stdout`/`stderr` de los scripts (`backup.sh` y `clean.sh`) disparados por cron dentro de Alpine son interceptados y redirigidos hacia el stdout de Docker mediante un proceso `tail -f`.

Para ver los registros en vivo del **Servicio de Backup**:

```bash
docker logs -f pg_backup
```

Para ver los registros del **Servicio de Limpieza**:

```bash
docker logs -f pg_clean
```

---

## 📷 Guía de Evidencias (Capturas de Pantalla solicitadas)

Si vas a entregar evidencia del caso técnico, asegúrate de tomar las siguientes capturas:

1. **Imágenes Creadas:**
    * Ejecuta `docker images | grep -E "custom_|postgres"`
    * *Captura:* Mostrará las nuevas imágenes `custom_pg_maintenance` y base de datos local empaquetadas.
2. **Levantamiento y Healthcheck:**
    * Ejecuta `docker ps` o `docker-compose ps`
    * *Captura:* Demuestra que el contenedor base principal (`db`) marca el estado como `(healthy)` y los dos servicios de mantenimiento aparecen en el estado `Up`.
3. **Archivos Creados en Volumen de Backup:**
    * Para validar que se guarda la persistencia correctamente, entra al contenedor al directorio `/backups` y enlista los archivos. Puedes forzar la creación de un backup de prueba:
    * Ejecuta: `docker exec -it pg_backup /usr/local/bin/backup.sh`
    * Ejecuta para listar: `docker exec -it pg_clean ls -l /backups`
    * *Captura:* Demuestra archivos nombrados estilo `backup_20240410_123000.sql`.
4. **Limpieza Efectiva:**
    * Forza la limpieza si tienes más de 2 backups manuales:
    * `docker exec -it pg_clean /usr/local/bin/clean.sh`
    * *Captura:* El resultado del comando o los logs informando que "Se mantuvo únicamente el backup más reciente".
5. **Verificación de logs de los CRONs:**
    * Ejecuta `docker logs pg_backup`
    * Ejecuta `docker logs pg_clean`
    * *Captura:* Muestra la salida con fechas diciendo "[DATE] Iniciando backup...".

---

## 📤 Instrucciones para subir a Repositorios

**Para subir el código a GitHub:**

```bash
git init
git add .
git commit -m "feat(infra): Solución arquitectónica PostgreSQL + Cron Backups"
git branch -M main
git remote add origin https://github.com/TU_USUARIO/TU_REPOSITORIO.git
git push -u origin main
```

**Para subir las imágenes Docker creadas a DockerHub:**

1. Renombra las imágenes locales para que coincidan con tu ID de DockerHub:

   ```bash
   docker tag custom_postgres_16 tuusuario/custom_postgres_16:latest
   docker tag custom_pg_maintenance tuusuario/custom_pg_maintenance:latest
   ```

2. Inicia sesión desde tu terminal de VSCode/CMD si aún no lo estás:

   ```bash
   docker login
   ```

3. Envía (push) al registro de imágenes global:

   ```bash
   docker push tuusuario/custom_postgres_16:latest
   docker push tuusuario/custom_pg_maintenance:latest
   ```
