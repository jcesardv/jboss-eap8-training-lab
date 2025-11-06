#!/bin/bash

# ============================================
# Escenario 1: Romper DataSource
# ============================================
# Este script corrompe intencionalmente el datasource
# para que experimentes un error real de conexión a BD
# ============================================

set -e

# Colores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
NC='\033[0m'

# ============================================
# HEADER
# ============================================

clear
echo -e "${RED}"
cat << "EOF"
╔═══════════════════════════════════════════════════════╗
║                                                       ║
║   ⚠️  ESCENARIO DE TROUBLESHOOTING #1 ⚠️             ║
║                                                       ║
║              DATASOURCE ROTO                          ║
║                                                       ║
║   Este script va a ROMPER tu datasource              ║
║   Tu misión: Diagnosticar y reparar                  ║
║                                                       ║
╚═══════════════════════════════════════════════════════╝
EOF
echo -e "${NC}\n"

# ============================================
# VERIFICACIONES
# ============================================

echo -e "${BLUE}🔍 Verificando que JBoss esté corriendo...${NC}"
if ! docker ps | grep -q "jboss-lab"; then
    echo -e "${RED}❌ ERROR: JBoss no está corriendo${NC}"
    echo "Inicia el lab primero: docker-compose up -d"
    exit 1
fi
echo -e "${GREEN}✅ JBoss está corriendo${NC}\n"

# Esperar a que JBoss esté completamente iniciado
echo -e "${BLUE}⏳ Esperando a que JBoss esté listo...${NC}"
sleep 5

# ============================================
# GUARDAR ESTADO ACTUAL (BACKUP)
# ============================================

echo -e "${BLUE}💾 Guardando backup de configuración actual...${NC}"

# Crear directorio de backups si no existe
mkdir -p ../backups

# Guardar configuración del datasource actual
BACKUP_FILE="../backups/datasource-backup-$(date +%Y%m%d-%H%M%S).txt"

docker exec jboss-lab /opt/jboss/wildfly/bin/jboss-cli.sh --connect \
  --command="/subsystem=datasources/data-source=labDS:read-resource" \
  > "$BACKUP_FILE" 2>&1 || true

echo -e "${GREEN}✅ Backup guardado en: $BACKUP_FILE${NC}\n"

# ============================================
# CREAR EL PROBLEMA
# ============================================

echo -e "${RED}💥 ROMPIENDO EL DATASOURCE...${NC}\n"

# Problema 1: Cambiar la contraseña a una incorrecta
echo -e "${YELLOW}🔧 Cambiando password del datasource a uno incorrecto...${NC}"
docker exec jboss-lab /opt/jboss/wildfly/bin/jboss-cli.sh --connect \
  --command="/subsystem=datasources/data-source=labDS:write-attribute(name=password, value=\"WrongPassword123\")" \
  2>&1 || true

# Problema 2: Cambiar el puerto de conexión a uno incorrecto
echo -e "${YELLOW}🔧 Modificando URL de conexión...${NC}"
docker exec jboss-lab /opt/jboss/wildfly/bin/jboss-cli.sh --connect \
  --command="/subsystem=datasources/data-source=labDS:write-attribute(name=connection-url, value=\"jdbc:oracle:thin:@oracle-lab:9999:XE\")" \
  2>&1 || true

# Problema 3: Reducir timeout para que falle más rápido (para testing)
echo -e "${YELLOW}🔧 Reduciendo timeout de conexión...${NC}"
docker exec jboss-lab /opt/jboss/wildfly/bin/jboss-cli.sh --connect \
  --command="/subsystem=datasources/data-source=labDS:write-attribute(name=blocking-timeout-wait-millis, value=3000)" \
  2>&1 || true

echo -e "${GREEN}✅ Datasource corrompido exitosamente${NC}\n"

# ============================================
# VERIFICAR QUE ESTÁ ROTO
# ============================================

