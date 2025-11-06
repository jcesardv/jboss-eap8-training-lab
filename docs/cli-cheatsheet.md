# JBoss CLI Cheatsheet

Referencia rápida de comandos más utilizados en JBoss EAP 8 / WildFly 31.

## 🔌 Conexión y Básicos

### Conectar al CLI
```bash
# Conectar localmente
/opt/jboss/wildfly/bin/jboss-cli.sh --connect

# Conectar a host remoto
jboss-cli.sh --connect --controller=192.168.1.100:9990

# Conectar con credenciales
jboss-cli.sh --connect --user=admin --password=password
```

### Operaciones Básicas
```bash
# Estado del servidor
:read-attribute(name=server-state)

# Información del servidor
:read-attribute(name=product-version)
:read-attribute(name=name)
:read-attribute(name=launch-type)

# Recargar servidor
:reload

# Apagar servidor
:shutdown

# Reiniciar en modo admin-only
:shutdown(restart=true, admin-only=true)
```

### Ayuda y Documentación
```bash
# Ayuda general
help

# Ayuda de comando específico
help :read-resource
help deployment-info

# Listar operaciones disponibles
:read-operation-names

# Descripción de operación
:read-operation-description(name=read-resource)
```

## 📁 Navegación y Exploración

### Listar Recursos
```bash
# Listar subsistemas
:read-children-names(child-type=subsystem)

# Listar system properties
:read-children-names(child-type=system-property)

# Listar deployments
:read-children-names(child-type=deployment)

# Listar interfaces
:read-children-names(child-type=interface)
```

### Leer Recursos
```bash
# Leer recurso simple
/subsystem=datasources:read-resource

# Leer con recursión (todo el árbol)
/subsystem=datasources:read-resource(recursive=true)

# Leer solo atributos configurados (sin defaults)
/subsystem=datasources:read-resource(include-defaults=false)

# Leer con runtime info
/subsystem=datasources:read-resource(include-runtime=true)
```

### Leer Atributos
```bash
# Leer atributo específico
/subsystem=undertow/server=default-server/http-listener=default:read-attribute(name=socket-binding)

# Leer todos los atributos
/system-property=docservice.uri:read-resource
```

## ⚙️ System Properties

### Crear, Leer, Actualizar, Eliminar (CRUD)
```bash
# Crear system property
/system-property=mi.propiedad:add(value="valor")

# Leer todas las properties
:read-children-names(child-type=system-property)

# Leer property específica
/system-property=mi.propiedad:read-resource
/system-property=mi.propiedad:read-attribute(name=value)

# Actualizar property
/system-property=mi.propiedad:write-attribute(name=value, value="nuevo_valor")

# Eliminar property
/system-property=mi.propiedad:remove
```

### Ejemplos Prácticos
```bash
# Configurar URL de servicio externo
/system-property=api.url:add(value="http://api.example.com")

# Configurar timeout
/system-property=app.timeout:add(value="30000")

# Configurar con credential store
/system-property=db.password:add(value="${CREDENTIAL_STORE:my-store:db-pass}")
```

## 🔐 Credential Store (Elytron)

### Crear Credential Store
```bash
# Crear credential store
/subsystem=elytron/credential-store=my-store:add(
    location=credentials.jceks,
    relative-to=jboss.server.data.dir,
    credential-reference={clear-text="MasterPassword123!"},
    create=true
)
```

### Gestionar Aliases
```bash
# Agregar alias
/subsystem=elytron/credential-store=my-store:add-alias(
    alias=db-password,
    secret-value="MySecretPass123"
)

# Listar aliases
/subsystem=elytron/credential-store=my-store:read-aliases

# Eliminar alias
/subsystem=elytron/credential-store=my-store:remove-alias(alias=db-password)

# Verificar alias existe
/subsystem=elytron/credential-store=my-store:read-alias(alias=db-password)
```

### Eliminar Credential Store
```bash
/subsystem=elytron/credential-store=my-store:remove
```

## 🗄️ DataSources

### Listar DataSources
```bash
# Listar todos
/subsystem=datasources:read-children-names(child-type=data-source)

# Ver información completa
/subsystem=datasources:read-resource(recursive=true)
```

### Crear DataSource
```bash
# DataSource básico
/subsystem=datasources/data-source=myDS:add(
    jndi-name=java:jboss/datasources/MyDS,
    driver-name=oracle,
    connection-url=jdbc:oracle:thin:@localhost:1521:XE,
    user-name=appuser,
    password=password123,
    enabled=true
)

# Con credential store
/subsystem=datasources/data-source=secureDS:add(
    jndi-name=java:jboss/datasources/SecureDS,
    driver-name=oracle,
    connection-url=jdbc:oracle:thin:@localhost:1521:XE,
    user-name="${CREDENTIAL_STORE:my-store:db-user}",
    password="${CREDENTIAL_STORE:my-store:db-password}",
    enabled=true,
    min-pool-size=5,
    max-pool-size=20
)
```

