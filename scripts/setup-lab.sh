#!/bin/bash

# ============================================
# JBoss EAP 8 Training Lab - Setup Script
# ============================================
# Este script configura automáticamente el laboratorio
# de JBoss con system properties, credential store y datasource
# ============================================

set -e  # Exit on error

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# ============================================
# FUNCIONES
# ============================================

print_header() {
    echo -e "\n${BLUE}============================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}============================================${NC}\n"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

# Verificar si JBoss está corriendo
check_jboss_running() {
    if ! docker ps | grep -q "jboss-lab"; then
        print_error "JBoss no está corriendo. Inicia el lab primero:"
        echo "docker-compose up -d"
        exit 1
    fi
    print_success "JBoss está corriendo"
}

# Esperar a que JBoss esté listo
wait_for_jboss() {
    print_info "Esperando a que JBoss esté completamente iniciado..."
    local max_attempts=30
    local attempt=0
    
    while [ $attempt -lt $max_attempts ]; do
        if docker exec jboss-lab /opt/jboss/wildfly/bin/jboss-cli.sh --connect --command=":read-attribute(name=server-state)" 2>/dev/null | grep -q "running"; then
            print_success "JBoss está listo"
            return 0
        fi
        attempt=$((attempt + 1))
        echo -n "."
        sleep 2
    done
    
    print_error "Timeout esperando a JBoss"
    exit 1
}

# Ejecutar comando CLI
run_cli_command() {
    local command="$1"
    docker exec jboss-lab /opt/jboss/wildfly/bin/jboss-cli.sh --connect --command="$command" 2>&1
}

# ============================================
# CONFIGURACIÓN
# ============================================

# Cargar variables de entorno
if [ -f .env ]; then
    print_info "Cargando variables desde .env"
    export $(grep -v '^#' .env | xargs)
else
    print_warning "No se encontró .env, usando valores por defecto"
fi

# Variables con valores por defecto
DOCSERVICE_URI=${DOCSERVICE_URI:-"http://document-service:9080/api/v1"}
DOCSERVICE_REPOSITORY=${DOCSERVICE_REPOSITORY:-"MAIN_REPO"}
DOCSERVICE_DOMAIN=${DOCSERVICE_DOMAIN:-"example.com"}
DOCSERVICE_USER=${DOCSERVICE_USER:-"docuser"}
DOCSERVICE_PASSWORD=${DOCSERVICE_PASSWORD:-"docpass123"}

DB_HOST=${DB_HOST:-"oracle-lab"}
DB_PORT=${DB_PORT:-"1521"}
DB_NAME=${DB_NAME:-"XE"}
DB_USER=${DB_USER:-"appuser"}
DB_PASSWORD=${DB_PASSWORD:-"AppPass123"}

CREDENTIAL_STORE_PASSWORD=${CREDENTIAL_STORE_PASSWORD:-"MasterStorePassword123!"}

# ============================================
# MAIN SCRIPT
# ============================================

print_header "🚀 JBoss EAP 8 Training Lab - Setup"

# Paso 1: Verificar JBoss
print_header "Paso 1: Verificando JBoss"
check_jboss_running
wait_for_jboss

# Paso 2: Crear System Properties
print_header "Paso 2: Configurando System Properties"

print_info "Creando system property: docservice.uri"
if run_cli_command "/system-property=docservice.uri:add(value=\"${DOCSERVICE_URI}\")" | grep -q "success"; then
    print_success "docservice.uri configurado"
elif run_cli_command "/system-property=docservice.uri:read-resource" | grep -q "outcome.*success"; then
    print_warning "docservice.uri ya existe, actualizando..."
    run_cli_command "/system-property=docservice.uri:write-attribute(name=value,value=\"${DOCSERVICE_URI}\")"
    print_success "docservice.uri actualizado"
fi

print_info "Creando system property: docservice.repository"
if run_cli_command "/system-property=docservice.repository:add(value=\"${DOCSERVICE_REPOSITORY}\")" | grep -q "success"; then
    print_success "docservice.repository configurado"
elif run_cli_command "/system-property=docservice.repository:read-resource" | grep -q "outcome.*success"; then
    print_warning "docservice.repository ya existe, actualizando..."
    run_cli_command "/system-property=docservice.repository:write-attribute(name=value,value=\"${DOCSERVICE_REPOSITORY}\")"
    print_success "docservice.repository actualizado"
fi

print_info "Creando system property: docservice.domain"
if run_cli_command "/system-property=docservice.domain:add(value=\"${DOCSERVICE_DOMAIN}\")" | grep -q "success"; then
    print_success "docservice.domain configurado"
elif run_cli_command "/system-property=docservice.domain:read-resource" | grep -q "outcome.*success"; then
    print_warning "docservice.domain ya existe, actualizando..."
    run_cli_command "/system-property=docservice.domain:write-attribute(name=value,value=\"${DOCSERVICE_DOMAIN}\")"
    print_success "docservice.domain actualizado"
fi

# Paso 3: Crear Credential Store
print_header "Paso 3: Configurando Credential Store"

print_info "Verificando si el credential store ya existe..."
if run_cli_command "/subsystem=elytron/credential-store=lab-store:read-resource" | grep -q "outcome.*success"; then
    print_warning "Credential store 'lab-store' ya existe"
else
    print_info "Creando credential store 'lab-store'..."
    if run_cli_command "/subsystem=elytron/credential-store=lab-store:add(location=lab-credentials.jceks, relative-to=jboss.server.data.dir, credential-reference={clear-text=\"${CREDENTIAL_STORE_PASSWORD}\"}, create=true)" | grep -q "success"; then
        print_success "Credential store creado"
    else
        print_error "Error creando credential store"
        exit 1
    fi
fi

# Agregar credenciales al store
print_info "Agregando credencial: docservice-user"
if run_cli_command "/subsystem=elytron/credential-store=lab-store:add-alias(alias=docservice-user, secret-value=\"${DOCSERVICE_USER}\")" | grep -q "success"; then
    print_success "Credencial docservice-user agregada"
else
    print_warning "Credencial docservice-user ya existe o error al agregar"
fi

print_info "Agregando credencial: docservice-password"
if run_cli_command "/subsystem=elytron/credential-store=lab-store:add-alias(alias=docservice-password, secret-value=\"${DOCSERVICE_PASSWORD}\")" | grep -q "success"; then
    print_success "Credencial docservice-password agregada"
else
    print_warning "Credencial docservice-password ya existe o error al agregar"
fi

print_info "Agregando credencial: db-user"
if run_cli_command "/subsystem=elytron/credential-store=lab-store:add-alias(alias=db-user, secret-value=\"${DB_USER}\")" | grep -q "success"; then
    print_success "Credencial db-user agregada"
else
    print_warning "Credencial db-user ya existe o error al agregar"
fi

print_info "Agregando credencial: db-password"
if run_cli_command "/subsystem=elytron/credential-store=lab-store:add-alias(alias=db-password, secret-value=\"${DB_PASSWORD}\")" | grep -q "success"; then
    print_success "Credencial db-password agregada"
else
    print_warning "Credencial db-password ya existe o error al agregar"
fi

# Paso 4: Configurar System Properties con Credential Store
print_header "Paso 4: Configurando System Properties con Credential Store"

print_info "Creando system property: docservice.user"
if run_cli_command "/system-property=docservice.user:add(value=\"\${CREDENTIAL_STORE:lab-store:docservice-user}\")" | grep -q "success"; then
    print_success "docservice.user configurado con credential store"
elif run_cli_command "/system-property=docservice.user:read-resource" | grep -q "outcome.*success"; then
    print_warning "docservice.user ya existe"
fi

print_info "Creando system property: docservice.password"
if run_cli_command "/system-property=docservice.password:add(value=\"\${CREDENTIAL_STORE:lab-store:docservice-password}\")" | grep -q "success"; then
    print_success "docservice.password configurado con credential store"
elif run_cli_command "/system-property=docservice.password:read-resource" | grep -q "outcome.*success"; then
    print_warning "docservice.password ya existe"
fi

# Paso 5: Verificar Oracle y configurar DataSource
print_header "Paso 5: Configurando DataSource Oracle"

print_info "Verificando conexión a Oracle..."
if docker exec oracle-lab healthcheck.sh >/dev/null 2>&1; then
    print_success "Oracle está disponible"
    
    print_info "Configurando driver Oracle..."
    # Nota: El driver debe estar instalado como módulo previamente
    if run_cli_command "/subsystem=datasources/jdbc-driver=oracle:read-resource" | grep -q "outcome.*success"; then
        print_success "Driver Oracle ya está configurado"
    else
        print_warning "Driver Oracle no encontrado. Por favor, instálalo manualmente."
        print_info "Ver: docs/datasource-setup.md"
    fi
    
    print_info "Creando DataSource 'labDS'..."
    if run_cli_command "/subsystem=datasources/data-source=labDS:read-resource" | grep -q "outcome.*success"; then
        print_warning "DataSource 'labDS' ya existe"
    else
        JDBC_URL="jdbc:oracle:thin:@${DB_HOST}:${DB_PORT}:${DB_NAME}"
        if run_cli_command "/subsystem=datasources/data-source=labDS:add(jndi-name=java:jboss/datasources/AppDS, driver-name=oracle, connection-url=\"${JDBC_URL}\", user-name=\"\${CREDENTIAL_STORE:lab-store:db-user}\", password=\"\${CREDENTIAL_STORE:lab-store:db-password}\", enabled=true, min-pool-size=3, max-pool-size=10)" | grep -q "success"; then
            print_success "DataSource creado"
            
            print_info "Probando conexión del DataSource..."
            if run_cli_command "/subsystem=datasources/data-source=labDS:test-connection-in-pool" | grep -q "success"; then
                print_success "Conexión al DataSource exitosa"
            else
                print_warning "No se pudo probar la conexión (puede ser normal en primera ejecución)"
            fi
        else
            print_error "Error creando DataSource"
        fi
    fi
else
    print_warning "Oracle no está disponible, saltando configuración de DataSource"
fi

# Paso 6: Resumen final
print_header "📋 Resumen de Configuración"

echo -e "${GREEN}System Properties configuradas:${NC}"
run_cli_command ":read-children-names(child-type=system-property)" | grep -A 100 "result" || true

echo -e "\n${GREEN}Credential Store aliases:${NC}"
run_cli_command "/subsystem=elytron/credential-store=lab-store:read-aliases" | grep -A 100 "result" || true

echo -e "\n${GREEN}DataSources configurados:${NC}"
run_cli_command "/subsystem=datasources:read-children-names(child-type=data-source)" | grep -A 100 "result" || true

# Paso 7: Finalización
print_header "✅ Setup Completado"

print_success "Laboratorio configurado exitosamente"
echo ""
print_info "Accede al Admin Console: http://localhost:9990"
print_info "Usuario: admin"
print_info "Password: Admin123!"
echo ""
print_info "Para ver los logs:"
echo "  docker logs jboss-lab -f"
echo ""
print_info "Para conectar por CLI:"
echo "  docker exec -it jboss-lab /opt/jboss/wildfly/bin/jboss-cli.sh --connect"
echo ""
print_info "Para comenzar los ejercicios:"
echo "  cd exercises/01-basic-cli"
echo ""

print_success "🎓 ¡Feliz aprendizaje!"