# ============================================================
# ETAPA 1: BUILD - Compilar y empaquetar la aplicación
# ============================================================
FROM maven:3.9.6-eclipse-temurin-17 AS builder

# Metadatos
LABEL stage=builder

# Establecer directorio de trabajo
WORKDIR /build

# Copiar archivos de configuración de Maven
COPY pom.xml .

# Descargar dependencias (cachear)
RUN mvn dependency:resolve

# Copiar código fuente
COPY src ./src

# Compilar y empaquetar la aplicación
RUN mvn clean package -DskipTests

# ============================================================
# ETAPA 2: RUNTIME - Imagen final ligera
# ============================================================
FROM eclipse-temurin:17-jre-jammy

# Metadatos
LABEL maintainer="Servicio de Inventario"
LABEL description="Servicio de Inventario - Spring Boot 3 con Java 17"
LABEL version="0.0.1-SNAPSHOT"

# Variables de entorno
ENV JAVA_OPTS="-XX:+UseG1GC -XX:MaxRAMPercentage=75.0 -XX:InitialRAMPercentage=35.0"
ENV APP_PORT=8080

# Usuario no-root para seguridad
RUN useradd -m -u 1000 appuser

# Directorio de trabajo
WORKDIR /app

# Copiar JAR desde etapa de construcción
COPY --from=builder --chown=appuser:appuser /build/target/servicio-inventario-*.jar app.jar

# Cambiar a usuario no-root
USER appuser

# Exponer puerto
EXPOSE ${APP_PORT}

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:${APP_PORT}/actuator/health || exit 1

# Comando de inicio
ENTRYPOINT ["sh", "-c", "java ${JAVA_OPTS} -jar app.jar"]
