# Entrega final de Veterinaria San Marcos

Integrantes: Angel Gonzalez y Roselin Verdu. Curso DSY1104.

El proyecto Java de este repositorio está en `backend/`. El frontend actualizado
se encuentra en `Roselin2831/VETERINARIA_SAN_MARCOS` y tiene su propia entrega.

```powershell
Set-Location backend
.\mvnw.cmd package
java -jar target/veterinaria.jar
```

API local: http://localhost:8080/api/health.
Swagger: http://localhost:8080/swagger-ui.html.
OpenAPI: http://localhost:8080/v3/api-docs.

## Correcciones

- `ProductRequest`, `ProductDto`, entidad y servicio conservan `imageUrl`.
- Flyway V3 agrega `products.image_url` y V4 asigna las fotos del catálogo inicial.
  No se modifican las migraciones V1/V2 ya existentes.
- Las fotos admiten HTTP/HTTPS o archivos de la galería local del frontend.
- El registro rechaza contraseñas que superan 72 bytes UTF-8 antes de BCrypt.
- Pruebas HTTP adicionales verifican fotos, validación, contraseña UTF-8 y Swagger.

La validación local usa H2 en memoria: sus datos se pierden al reiniciar Java.
El perfil `prod` usa MySQL mediante variables de entorno. Docker/MySQL/AWS deben
comprobarse en el entorno de despliegue; no se afirma un despliegue verificado.

Para empaquetar `proyecto/backend` y `proyecto/frontend` como carpetas hermanas,
usa este subdirectorio `backend/` para Java y el repositorio React actualizado para
`frontend/`. Así Docker Compose usa el frontend correcto mediante `../frontend`.
La copia `frontend/` incluida en este repositorio no es la fuente de la entrega
React actual. Los comandos del README principal pueden usar esa copia.
