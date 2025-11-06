# Ejercicio 1: Comandos Básicos de JBoss CLI

## 🎯 Objetivos

Al completar este ejercicio, serás capaz de:

- ✅ Conectarte al CLI de JBoss/WildFly
- ✅ Navegar por la estructura de subsistemas
- ✅ Leer atributos y recursos
- ✅ Entender la jerarquía de configuración
- ✅ Usar comandos básicos de administración

## 📚 Teoría Rápida

### ¿Qué es el JBoss CLI?

El **Command Line Interface (CLI)** de JBoss es una herramienta de administración que permite:
- Configurar el servidor
- Desplegar aplicaciones
- Monitorear recursos
- Automatizar tareas

### Estructura de Comandos
```
/subsystem=datasources/data-source=myDS:read-resource
│              │                │        │
│              │                │        └─ Operación
│              │                └─ Nombre del recurso
│              └─ Tipo de recurso hijo
└─ Subsistema
```

## 🚀 Inicio Rápido

### 1. Conectar al CLI
```bash
# Opción A: Desde fuera del contenedor
docker exec -it jboss-lab /opt/jboss/wildfly/bin/jboss-cli.sh --connect

# Opción B: Entrar al contenedor primero
docker exec -it jboss-lab bash
/opt/jboss/wildfly/bin/jboss-cli.sh --connect
```

**Output esperado:**
```
[standalone@localhost:9990 /]
```

### 2. Verificar Conexión
```bash
# Ver estado del servidor
:read-attribute(name=server-state)
```

**Output esperado:**
```
{
    "outcome" => "success",
    "result" => "running"
}
```

## 📝 Ejercicios Paso a Paso

### Ejercicio 1.1: Exploración Básica

#### Paso 1: Ver información del servidor
```bash
# Ver el nombre del servidor
:read-attribute(name=name)

# Ver la versión de WildFly
:read-attribute(name=product-version)

# Ver el modo de ejecución
:read-attribute(name=launch-type)
```

**✍️ Anota aquí tus resultados:**
- Nombre del servidor: _______________
- Versión: _______________
- Modo: _______________

#### Paso 2: Listar todos los subsistemas
```bash
# Ver todos los subsistemas disponibles
:read-children-names(child-type=subsystem)
```

**📋 Deberías ver subsistemas como:**
- datasources
- logging
- elytron
- undertow
- deployment-scanner
- etc.

#### Paso 3: Explorar un subsistema específico
```bash
# Ver el subsistema de datasources
/subsystem=datasources:read-resource
```

**🤔 Pregunta:** ¿Cuántos datasources hay configurados actualmente?

Respuesta: _______________

### Ejercicio 1.2: Navegación por la Jerarquía

#### Paso 1: Ver estructura completa (recursivo)
```bash
# Ver todo el subsistema datasources con recursión
/subsystem=datasources:read-resource(recursive=true)
```

**⚠️ Nota:** Esto genera MUCHA salida. Usa con cuidado.

#### Paso 2: Navegar a un recurso específico
```bash
# Si tienes el datasource 'labDS' configurado
/subsystem=datasources/data-source=labDS:read-resource

# Ver solo la URL de conexión
/subsystem=datasources/data-source=labDS:read-attribute(name=connection-url)

# Ver si está habilitado
/subsystem=datasources/data-source=labDS:read-attribute(name=enabled)
```

#### Paso 3: Listar todos los datasources
```bash
# Ver nombres de todos los datasources
/subsystem=datasources:read-children-names(child-type=data-source)
```

### Ejercicio 1.3: System Properties

#### Paso 1: Listar todas las system properties
```bash
:read-children-names(child-type=system-property)
```

#### Paso 2: Leer una property específica
```bash
# Si existe docservice.uri
/system-property=docservice.uri:read-resource

# Ver solo el valor
/system-property=docservice.uri:read-attribute(name=value)
```

#### Paso 3: Crear tu primera system property
```bash
# Crear una property de prueba
/system-property=mi.primera.property:add(value="Hola JBoss")

# Verificar que se creó
/system-property=mi.primera.property:read-resource

# Ver todas las properties de nuevo
:read-children-names(child-type=system-property)
```

**✅ ¿La ves en la lista?**

#### Paso 4: Modificar una property
```bash
# Cambiar el valor
/system-property=mi.primera.property:write-attribute(name=value, value="Modificado!")

# Verificar el cambio
/system-property=mi.primera.property:read-attribute(name=value)
```

#### Paso 5: Eliminar la property
```bash
# Eliminar
/system-property=mi.primera.property:remove

# Verificar que ya no existe
:read-children-names(child-type=system-property)
```

### Ejercicio 1.4: Deployments

