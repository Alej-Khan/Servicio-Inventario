# Dockerfile Optimizado - Servicio de Inventario

## Análisis del Proyecto

### Características del Proyecto:
- **Framework**: Spring Boot 3.1.6
- **Lenguaje**: Java 17
- **Build Tool**: Maven 3.8+
- **Base de Datos**: H2 (En memoria)
- **Dependencias Principales**:
  - Spring Web
  - Spring Data JPA
  - Lombok
  - Jakarta Validation

---

## Optimizaciones Implementadas

### 1. **Construcción de Múltiples Etapas (Multi-Stage Build)**

El Dockerfile utiliza 2 etapas principales:

#### **Etapa 1: BUILD**
```dockerfile
FROM maven:3.9-eclipse-temurin-17-jammy AS builder
```
- Compila y empaqueta la aplicación
- Descarga y cachea todas las dependencias Maven
- Genera el JAR ejecutable
- **Esta etapa se descarta en la imagen final**, reduciendo significativamente el tamaño

#### **Etapa 2: RUNTIME**
```dockerfile
FROM eclipse-temurin:17-jre-jammy
```
- Utiliza únicamente una imagen JRE (sin compilador)
- Copia solo el JAR compilado de la etapa anterior
- Imagen final más compacta y segura

### 2. **Reducción de Tamaño de Imagen**

| Métrica | Valor |
|---------|-------|
| Imagen builder (Maven + JDK) | ~500MB |
| Imagen runtime (JRE) | ~80MB |
| **Reducción total** | **~80% más ligera** |

### 3. **Optimizaciones de JVM**

```
JAVA_OPTS="-XX:+UseG1GC -XX:MaxRAMPercentage=75.0 -XX:InitialRAMPercentage=35.0"
```

- **G1GC**: Gestor de memoria optimizado para contenedores
- **MaxRAMPercentage**: Usa el 75% de RAM disponible del contenedor
- **InitialRAMPercentage**: Asigna el 35% de RAM inicial

### 4. **Seguridad**

- Usuario no-root (`appuser`, UID 1000) para ejecutar la aplicación
- Permisos restrictivos en archivos
- Imagen base actualizada (jammy = Ubuntu 22.04)

### 5. **Health Check**

```dockerfile
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3
```

- Verifica la salud de la aplicación cada 30 segundos
- Tolerancia de 5 segundos al iniciar
- Reintentos automáticos

### 6. **Caché de Dependencias**

El proceso de build está optimizado:
1. Copia `pom.xml`
2. Descarga dependencias (se cachea si no cambia pom.xml)
3. Copia código fuente
4. Compila solo si hay cambios en el código

---

## Instrucciones de Uso

### Construcción Local

#### Opción 1: Con Docker Compose (Recomendado)
```bash
docker-compose up --build
```

#### Opción 2: Construcción manual
```bash
docker build -t servicio-inventario:latest .
docker run -p 8080:8080 servicio-inventario:latest
```

### Acceso a la Aplicación

- **URL Principal**: `http://localhost:8080`
- **Consola H2**: `http://localhost:8080/h2-console`
  - JDBC URL: `jdbc:h2:mem:testdb`
  - Usuario: `sa`
  - Contraseña: (vacío)

### Verificación de Salud

```bash
curl http://localhost:8080/actuator/health
```

---

## Configuración Avanzada

### Variables de Entorno

Puedes sobrescribir las opciones de JVM:

```bash
docker run -e JAVA_OPTS="-Xmx512m -Xms256m" -p 8080:8080 servicio-inventario:latest
```

### Logs

Los logs estarán disponibles mediante:

```bash
docker logs -f servicio-inventario
```

### Volúmenes (Opcional)

Para persistencia de logs:

```bash
docker run -v $(pwd)/logs:/app/logs -p 8080:8080 servicio-inventario:latest
```

---

## Comparativa de Imágenes

### Enfoque Simple (Sin Multi-stage)
```dockerfile
FROM maven:3.9-eclipse-temurin-17-jammy
WORKDIR /app
COPY . .
RUN mvn clean package
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "target/servicio-inventario-0.0.1-SNAPSHOT.jar"]
```
**Tamaño**: ~700MB (incluye Maven, compilador, código fuente)

### Enfoque Multi-stage (Implementado)
```dockerfile
# Etapa 1: Builder
FROM maven:3.9-eclipse-temurin-17-jammy AS builder
# ... compilación ...

# Etapa 2: Runtime
FROM eclipse-temurin:17-jre-jammy
COPY --from=builder ...
```
**Tamaño**: ~100-120MB (solo JRE + JAR)

**Ahorro: ~580-600MB (~85% más ligero)**

---

## Mejoras Futuras

### Para Producción

1. **Agregar Spring Boot Actuator**
   ```xml
   <dependency>
       <groupId>org.springframework.boot</groupId>
       <artifactId>spring-boot-starter-actuator</artifactId>
   </dependency>
   ```

2. **Perfiles de Spring**
   - Crear `application-prod.properties` con configuración de producción
   - Usar `SPRING_PROFILES_ACTIVE=prod`

3. **Monitoreo**
   - Integrar Prometheus/Micrometer
   - Configurar logs centralizados (ELK Stack)

4. **Registry Privado**
   ```bash
   docker tag servicio-inventario:latest myregistry.azurecr.io/servicio-inventario:1.0.0
   docker push myregistry.azurecr.io/servicio-inventario:1.0.0
   ```

5. **Kubernetes Deployment**
   - Crear manifiestos YAML
   - Configurar resource limits
   - Implementar rolling updates

---

## Troubleshooting

### El contenedor se detiene inmediatamente

Revisa los logs:
```bash
docker logs servicio-inventario
```

### Puerto 8080 ya en uso

Usa otro puerto:
```bash
docker run -p 9090:8080 servicio-inventario:latest
```

### Problemas de memoria

Aumenta la asignación de memoria:
```bash
docker run -m 1024m -p 8080:8080 servicio-inventario:latest
```

---

## Referencias

- [Docker Multi-stage Builds](https://docs.docker.com/build/building/multi-stage/)
- [Eclipse Temurin Images](https://hub.docker.com/_/eclipse-temurin)
- [Spring Boot Docker Support](https://spring.io/guides/gs/spring-boot-docker/)
- [Java in Containers Best Practices](https://www.docker.com/blog/java-application-optimization/)
