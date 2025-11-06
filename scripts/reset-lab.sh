#!/bin/bash

# ============================================
# JBoss EAP 8 Training Lab - Reset Script
# ============================================
# Este script elimina toda la configuración del lab
# y lo devuelve al estado inicial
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

# Confirmación del usuario
confirm_reset() {
    echo -e "${RED}⚠️  ADVERTENCIA: Esta acción eliminará TODA la configuración del lab${NC}"
    echo -e "${YELLOW}Esto incluye:${NC}"
    echo "  - System Properties"
    echo "  - Credential Store"
    echo "  - DataSources"
    echo "  - Deployments"
    echo ""
    read -p "¿Estás seguro de que quieres continuar? (escribe 'yes' para confirmar): " confirm
    
    if [ "$confirm" != "yes" ]; then
        print_info "Reset cancelado"
        exit 0
    fi
}

# Verificar si JBoss está corriendo
check_jboss_running() {
    if ! docker ps | grep -q "jboss-lab"; then
        print_error "JBoss no está corriendo"
        exit 1
    fi
    print_success "JBoss está corriendo"
}

# Ejecutar comando CLI
run_cli_command() {
    local command="$1"
    docker exec jboss-lab /opt/jboss/wildfly/bin/jboss-cli.sh --connect --command="$command" 2>&1
}

# Eliminar system property si existe
remove_system_property() {
    local prop_name="$1"
    if run_cli_command "/system-property=${prop_name}:read-resource" | grep -q "outcome.*success"; then
        print_info "Eliminando system property: ${prop_name}"
        if run_cli_command "/system-property=${prop_name}:remove" | grep -q "success"; then
            print_success "${prop_name} eliminado"
        else
            print_error "Error eliminando ${prop_name}"
        fi
    else
        print_info "${prop_name} no existe, saltando..."
    fi
}

# Eliminar datasource si existe
remove_datasource() {
    local ds_name="$1"
    if run_cli_command "/subsystem=datasources/data-source=${ds_name}:read-resource" | grep -q "outcome.*success"; then
        print_info "Eliminando datasource: ${ds_name}"
        # Primero disable
        run_cli_command "/subsystem=datasources/data-source=${ds_name}:disable" >/dev/null 2>&1 || true
        # Luego remove
        if run_cli_command "/subsystem=datasources/data-source=${ds_name}:remove" | grep -q "success"; then
            print_success "${ds_name} eliminado"
        else
            print_error "Error eliminando ${ds_name}"
        fi
    else
        print_info "${ds_name} no existe, saltando..."
    fi
}

# Eliminar credential store si existe
remove_credential_store() {
    local store_name="$1"
    if run_cli_command "/subsystem=elytron/credential-store=${store_name}:read-resource" | grep -q "outcome.*success"; then
        print_info "Eliminando credential store: ${store_name}"
        if run_cli_command "/subsystem=elytron/credential-store=${store_name}:remove" | grep -q "success"; then
            print_success "${store_name} eliminado"
        else
            print_error "Error eliminando ${store_name}"
        fi
    else
        print_info "${store_name} no existe, saltando..."
    fi
}

# Eliminar deployments
remove_deployments() {
    print_info "Eliminando deployments..."
    local deployments=$(run_cli_command "deployment-info" | grep "NAME" -A 100 | grep -v "NAME" | awk '{print $1}' || true)
    
    if [ -z "$deployments" ]; then
        print_info "No hay deployments para eliminar"
    else
        while IFS= read -r deployment; do
            if [ ! -z "$deployment" ]; then
                print_info "Eliminando: ${deployment}"
                run_cli_command "undeploy ${deployment}" || true
                print_success "${deployment} eliminado"
            fi
        done <<< "$deployments"
    fi
}

# Limpiar archivos físicos
clean_files() {
    print_info "Limpiando archivos físicos..."
    
    # Eliminar credential store files
    docker exec jboss-lab bash -c "rm -f /opt/jboss/wildfly/standalone/data/lab-credentials.jceks" 2>/dev/null || true
    docker exec jboss-lab bash -c "rm -f /opt/jboss/wildfly/standalone/data/*.jceks" 2>/dev/null || true
    
    # Limpiar deployments markers
    docker exec jboss-lab bash -c "rm -f /opt/jboss/wildfly/standalone/deployments/*.deployed" 2>/dev/null || true
    docker exec jboss-lab bash -c "rm -f /opt/jboss/wildfly/standalone/deployments/*.failed" 2>/dev/null || true
    docker exec jboss-lab bash -c "rm -f /opt/jboss/wildfly/standalone/deployments/*.pending" 2>/dev/null || true
    
    print_success "Archivos físicos limpiados"
}

# ============================================
# MAIN SCRIPT
# ============================================

print_header "🔄 JBoss EAP 8 Training Lab - Reset"

# Paso 1: Confirmación
confirm_reset

# Paso 2: Verificar JBoss
print_header "Paso 1: Verificando JBoss"
check_jboss_running

# Paso 3: Eliminar Deployments
print_header "Paso 2: Eliminando Deployments"
remove_deployments

# Paso 4: Eliminar DataSources
print_header "Paso 3: Eliminando DataSources"
remove_datasource "labDS"
# Agregar más datasources aquí si existen

# Paso 5: Eliminar System Properties
print_header "Paso 4: Eliminando System Properties"
remove_system_property "docservice.uri"
remove_system_property "docservice.repository"
remove_system_property "docservice.domain"
remove_system_property "docservice.user"
remove_system_property "docservice.password"
# Agregar más properties aquí si existen

# Paso 6: Eliminar Credential Store
print_header "Paso 5: Eliminando Credential Store"
remove_credential_store "lab-store"

# Paso 7: Limpiar archivos físicos
print_header "Paso 6: Limpiando Archivos Físicos"
clean_files

# Paso 8: Reload del servidor
print_header "Paso 7: Recargando JBoss"
print_info "Ejecutando reload..."
if run_cli_command ":reload" | grep -q "success"; then
    print_success "JBoss recargado"
    print_info "Esperando a que JBoss esté listo..."
    sleep 10
else
    print_warning "Reload manual puede ser necesario"
fi

# Paso 9: Verificación final
print_header "📋 Verificación Final"

echo -e "${GREEN}System Properties restantes:${NC}"
run_cli_command ":read-children-names(child-type=system-property)" | grep -A 100 "result" || true

echo -e "\n${GREEN}DataSources restantes:${NC}"
run_cli_command "/subsystem=datasources:read-children-names(child-type=data-source)" | grep -A 100 "result" || true

echo -e "\n${GREEN}Credential Stores restantes:${NC}"
run_cli_command "/subsystem=elytron:read-children-names(child-type=credential-store)" | grep -A 100 "result" || true

# Paso 10: Finalización
print_header "✅ Reset Completado"

print_success "Laboratorio reseteado exitosamente"
echo ""
print_info "El lab está ahora en estado limpio"
echo ""
print_info "Para reconfigurar el lab, ejecuta:"
echo "  ./scripts/setup-lab.sh"
echo ""
print_info "O puedes empezar manualmente con los ejercicios:"
echo "  cd exercises/01-basic-cli"
echo ""

print_success "🎓 ¡Listo para comenzar de nuevo!"