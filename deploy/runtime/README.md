# Despliegue con artefactos compilados

Esta variante evita compilar Java y Node dentro de una instancia t3.micro con 1 GiB de RAM y disco de 8 GiB. Ejecuta el mismo backend y frontend mediante imágenes oficiales de Java 21, Nginx y MySQL 8.4.

Prepara esta carpeta de despliegue en el equipo de desarrollo:

```text
docker-compose.yml
install-runtime.sh
nginx.conf
artifacts/
  veterinaria.jar
  frontend/
    index.html
    assets/
    img/
```

1. Compila el backend con `mvnw.cmd package` desde `backend/` y copia `target/veterinaria.jar` a `artifacts/`.
2. Compila el repositorio actual `Roselin2831/VETERINARIA_SAN_MARCOS` con `VITE_API_URL=/api` y `npm run build`. Copia todo el contenido de `dist/` a `artifacts/frontend/`, y su `nginx.conf` a la raíz del despliegue.
3. Transfiere la carpeta a `/opt/vetsm-entrega` en Amazon Linux 2023 y ejecuta `bash install-runtime.sh` como `ec2-user`.

El instalador conserva `.env` y el volumen `sanmarcos_mysql_data` en ejecuciones posteriores. Genera las credenciales únicamente la primera vez, sin imprimirlas. No incluyas `.env` ni claves SSH dentro de Git o del paquete académico.

El acceso público entra por HTTP 80. La API escucha también en `127.0.0.1:8080` para diagnóstico; MySQL permanece en la red de Docker. Las cuentas de cliente se crean mediante registro. La contraseña del administrador está en `.env` en el servidor.

Verificación en el servidor:

```bash
cd /opt/vetsm-entrega
sudo docker compose -p sanmarcos ps
curl -fsS http://127.0.0.1/api/health
```

El script `../ec2-amazon-linux.sh` ofrece la variante que clona y compila los repositorios directamente en el servidor. Para la instancia pequeña se usó esta variante con artefactos compilados previamente.
