#!/bin/bash
# ============================================================
# build-docker.sh - Script para construir imágenes Docker
# ============================================================

set -e

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Variables
APP_NAME="servicio-inventario"
REGISTRY="${REGISTRY:-}"
VERSION="${VERSION:-0.0.1-SNAPSHOT}"
ENV="${ENV:-dev}"

# Funciones
print_header() {
    echo -e "${BLUE}========================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}========================================${NC}"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

show_usage() {
    cat << EOF
Uso: $0 [opciones]

Opciones:
    -e, --env ENV              Entorno (dev|prod) [default: dev]
    -v, --version VERSION      Versión de la imagen [default: 0.0.1-SNAPSHOT]
    -r, --registry REGISTRY    Registry de Docker [default: ninguno]
    -t, --tag-only             Solo crear tag sin construir
    -p, --push                 Construir y hacer push al registry
    -h, --help                 Mostrar esta ayuda

Ejemplos:
    $0                                    # Build dev local
    $0 -e prod                            # Build prod local
    $0 -e prod -r myregistry.io -p       # Build prod y push
EOF
}

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -e|--env)
            ENV="$2"
            shift 2
            ;;
        -v|--version)
            VERSION="$2"
            shift 2
            ;;
        -r|--registry)
            REGISTRY="$2"
            shift 2
            ;;
        -t|--tag-only)
            TAG_ONLY=true
            shift
            ;;
        -p|--push)
            PUSH=true
            shift
            ;;
        -h|--help)
            show_usage
            exit 0
            ;;
        *)
            print_error "Opción desconocida: $1"
            show_usage
            exit 1
            ;;
    esac
done

# Validar entorno
if [[ "$ENV" != "dev" && "$ENV" != "prod" ]]; then
    print_error "Entorno inválido: $ENV (debe ser dev o prod)"
    exit 1
fi

# Seleccionar Dockerfile
if [[ "$ENV" == "prod" ]]; then
    DOCKERFILE="Dockerfile.prod"
else
    DOCKERFILE="Dockerfile"
fi

# Construir nombre de imagen
if [[ -n "$REGISTRY" ]]; then
    IMAGE_NAME="${REGISTRY}/${APP_NAME}:${VERSION}-${ENV}"
else
    IMAGE_NAME="${APP_NAME}:${VERSION}-${ENV}"
fi

# Ejecutar
print_header "Construcción de Imagen Docker"
echo "Imagen: $IMAGE_NAME"
echo "Dockerfile: $DOCKERFILE"
echo "Entorno: $ENV"
echo ""

# Si solo crear tag
if [[ "$TAG_ONLY" == true ]]; then
    print_warning "Modo: Solo crear tag (sin construcción)"
    exit 0
fi

# Construir imagen
print_header "Iniciando construcción..."

if docker build -f "$DOCKERFILE" -t "$IMAGE_NAME" .; then
    print_success "Imagen construida exitosamente"

    # Información de tamaño
    IMAGE_SIZE=$(docker images "$IMAGE_NAME" --format "{{.Size}}")
    print_success "Tamaño de imagen: $IMAGE_SIZE"

    # Crear tag latest
    LATEST_IMAGE="${APP_NAME}:latest"
    docker tag "$IMAGE_NAME" "$LATEST_IMAGE"
    print_success "Tag 'latest' creado: $LATEST_IMAGE"

    # Push si se solicita
    if [[ "$PUSH" == true ]]; then
        if [[ -z "$REGISTRY" ]]; then
            print_error "Registry no especificado (usa -r)"
            exit 1
        fi

        print_header "Haciendo push a registry..."
        if docker push "$IMAGE_NAME"; then
            print_success "Imagen pusheada exitosamente: $IMAGE_NAME"
        else
            print_error "Error al hacer push"
            exit 1
        fi
    fi
else
    print_error "Error durante la construcción"
    exit 1
fi

print_header "Construcción completada"
echo ""
echo "Próximos pasos:"
echo "  1. Ejecutar imagen: docker run -p 8080:8080 $IMAGE_NAME"
echo "  2. Usar compose: docker-compose up"
echo ""
