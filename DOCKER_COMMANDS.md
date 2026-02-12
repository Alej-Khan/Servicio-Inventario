# Comandos Docker - Servicio de Inventario

## Construcción de Imágenes

### Construcción de Desarrollo (Estándar)
```bash
docker build -t servicio-inventario:dev .
```

### Construcción de Producción (Optimizada)
```bash
docker build -f Dockerfile.prod -t servicio-inventario:prod .
```

### Construcción con Script (Recomendado)
```bash
# Desarrollo
./build-docker.sh -e dev

# Producción
./build-docker.sh -e prod

# Producción con registry
./build-docker.sh -e prod -r myregistry.azurecr.io -p
```

---

## Ejecución de Contenedores

### Ejecución Básica
```bash
docker run -p 8080:8080 servicio-inventario:dev
```

### Con Variables de Entorno Personalizadas
```bash
docker run \
  -p 8080:8080 \
  -e JAVA_OPTS="-Xmx1024m -Xms512m" \
  -e SPRING_PROFILES_ACTIVE=prod \
  servicio-inventario:prod
```

### Con Límites de Recursos
```bash
docker run \
  -p 8080:8080 \
  --memory=1024m \
  --memory-swap=1024m \
  --cpus=2 \
  servicio-inventario:prod
```

### Con Volúmenes para Logs
```bash
docker run \
  -p 8080:8080 \
  -v $(pwd)/logs:/app/logs \
  servicio-inventario:prod
```

### Con Nombre Personalizado
```bash
docker run \
  --name mi-inventario \
  -p 8080:8080 \
  servicio-inventario:prod
```

---

## Docker Compose

### Inicio (Con Construcción)
```bash
docker-compose up --build
```

### Inicio (Sin Construcción)
```bash
docker-compose up
```

### Inicio en Segundo Plano
```bash
docker-compose up -d
```

### Detener Servicios
```bash
docker-compose down
```

### Detener y Eliminar Volúmenes
```bash
docker-compose down -v
```

### Ver Logs
```bash
# Todos los servicios
docker-compose logs -f

# Solo servicio específico
docker-compose logs -f servicio-inventario

# Últimas N líneas
docker-compose logs --tail=50 -f
```

### Ejecutar Comando en Contenedor Activo
```bash
docker-compose exec servicio-inventario sh
```

---

## Inspección de Imágenes y Contenedores

### Listar Imágenes
```bash
docker images

# Filtrar por nombre
docker images servicio-inventario
```

### Ver Tamaño de Imagen
```bash
docker images --format "table {{.Repository}}\t{{.Tag}}\t{{.Size}}" | grep servicio
```

### Inspeccionar Imagen
```bash
docker inspect servicio-inventario:prod
```

### Ver Historial de Capas
```bash
docker history servicio-inventario:prod
```

### Listar Contenedores
```bash
# Activos
docker ps

# Todos (incluyendo detenidos)
docker ps -a
```

### Ver Logs de Contenedor
```bash
# Logs en tiempo real
docker logs -f servicio-inventario

# Últimas 100 líneas
docker logs --tail=100 servicio-inventario

# Con timestamps
docker logs -f --timestamps servicio-inventario
```

### Inspeccionar Contenedor
```bash
docker inspect servicio-inventario
```

### Ver Estadísticas de Recursos
```bash
docker stats servicio-inventario
```

---

## Gestión de Contenedores

### Parar Contenedor
```bash
docker stop servicio-inventario
```

### Iniciar Contenedor Detenido
```bash
docker start servicio-inventario
```

### Reiniciar Contenedor
```bash
docker restart servicio-inventario
```

### Eliminar Contenedor
```bash
docker rm servicio-inventario
```

### Eliminar Imagen
```bash
docker rmi servicio-inventario:prod
```