#### Paso 1: Ver deployments actuales
```bash
# Listar todos los deployments
deployment-info

# O de forma más técnica
:read-children-names(child-type=deployment)
```

#### Paso 2: Ver información de un deployment específico
```bash
# Si tienes un deployment llamado 'app.war'
/deployment=app.war:read-resource

# Ver su estado
/deployment=app.war:read-attribute(name=status)

# Ver su runtime name
/deployment=app.war:read-attribute(name=runtime-name)
```

### Ejercicio 1.5: Operaciones del Servidor

#### Paso 1: Ver información del sistema
```bash
# Ver uso de memoria
:read-attribute(name=server-state)

# Ver uptime
/core-service=platform-mbean/type=runtime:read-attribute(name=uptime)

# Ver nombre del host
/core-service=platform-mbean/type=runtime:read-attribute(name=name)
```

#### Paso 2: Operaciones administrativas
```bash
# Ver estado del servidor
:read-attribute(name=server-state)

# Shutdown (¡CUIDADO! Solo para práctica)
# :shutdown

# Reload (reiniciar sin apagar)
# :reload
```

**⚠️ No ejecutes shutdown o reload a menos que estés listo para reiniciar**

### Ejercicio 1.6: Logs y Logging

#### Paso 1: Ver configuración de logging
```bash
# Ver subsistema de logging
/subsystem=logging:read-resource

# Ver todos los loggers
/subsystem=logging:read-children-names(child-type=logger)

# Ver nivel de log del root logger
/subsystem=logging/root-logger=ROOT:read-attribute(name=level)
```

#### Paso 2: Ver log handlers
```bash
# Ver todos los handlers
/subsystem=logging:read-children-names(child-type=periodic-rotating-file-handler)

# Ver configuración del server.log
/subsystem=logging/periodic-rotating-file-handler=FILE:read-resource
```

## 🎓 Comandos Útiles de Referencia

### Ayuda y Documentación
```bash
# Ayuda general
help

# Ayuda de un comando específico
help :read-resource

# Ver todas las operaciones disponibles
:read-operation-names

# Ver descripción de una operación
:read-operation-description(name=read-resource)
```

### Autocompletado
```bash
# Presiona TAB para autocompletar
/subsystem=<TAB>
/subsystem=datasources/<TAB>
```

### Historial
```bash
# Ver historial de comandos
history

# Limpiar historial
history --clear
```

### Salir
```bash
# Salir del CLI
quit
# o
exit
```

## 🏆 Desafíos Adicionales

### Desafío 1: Explorador

Encuentra y anota:
1. ¿Cuántos subsistemas tiene el servidor? _______________
2. ¿Cuál es el puerto HTTP por defecto? _______________
3. ¿Cuántos deployments hay activos? _______________

**Pistas:**
- Subsistemas: `:read-children-names(child-type=subsystem)`
- Puerto HTTP: `/subsystem=undertow/server=default-server/http-listener=default:read-attribute(name=socket-binding)`
- Deployments: `deployment-info`

### Desafío 2: System Properties

Crea las siguientes system properties:
- `app.nombre` con valor "Mi Aplicación"
- `app.version` con valor "1.0.0"
- `app.ambiente` con valor "lab"

Luego:
1. Verifica que todas existen
2. Modifica `app.version` a "1.0.1"
3. Elimina todas las properties

### Desafío 3: Investigación

Responde estas preguntas investigando con CLI:
1. ¿Qué datasource viene configurado por defecto? _______________
2. ¿Cuál es el timeout por defecto de las sesiones HTTP? _______________
3. ¿Cuántos log handlers hay configurados? _______________

## ✅ Checklist de Completitud

Marca cada item cuando lo completes:

- [ ] Me conecté exitosamente al CLI
- [ ] Listé todos los subsistemas
- [ ] Exploré el subsistema de datasources
- [ ] Creé, modifiqué y eliminé una system property
- [ ] Vi información de deployments
- [ ] Exploré la configuración de logging
- [ ] Completé al menos 2 desafíos
- [ ] Entiendo la estructura de comandos CLI

## 📖 Recursos Adicionales

- [WildFly CLI Documentation](https://docs.wildfly.org/31/Admin_Guide.html#Command_Line_Interface)
- [Cheatsheet del repositorio](../../docs/cli-cheatsheet.md)

## ➡️ Siguiente Ejercicio

Una vez completado este ejercicio, continúa con:

**[Ejercicio 2: System Properties Avanzadas](../02-system-properties/README.md)**

---

**🎉 ¡Felicidades por completar el Ejercicio 1!**

Si tienes dudas, revisa los logs:
```bash
docker logs jboss-lab -f
```