### Gestionar DataSource
```bash
# Leer datasource
/subsystem=datasources/data-source=myDS:read-resource

# Modificar atributo
/subsystem=datasources/data-source=myDS:write-attribute(name=max-pool-size, value=50)

# Enable/Disable
/subsystem=datasources/data-source=myDS:enable
/subsystem=datasources/data-source=myDS:disable

# Probar conexión
/subsystem=datasources/data-source=myDS:test-connection-in-pool

# Flush connections
/subsystem=datasources/data-source=myDS:flush-all-connection-in-pool

# Eliminar datasource
/subsystem=datasources/data-source=myDS:remove
```

### JDBC Drivers
```bash
# Listar drivers instalados
/subsystem=datasources:read-children-names(child-type=jdbc-driver)

# Ver driver específico
/subsystem=datasources/jdbc-driver=oracle:read-resource

# Agregar driver (debe existir como módulo)
/subsystem=datasources/jdbc-driver=oracle:add(
    driver-name=oracle,
    driver-module-name=com.oracle,
    driver-class-name=oracle.jdbc.OracleDriver
)
```

## 📦 Deployments

### Información de Deployments
```bash
# Lista simple
deployment-info

# Lista detallada
:read-children-names(child-type=deployment)

# Info de deployment específico
/deployment=myapp.war:read-resource

# Estado del deployment
/deployment=myapp.war:read-attribute(name=status)
/deployment=myapp.war:read-attribute(name=enabled)
```

### Deploy
```bash
# Deploy desde filesystem
deploy /path/to/myapp.war

# Deploy con runtime name diferente
deploy /path/to/myapp.war --runtime-name=app.war

# Deploy deshabilitado (no arranca)
deploy /path/to/myapp.war --disabled

# Deploy forzando (si ya existe)
deploy /path/to/myapp.war --force
```

### Undeploy
```bash
# Undeploy simple
undeploy myapp.war

# Undeploy manteniendo contenido (solo deshabilita)
undeploy myapp.war --keep-content
```

### Enable/Disable
```bash
# Deshabilitar (sin eliminar)
/deployment=myapp.war:undeploy

# Habilitar
/deployment=myapp.war:deploy
```

### Redeploy
```bash
# Redeploy
/deployment=myapp.war:redeploy

# Full replace
deploy /path/to/myapp-new.war --name=myapp.war --force
```

## 📝 Logging

### Ver Configuración
```bash
# Ver subsistema logging
/subsystem=logging:read-resource

# Ver loggers
/subsystem=logging:read-children-names(child-type=logger)

# Ver nivel del root logger
/subsystem=logging/root-logger=ROOT:read-attribute(name=level)

# Ver handlers
/subsystem=logging:read-children-names(child-type=periodic-rotating-file-handler)
```

### Modificar Logging
```bash
# Cambiar nivel del root logger
/subsystem=logging/root-logger=ROOT:write-attribute(name=level, value=DEBUG)

# Crear logger para paquete específico
/subsystem=logging/logger=com.example.myapp:add(level=DEBUG)

# Modificar logger existente
/subsystem=logging/logger=com.example.myapp:write-attribute(name=level, value=INFO)

# Eliminar logger
/subsystem=logging/logger=com.example.myapp:remove
```

### Handlers
```bash
# Ver handler de archivo
/subsystem=logging/periodic-rotating-file-handler=FILE:read-resource

# Modificar formato del log
/subsystem=logging/periodic-rotating-file-handler=FILE:write-attribute(
    name=formatter,
    value="%d{yyyy-MM-dd HH:mm:ss,SSS} %-5p [%c] (%t) %s%e%n"
)
```

## 🌐 HTTP/Undertow

### Ver Configuración HTTP
```bash
# Ver subsistema undertow
/subsystem=undertow:read-resource

# Ver listener HTTP
/subsystem=undertow/server=default-server/http-listener=default:read-resource

# Ver puerto
/subsystem=undertow/server=default-server/http-listener=default:read-attribute(name=socket-binding)

# Ver buffer pool
/subsystem=undertow/buffer-cache=default:read-resource
```

### Modificar HTTP
```bash
# Cambiar max post size
/subsystem=undertow/server=default-server/http-listener=default:write-attribute(
    name=max-post-size,
    value=10485760
)
```

