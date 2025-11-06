# 🔄 Continuar Sesión - JBoss EAP 8 Training Lab

## 📋 Contexto del Proyecto

Este documento contiene toda la información necesaria para que Claude (o cualquier asistente) retome exactamente donde dejamos la sesión anterior.

---

## 🎯 Objetivo del Proyecto

Crear un **laboratorio completo de entrenamiento para JBoss EAP 8 / WildFly** usando Docker, que incluye:

1. ✅ Entorno Docker con JBoss + Oracle
2. ✅ Ejercicios prácticos paso a paso
3. ✅ Escenarios de troubleshooting realistas
4. ✅ Documentación completa (cheatsheets, guías)
5. ✅ Scripts de automatización
6. ⏳ EN PROGRESO: Más escenarios de troubleshooting

---

## 📁 Estructura del Repositorio
```
jboss-eap8-training-lab/
├── README.md                           ✅ COMPLETO
├── docker-compose.yml                  ✅ COMPLETO
├── .env.example                        ✅ COMPLETO
├── .gitignore                          ✅ COMPLETO
│
├── config/
│   └── application.properties          ✅ COMPLETO
│
├── scripts/
│   ├── setup-lab.sh                    ✅ COMPLETO
│   └── reset-lab.sh                    ✅ COMPLETO
│
├── exercises/
│   ├── 01-basic-cli/
│   │   └── README.md                   ✅ COMPLETO
│   ├── 02-system-properties/
│   │   └── README.md                   ⏳ PENDIENTE
│   ├── 03-credential-store/
│   │   └── README.md                   ⏳ PENDIENTE
│   ├── 04-datasources/
│   │   └── README.md                   ⏳ PENDIENTE
│   ├── 05-deployments/
│   │   └── README.md                   ⏳ PENDIENTE
│   └── troubleshooting/
│       ├── README.md                   ✅ COMPLETO
│       ├── break-scenarios/
│       │   ├── 01-break-datasource.sh  ✅ COMPLETO
│       │   ├── 02-trigger-oom.sh       ⏳ PENDIENTE
│       │   ├── 03-port-conflict.sh     ⏳ PENDIENTE
│       │   ├── 04-break-deployment.sh  ⏳ PENDIENTE
│       │   ├── 05-corrupt-credential-store.sh  ⏳ PENDIENTE
│       │   ├── 06-disable-logging.sh   ⏳ PENDIENTE
│       │   ├── 07-exhaust-pool.sh      ⏳ PENDIENTE
│       │   └── 08-classloading-conflict.sh     ⏳ PENDIENTE
│       ├── restore-scenarios/          (Se generan automáticamente)
│       ├── backups/                    (Se generan automáticamente)
│       └── evidence/                   (Se generan automáticamente)
│
├── deployments/                        📦 Para WARs
│
└── docs/
    ├── cli-cheatsheet.md              ✅ COMPLETO
    ├── troubleshooting-guide.md       ✅ COMPLETO
    ├── admin-console-guide.md         ⏳ PENDIENTE
    └── best-practices.md              ⏳ PENDIENTE
```

---

## 🎨 Características del Proyecto

### ✅ Ya Implementado

1. **Entorno Docker Completo**
   - JBoss/WildFly 31 (necesita imagen alternativa - ver abajo)
   - Oracle XE 21c
   - PostgreSQL (opcional)
   - Networks y volumes configurados

2. **Scripts de Automatización**
   - `setup-lab.sh` - Configura system properties, credential store, datasources
   - `reset-lab.sh` - Limpia todo y vuelve al estado inicial
   - Scripts bien documentados con colores y output claro

3. **Ejercicios Educativos**
   - Ejercicio 1: CLI Básico (completo con desafíos)
   - Más ejercicios planeados (2-5)

4. **Troubleshooting Real**
   - Escenario 1: DataSource roto (script que rompe + guía de reparación)
   - 7 escenarios más planeados
   - Metodología "romper → diagnosticar → reparar"

5. **Documentación**
   - CLI Cheatsheet completo
   - Troubleshooting Guide con errores reales
   - README principal con quick start

### ⏳ Pendiente

1. **Ejercicios 2-5** (System Properties, Credential Store, DataSources, Deployments)
2. **Escenarios de Troubleshooting 2-8**
3. **Guías adicionales** (Admin Console, Best Practices)
4. **Sample applications** para deployar

---

## 🔧 Decisiones de Diseño Importantes