echo -e "${BLUE}🧪 Verificando que el datasource esté realmente roto...${NC}"
sleep 2

TEST_RESULT=$(docker exec jboss-lab /opt/jboss/wildfly/bin/jboss-cli.sh --connect \
  --command="/subsystem=datasources/data-source=labDS:test-connection-in-pool" \
  2>&1 || true)

if echo "$TEST_RESULT" | grep -q "success"; then
    echo -e "${YELLOW}⚠️  Hmm, el datasource aún funciona. Esto no debería pasar.${NC}"
else
    echo -e "${RED}✅ CONFIRMADO: Datasource está roto (esto es lo que queremos)${NC}"
fi

# ============================================
# GENERAR EVIDENCIA DEL PROBLEMA
# ============================================

echo -e "\n${PURPLE}📋 GENERANDO EVIDENCIA DEL PROBLEMA...${NC}\n"

# Crear archivo de evidencia
EVIDENCE_FILE="../evidence/scenario-01-evidence-$(date +%Y%m%d-%H%M%S).log"
mkdir -p ../evidence

{
    echo "============================================"
    echo "ESCENARIO 1: DataSource Roto"
    echo "Timestamp: $(date)"
    echo "============================================"
    echo ""
    echo "--- Configuración Actual del DataSource ---"
    docker exec jboss-lab /opt/jboss/wildfly/bin/jboss-cli.sh --connect \
      --command="/subsystem=datasources/data-source=labDS:read-resource" 2>&1 || true
    echo ""
    echo "--- Test de Conexión ---"
    docker exec jboss-lab /opt/jboss/wildfly/bin/jboss-cli.sh --connect \
      --command="/subsystem=datasources/data-source=labDS:test-connection-in-pool" 2>&1 || true
    echo ""
    echo "--- Últimos logs con errores ---"
    docker logs jboss-lab --tail 50 2>&1 | grep -i "error\|exception\|datasource" || echo "No hay errores visibles aún"
} > "$EVIDENCE_FILE"

echo -e "${GREEN}✅ Evidencia guardada en: $EVIDENCE_FILE${NC}\n"

# ============================================
# INSTRUCCIONES PARA EL USUARIO
# ============================================

echo -e "${PURPLE}"
cat << "EOF"
╔═══════════════════════════════════════════════════════╗
║                                                       ║
║            🎯 TU MISIÓN COMIENZA AHORA 🎯            ║
║                                                       ║
╚═══════════════════════════════════════════════════════╝
EOF
echo -e "${NC}"

echo -e "${YELLOW}📋 SÍNTOMAS QUE VAS A OBSERVAR:${NC}"
echo "  • Test de conexión al datasource falla"
echo "  • Errores en los logs relacionados con BD"
echo "  • Aplicaciones no pueden conectar a Oracle"
echo ""

echo -e "${BLUE}🔍 COMANDOS ÚTILES PARA DIAGNOSTICAR:${NC}"
echo ""
echo "  # Conectar al CLI"
echo "  docker exec -it jboss-lab /opt/jboss/wildfly/bin/jboss-cli.sh --connect"
echo ""
echo "  # Ver configuración del datasource"
echo "  /subsystem=datasources/data-source=labDS:read-resource"
echo ""
echo "  # Probar conexión"
echo "  /subsystem=datasources/data-source=labDS:test-connection-in-pool"
echo ""
echo "  # Ver logs"
echo "  docker logs jboss-lab --tail 100"
echo ""
echo "  # Ver solo errores"
echo "  docker logs jboss-lab 2>&1 | grep -i 'error\|exception'"
echo ""

echo -e "${GREEN}💡 PISTAS:${NC}"
echo "  1. ¿Qué cambió en la configuración del datasource?"
echo "  2. ¿La URL de conexión es correcta?"
echo "  3. ¿Las credenciales son correctas?"
echo "  4. ¿Oracle está escuchando en ese puerto?"
echo ""

