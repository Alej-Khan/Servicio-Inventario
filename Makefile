.PHONY: help build build-prod run stop logs shell clean

# Variables
APP_NAME := servicio-inventario
DOCKER_IMAGE := $(APP_NAME):latest
DOCKER_IMAGE_PROD := $(APP_NAME):prod
COMPOSE_FILE := docker-compose.yml
COMPOSE_OVERRIDE := docker-compose.override.yml

# Colores
BLUE := \033[0;34m
GREEN := \033[0;32m
RED := \033[0;31m
NC := \033[0m # No Color

.DEFAULT_GOAL := help

help: ## Mostrar esta ayuda
	@echo "$(BLUE)╔════════════════════════════════════════╗$(NC)"
	@echo "$(BLUE)║  $(APP_NAME) - Makefile Reference   ║$(NC)"
	@echo "$(BLUE)╚════════════════════════════════════════╝$(NC)"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "$(GREEN)%-20s$(NC) %s\n", $$1, $$2}'
	@echo ""
	@echo "$(BLUE)Ejemplos de uso:$(NC)"
	@echo "  make build           # Construir imagen de desarrollo"
	@echo "  make build-prod      # Construir imagen de producción"
	@echo "  make run             # Ejecutar con docker-compose"
	@echo "  make stop            # Detener contenedores"
	@echo "  make logs            # Ver logs en tiempo real"
	@echo "  make clean           # Limpiar recursos de Docker"

build: ## Construir imagen de desarrollo
	@echo "$(BLUE)Construyendo imagen de desarrollo...$(NC)"
	docker build -t $(DOCKER_IMAGE) .
	@echo "$(GREEN)✓ Imagen construida: $(DOCKER_IMAGE)$(NC)"

build-prod: ## Construir imagen de producción
	@echo "$(BLUE)Construyendo imagen de producción...$(NC)"
	docker build -f Dockerfile.prod -t $(DOCKER_IMAGE_PROD) .
	@echo "$(GREEN)✓ Imagen construida: $(DOCKER_IMAGE_PROD)$(NC)"

run: ## Ejecutar con docker-compose
	@echo "$(BLUE)Iniciando contenedores...$(NC)"
	docker-compose up --build

run-d: ## Ejecutar en segundo plano con docker-compose
	@echo "$(BLUE)Iniciando contenedores en background...$(NC)"
	docker-compose up -d --build
	@echo "$(GREEN)✓ Contenedores iniciados$(NC)"
	@echo "  Ver logs: make logs"

stop: ## Detener contenedores
	@echo "$(BLUE)Deteniendo contenedores...$(NC)"
	docker-compose down
	@echo "$(GREEN)✓ Contenedores detenidos$(NC)"

stop-all: ## Detener y eliminar volúmenes
	@echo "$(BLUE)Deteniendo contenedores y eliminando volúmenes...$(NC)"
	docker-compose down -v
	@echo "$(GREEN)✓ Recursos eliminados$(NC)"

logs: ## Ver logs en tiempo real
	docker-compose logs -f

logs-app: ## Ver logs solo de la aplicación
	docker-compose logs -f servicio-inventario

shell: ## Conectarse al contenedor
	docker-compose exec servicio-inventario /bin/bash

health: ## Verificar salud de la aplicación
	@echo "$(BLUE)Verificando salud de la aplicación...$(NC)"
	@curl -s http://localhost:8080/actuator/health | jq '.' || \
	@echo "$(RED)✗ Servicio no disponible$(NC)"

ps: ## Ver contenedores activos
	docker-compose ps

rm-image: ## Eliminar imagen de desarrollo
	@echo "$(BLUE)Eliminando imagen de desarrollo...$(NC)"
	docker rmi $(DOCKER_IMAGE)
	@echo "$(GREEN)✓ Imagen eliminada$(NC)"

rm-image-prod: ## Eliminar imagen de producción
	@echo "$(BLUE)Eliminando imagen de producción...$(NC)"
	docker rmi $(DOCKER_IMAGE_PROD)
	@echo "$(GREEN)✓ Imagen eliminada$(NC)"

clean: ## Limpiar recursos de Docker
	@echo "$(BLUE)Limpiando recursos de Docker...$(NC)"
	docker system prune -f
	@echo "$(GREEN)✓ Limpieza completada$(NC)"

clean-all: ## Limpiar todos los recursos de Docker (Cuidado!)
	@echo "$(RED)Limpiando TODOS los recursos de Docker...$(NC)"
	docker system prune -af --volumes
	@echo "$(GREEN)✓ Limpieza completada$(NC)"

size: ## Ver tamaño de imágenes
	@echo "$(BLUE)Tamaños de imágenes:$(NC)"
	@docker images --format "table {{.Repository}}\t{{.Tag}}\t{{.Size}}" | grep $(APP_NAME)

inspect: ## Inspeccionar imagen de desarrollo
	docker inspect $(DOCKER_IMAGE) | jq '.'

inspect-prod: ## Inspeccionar imagen de producción
	docker inspect $(DOCKER_IMAGE_PROD) | jq '.'

history: ## Ver historial de capas
	@echo "$(BLUE)Historial de capas:$(NC)"
	docker history $(DOCKER_IMAGE)

history-prod: ## Ver historial de capas (prod)
	@echo "$(BLUE)Historial de capas (prod):$(NC)"
	docker history $(DOCKER_IMAGE_PROD)

stats: ## Ver estadísticas de recursos
	docker stats

mvn-clean: ## Limpiar build de Maven
	mvn clean

mvn-build: ## Compilar con Maven
	mvn clean package

mvn-test: ## Ejecutar tests con Maven
	mvn test

scan: ## Escanear vulnerabilidades
	@echo "$(BLUE)Escaneando vulnerabilidades...$(NC)"
	docker scan $(DOCKER_IMAGE)

scan-prod: ## Escanear vulnerabilidades (prod)
	@echo "$(BLUE)Escaneando vulnerabilidades (prod)...$(NC)"
	docker scan $(DOCKER_IMAGE_PROD)

push: ## Push a registry (requiere REGISTRY env var)
	@if [ -z "$$REGISTRY" ]; then \
		echo "$(RED)✗ Error: Define REGISTRY=myregistry.io$(NC)"; \
		exit 1; \
	fi
	@echo "$(BLUE)Pusheando a registry...$(NC)"
	docker tag $(DOCKER_IMAGE) $$REGISTRY/$(APP_NAME):latest
	docker push $$REGISTRY/$(APP_NAME):latest
	@echo "$(GREEN)✓ Imagen pusheada$(NC)"

info: ## Mostrar información del proyecto
	@echo "$(BLUE)════════════════════════════════════════$(NC)"
	@echo "$(BLUE)Información del Proyecto$(NC)"
	@echo "$(BLUE)════════════════════════════════════════$(NC)"
	@echo "Nombre: $(APP_NAME)"
	@echo "Versión: 0.0.1-SNAPSHOT"
	@echo "Framework: Spring Boot 3.1.6"
	@echo "Java: 17"
	@echo "Build Tool: Maven 3.8+"
	@echo ""
	@echo "$(BLUE)Imágenes disponibles:$(NC)"
	@docker images --format "table {{.Repository}}\t{{.Tag}}\t{{.Size}}" | grep $(APP_NAME) || echo "No images found"
	@echo ""
	@echo "$(BLUE)Contenedores activos:$(NC)"
	@docker-compose ps || echo "docker-compose not running"

.PHONY: all
all: mvn-build build ## Compilar y construir imagen