### Limpiar Recursos No Utilizados
```bash
# Contenedores detenidos
docker container prune

# Imágenes no etiquetadas
docker image prune

# Volúmenes no utilizados
docker volume prune

# Todo a la vez
docker system prune -a
```

---

## Acceso a la Aplicación

### Verificar Salud
```bash
curl http://localhost:8080/actuator/health
```

### Listar Endpoints Disponibles
```bash
curl http://localhost:8080/actuator
```

### Acceder a Consola H2
```
URL: http://localhost:8080/h2-console
JDBC URL: jdbc:h2:mem:testdb
Usuario: sa
Contraseña: (vacío)
```

---

## Debug y Troubleshooting

### Ejecutar Contenedor con Shell Interactivo
```bash
docker run -it --rm servicio-inventario:dev /bin/bash
```

### Conectarse a Contenedor Activo
```bash
docker exec -it servicio-inventario /bin/bash
```

### Ver Procesos en Contenedor
```bash
docker exec servicio-inventario ps aux
```

### Verificar Conectividad
```bash
docker exec servicio-inventario curl -v http://localhost:8080/actuator/health
```

### Verificar Variables de Entorno
```bash
docker exec servicio-inventario env
```

### Ver Información de Red
```bash
docker network inspect inventario-network
```

---

## Optimización y Performance

### Análisis de Capas (usando dive)
```bash
# Instalar dive
brew install dive  # macOS
# o
sudo apt-get install dive  # Linux

# Analizar imagen
dive servicio-inventario:prod
```

### Build Multi-stage sin Cache
```bash
docker build --no-cache -f Dockerfile.prod -t servicio-inventario:prod .
```

### Build con BuildKit (más rápido)
```bash
DOCKER_BUILDKIT=1 docker build -f Dockerfile.prod -t servicio-inventario:prod .
```

---

## Registry (Docker Hub, Azure, etc.)

### Login
```bash
docker login myregistry.azurecr.io
```

### Tag de Imagen
```bash
docker tag servicio-inventario:prod myregistry.azurecr.io/servicio-inventario:1.0.0
```

### Push a Registry
```bash
docker push myregistry.azurecr.io/servicio-inventario:1.0.0
```

### Pull desde Registry
```bash
docker pull myregistry.azurecr.io/servicio-inventario:1.0.0
```

### Logout
```bash
docker logout myregistry.azurecr.io
```

---

## Kubernetes (Si aplica)

### Crear ConfigMap
```bash
kubectl create configmap app-config --from-file=application.properties
```

### Crear Secret
```bash
kubectl create secret docker-registry registry-creds \
  --docker-server=myregistry.azurecr.io \
  --docker-username=myuser \
  --docker-password=mypass
```

### Desplegar Imagen
```bash
kubectl run servicio-inventario \
  --image=myregistry.azurecr.io/servicio-inventario:1.0.0 \
  --port=8080
```

---

## Tips y Mejores Prácticas

1. **Usar `.dockerignore`**: Reduce tamaño de build context
2. **Multi-stage builds**: Crea imágenes más ligeras
3. **JRE vs JDK**: Usa JRE en runtime (es más pequeño)
4. **Usuario no-root**: Ejecuta con usuario limitado
5. **Health checks**: Configura chequeos de salud
6. **Limitaciones de recursos**: Define límites de CPU/memoria
7. **Logging**: Configura salida a stdout/stderr para Docker
8. **Versionamiento**: Usa tags semánticos (1.0.0, 1.1.0, etc.)
9. **BuildKit**: Usa DOCKER_BUILDKIT=1 para builds más rápidas
10. **Escaneo de seguridad**: `docker scan servicio-inventario:prod`

---

## Documentación Oficial

- [Docker CLI Reference](https://docs.docker.com/engine/reference/commandline/cli/)
- [Docker Compose Reference](https://docs.docker.com/compose/compose-file/)
- [Best practices for writing Dockerfiles](https://docs.docker.com/develop/dev-best-practices/dockerfile_best-practices/)