## 🔍 Monitoreo y Runtime

### Información del Sistema
```bash
# Ver memoria JVM
/core-service=platform-mbean/type=memory:read-resource(include-runtime=true)

# Ver threads
/core-service=platform-mbean/type=threading:read-resource(include-runtime=true)

# Ver uptime
/core-service=platform-mbean/type=runtime:read-attribute(name=uptime)

# Ver carga del sistema
/core-service=platform-mbean/type=operating-system:read-resource(include-runtime=true)
```

### Estadísticas de DataSource
```bash
# Ver estadísticas del pool
/subsystem=datasources/data-source=myDS/statistics=pool:read-resource(include-runtime=true)

# Ver conexiones activas
/subsystem=datasources/data-source=myDS/statistics=pool:read-attribute(name=ActiveCount)

# Ver estadísticas JDBC
/subsystem=datasources/data-source=myDS/statistics=jdbc:read-resource(include-runtime=true)
```

## 💾 Backup y Configuración

### Exportar Configuración
```bash
# Leer configuración completa como XML
:read-config-as-xml

# Guardar en archivo (desde fuera del CLI)
jboss-cli.sh --connect --command=":read-config-as-xml" > standalone-backup.xml
```

### Batch Commands
```bash
# Iniciar batch
batch

# Agregar comandos
/system-property=prop1:add(value="value1")
/system-property=prop2:add(value="value2")

# Ejecutar batch
run-batch

# Descartar batch
discard-batch
```

### Scripts
```bash
# Ejecutar script desde archivo
run-batch --file=/path/to/commands.cli

# O desde línea de comandos
jboss-cli.sh --connect --file=/path/to/commands.cli
```

## 🛠️ Utilidades

### Historia
```bash
# Ver historial
history

# Limpiar historial
history --clear

# Ejecutar comando anterior
!-1
```

### Variables
```bash
# Definir variable
set myVar=valor

# Usar variable
/system-property=test:add(value=$myVar)
```

### If-Else
```bash
# Condicional
if (outcome == success) of /system-property=test:read-resource
    echo "Existe"
else
    echo "No existe"
end-if
```

## 🔧 Troubleshooting

### Diagnosticar Problemas
```bash
# Ver logs del servidor
:read-log-file

# Ver últimas 50 líneas
:read-log-file(lines=50, tail=true)

# Ver errores de deployment
/deployment=myapp.war:read-attribute(name=failure-description)

# Ver subsistema con problemas
/subsystem=datasources:read-resource(include-runtime=true)
```

### Modo Admin Only
```bash
# Iniciar en admin-only
:shutdown(restart=true, admin-only=true)

# Volver a modo normal
:reload(admin-only=false)
```

## 📋 Atajos de Teclado

| Atajo | Función |
|-------|---------|
| `Tab` | Autocompletar |
| `Ctrl + R` | Buscar en historial |
| `Ctrl + A` | Ir al inicio de línea |
| `Ctrl + E` | Ir al final de línea |
| `Ctrl + U` | Borrar línea |
| `Ctrl + C` | Cancelar comando |
| `↑` / `↓` | Navegar historial |

## 💡 Tips y Trucos

### Usar Tab para Descubrir
```bash
# Presiona Tab para ver opciones
/subsystem=<Tab>
/subsystem=datasources/<Tab>
```

### Formatear Output
```bash
# Output en JSON
:read-resource(recursive=true) --headers={json.pretty=true}
```

### Expresiones
```bash
# Usar system properties en valores
/system-property=db.url:add(value="${env.DB_URL:jdbc:oracle:thin:@localhost:1521:XE}")

# Usar credential store
value="${CREDENTIAL_STORE:my-store:alias-name}"
```

### Verificar Antes de Eliminar
```bash
# Siempre lee primero
/system-property=mi-prop:read-resource

# Luego elimina
/system-property=mi-prop:remove
```

## 🚨 Comandos Peligrosos

⚠️ **Usar con precaución:**
```bash
# Apagar servidor
:shutdown

# Eliminar todo el subsistema
/subsystem=logging:remove

# Recargar (interrumpe servicio brevemente)
:reload
```

## 📚 Recursos

- [WildFly Admin Guide](https://docs.wildfly.org/31/Admin_Guide.html)
- [CLI Recipes](https://docs.wildfly.org/31/CLI_Recipes.html)
- [Management API](https://docs.wildfly.org/31/wildscribe/)

---

**💾 Guarda este documento como referencia rápida**

Para más ejercicios prácticos, ve a: `exercises/`