### 1. **Genérico, NO específico a BBVA**
- Originalmente el usuario tenía referencias a BBVA
- Lo cambiamos todo a genérico (docservice, example.com, etc.)
- Para que sea reutilizable en cualquier contexto

### 2. **Filosofía de Aprendizaje**
- Aprender haciendo ("hands-on")
- Romper cosas a propósito (troubleshooting)
- Ejercicios progresivos (básico → avanzado)
- Sin copiar/pegar soluciones, diagnosticar primero

### 3. **Variables de Entorno**
```bash
# Genéricas, ejemplo:
DOCSERVICE_URI=http://document-service:9080/api/v1
DOCSERVICE_REPOSITORY=MAIN_REPO
DOCSERVICE_USER=docuser
DB_USER=appuser
```

### 4. **Estructura de Ejercicios**
Cada ejercicio tiene:
- Teoría rápida
- Pasos prácticos
- Espacios para anotar resultados
- Desafíos adicionales
- Checklist de completitud

### 5. **Escenarios de Troubleshooting**
Cada escenario:
- Script que rompe el sistema
- Backup automático
- Generación de evidencia
- Pistas progresivas (spoiler tags)
- Script de restore (último recurso)
- Instrucciones claras

---

## 🐛 Problema Actual: Imagen Docker

**ERROR:**
```
manifest for quay.io/wildfly/wildfly:31.0.0.Final-jdk21 not found
```

**NECESITA:** Imagen alternativa de Docker Hub pública

---

## 💬 Prompt para Continuar
```
Hola Claude, estoy continuando el proyecto "JBoss EAP 8 Training Lab".

CONTEXTO:
- Repositorio de GitHub para entrenar administración de JBoss
- Hemos creado 12 archivos hasta ahora
- Estructura completa documentada en CONTINUAR_SESION.md

ESTADO ACTUAL:
- Tenemos problema con imagen Docker de WildFly
- Necesitamos alternativa pública de Docker Hub
- Luego continuar con escenarios de troubleshooting (#2-8)

ÚLTIMO ARCHIVO CREADO:
- exercises/troubleshooting/break-scenarios/01-break-datasource.sh

SIGUIENTE TAREA:
1. Resolver problema de imagen Docker
2. Continuar con escenario 02-trigger-oom.sh
3. O lo que yo decida priorizar

ESTILO:
- Archivos completos, uno por uno
- Genérico (sin referencias a empresas)
- Educativo y práctico
- Scripts con colores y bien comentados
- Enfoque en "aprender haciendo"

¿Listo para continuar?
```

---

## 📝 Notas para la Siguiente Sesión

### Prioridades:

1. **URGENTE: Arreglar imagen Docker**
   - Buscar alternativa en Docker Hub
   - Probar que funcione
   - Actualizar docker-compose.yml

2. **Continuar escenarios de troubleshooting**
   - 02-trigger-oom.sh
   - 03-port-conflict.sh
   - etc.

3. **Ejercicios 2-5** (cuando terminemos troubleshooting)

### Ideas Futuras:

- [ ] GitHub Actions para CI/CD del lab
- [ ] Sample WAR applications
- [ ] Video tutorials references
- [ ] Badge de certificación al completar
- [ ] Métricas de progreso por usuario

---

## 🎓 Filosofía del Proyecto

> "No se aprende JBoss leyendo documentación.
> Se aprende rompiendo cosas, diagnosticando errores,
> y reparándolas bajo presión... pero en un ambiente seguro." 🔥

---

## 📞 Información de Contacto

- **Usuario GitHub:** [TU_USUARIO]
- **Repo:** https://github.com/[TU_USUARIO]/jboss-eap8-training-lab
- **Creado:** Noviembre 2024

---

## ✅ Checklist de Archivos Creados

- [x] README.md
- [x] docker-compose.yml
- [x] .env.example
- [x] .gitignore
- [x] config/application.properties
- [x] scripts/setup-lab.sh
- [x] scripts/reset-lab.sh
- [x] exercises/01-basic-cli/README.md
- [x] docs/cli-cheatsheet.md
- [x] docs/troubleshooting-guide.md
- [x] exercises/troubleshooting/README.md
- [x] exercises/troubleshooting/break-scenarios/01-break-datasource.sh
- [x] CONTINUAR_SESION.md (este archivo)

**Total: 13 archivos creados** 🎉

---

**Última actualización:** [FECHA ACTUAL]
**Versión del proyecto:** 0.1.0-alpha
**Estado:** En desarrollo activo 🚧