echo -e "${RED}⏱️  TIEMPO ESTIMADO: 15-20 minutos${NC}"
echo ""

echo -e "${YELLOW}📖 NO MIRES LA SOLUCIÓN todavía. Intenta diagnosticar por tu cuenta.${NC}"
echo ""

echo -e "${BLUE}🆘 SI TE ATASCAS:${NC}"
echo "  1. Lee las pistas en: exercises/troubleshooting/README.md"
echo "  2. Revisa los logs cuidadosamente"
echo "  3. Solo como último recurso, mira la solución completa"
echo ""

echo -e "${GREEN}🔧 CUANDO TERMINES DE REPARAR:${NC}"
echo "  Verifica que funcione con:"
echo "  /subsystem=datasources/data-source=labDS:test-connection-in-pool"
echo ""

echo -e "${PURPLE}💾 TU BACKUP ESTÁ EN:${NC}"
echo "  $BACKUP_FILE"
echo ""

echo -e "${PURPLE}"
cat << "EOF"
╔═══════════════════════════════════════════════════════╗
║                                                       ║
║          ¡BUENA SUERTE, TROUBLESHOOTER! 🔧           ║
║                                                       ║
╚═══════════════════════════════════════════════════════╝
EOF
echo -e "${NC}\n"

# ============================================
# CREAR SCRIPT DE RESTAURACIÓN AUTOMÁTICA
# ============================================

RESTORE_SCRIPT="../restore-scenarios/01-restore-datasource.sh"
mkdir -p ../restore-scenarios

cat > "$RESTORE_SCRIPT" << 'RESTORE_EOF'
#!/bin/bash
# Restauración automática del Escenario 1

echo "🔧 Restaurando datasource a configuración correcta..."

# Restaurar password correcto
docker exec jboss-lab /opt/jboss/wildfly/bin/jboss-cli.sh --connect \
  --command="/subsystem=datasources/data-source=labDS:write-attribute(name=password, value=\"AppPass123\")"

# Restaurar URL correcta
docker exec jboss-lab /opt/jboss/wildfly/bin/jboss-cli.sh --connect \
  --command="/subsystem=datasources/data-source=labDS:write-attribute(name=connection-url, value=\"jdbc:oracle:thin:@oracle-lab:1521:XE\")"

# Restaurar timeout normal
docker exec jboss-lab /opt/jboss/wildfly/bin/jboss-cli.sh --connect \
  --command="/subsystem=datasources/data-source=labDS:write-attribute(name=blocking-timeout-wait-millis, value=30000)"

echo "✅ Datasource restaurado"

# Probar
echo "🧪 Probando conexión..."
docker exec jboss-lab /opt/jboss/wildfly/bin/jboss-cli.sh --connect \
  --command="/subsystem=datasources/data-source=labDS:test-connection-in-pool"

echo ""
echo "✅ Si ves 'outcome => success' arriba, el datasource está reparado"
RESTORE_EOF

chmod +x "$RESTORE_SCRIPT"

echo -e "${YELLOW}📝 Script de restauración automática creado en:${NC}"
echo "  $RESTORE_SCRIPT"
echo ""
echo -e "${RED}⚠️  NO LO USES A MENOS QUE TE RINDAS COMPLETAMENTE${NC}"
echo ""

# ============================================
# LOG FINAL
# ============================================

{
    echo ""
    echo "============================================"
    echo "ESCENARIO INICIADO"
    echo "Timestamp: $(date)"
    echo "Backup: $BACKUP_FILE"
    echo "Evidencia: $EVIDENCE_FILE"
    echo "Restauración: $RESTORE_SCRIPT"
    echo "============================================"
} >> "$EVIDENCE_FILE"

echo -e "${GREEN}🎬 El escenario está configurado y listo.${NC}"
echo -e "${BLUE}🚀 ¡Que comience el troubleshooting!${NC}\n"