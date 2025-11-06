# 🎓 JBoss EAP 8 Training Lab

Laboratorio completo y práctico para dominar la administración de **JBoss EAP 8 / WildFly** usando Docker. Aprende configuración de system properties, credential stores, datasources, deployments y más.

![JBoss](https://img.shields.io/badge/JBoss-EAP%208-red?style=for-the-badge&logo=redhat)
![WildFly](https://img.shields.io/badge/WildFly-31-orange?style=for-the-badge)
![Docker](https://img.shields.io/badge/Docker-Compose-blue?style=for-the-badge&logo=docker)

## 🎯 Objetivos de Aprendizaje

Al completar este lab, serás capaz de:

- ✅ Administrar JBoss EAP 8 mediante CLI y Admin Console
- ✅ Configurar System Properties para diferentes ambientes
- ✅ Implementar Credential Stores para seguridad
- ✅ Configurar DataSources (Oracle, PostgreSQL, MySQL)
- ✅ Realizar deployments y troubleshooting
- ✅ Automatizar configuraciones con scripts
- ✅ Aplicar mejores prácticas de seguridad

## 📋 Prerequisitos

- Docker Desktop instalado
- Docker Compose (incluido en Docker Desktop)
- Git
- Editor de texto (VS Code recomendado)
- 4GB RAM disponible
- Conocimientos básicos de Linux/Bash

## 🚀 Quick Start
```bash
# 1. Clonar el repositorio
git clone https://github.com/TU_USUARIO/jboss-eap8-training-lab.git
cd jboss-eap8-training-lab

# 2. Copiar variables de entorno
cp .env.example .env

# 3. Levantar el laboratorio
docker-compose up -d

# 4. Esperar que JBoss inicie (30-60 segundos)
docker logs jboss-lab -f

# 5. Acceder al Admin Console
# URL: http://localhost:9990
# Usuario: admin
# Password: Admin123!
```

## 🏗️ Arquitectura del Lab
```
┌─────────────────────────────────────────────────┐
│  Host Machine (tu computadora)                  │
│                                                 │
│  ┌───────────────────────────────────────────┐ │
│  │  Docker Network: jboss-lab-network        │ │
│  │                                           │ │
│  │  ┌─────────────────┐  ┌────────────────┐ │ │
│  │  │  jboss-lab      │  │  oracle-lab    │ │ │
│  │  │  WildFly 31     │  │  Oracle XE 21  │ │ │
│  │  │  Port: 8080     │  │  Port: 1521    │ │ │
│  │  │  Admin: 9990    │  │                │ │ │
│  │  └─────────────────┘  └────────────────┘ │ │
│  │                                           │ │
│  │  Volumes:                                 │ │
│  │  - ./config     → JBoss config           │ │
│  │  - ./deployments → WAR/EAR files         │ │
│  │  - ./data       → Persistent data        │ │
│  └───────────────────────────────────────────┘ │
└─────────────────────────────────────────────────┘
```

## 📚 Estructura del Proyecto
```
jboss-eap8-training-lab/
├── README.md                    # Este archivo
├── docker-compose.yml           # Configuración Docker
├── .env.example                 # Template de variables
├── .gitignore                   # Archivos a ignorar
│
├── config/                      # Configuraciones JBoss
│   ├── standalone.xml.backup    # Backup de configuración
│   └── lab-modules/             # Módulos custom
│
├── scripts/                     # Scripts de automatización
│   ├── setup-lab.sh            # Setup inicial
│   ├── create-credential-store.sh
│   ├── configure-datasource.sh
│   └── backup-config.sh
│
├── exercises/                   # Ejercicios prácticos
│   ├── 01-basic-cli/
│   ├── 02-system-properties/
│   ├── 03-credential-store/
│   ├── 04-datasources/
│   ├── 05-deployments/
│   └── 06-troubleshooting/
│
├── deployments/                 # Carpeta para WARs
│   └── sample-app.war
│
└── docs/                        # Documentación
    ├── cli-cheatsheet.md
    ├── admin-console-guide.md
    ├── best-practices.md
    └── troubleshooting-guide.md
```

## 🎮 Ejercicios Disponibles

### 🔰 Nivel Básico
1. **Conexión por CLI** - Aprende a conectarte y navegar
2. **System Properties** - Crear y gestionar properties
3. **Exploración de Subsistemas** - Conoce la estructura de JBoss

### 🔶 Nivel Intermedio
4. **Credential Store** - Implementa seguridad de credenciales
5. **DataSource Oracle** - Configura conexión a base de datos
6. **Deployments** - Deploy/undeploy de aplicaciones

### 🔴 Nivel Avanzado
7. **Performance Tuning** - Optimiza configuración
8. **High Availability** - Configuración de cluster
9. **Monitoreo y Logs** - Troubleshooting avanzado

## 🛠️ Comandos Útiles

### Docker
```bash
# Ver logs
docker logs jboss-lab -f

# Entrar al contenedor
docker exec -it jboss-lab bash

# Reiniciar
docker restart jboss-lab

# Detener todo
docker-compose down

# Limpiar todo (¡cuidado!)
docker-compose down -v
```

### JBoss CLI
```bash
# Conectar
docker exec -it jboss-lab /opt/jboss/wildfly/bin/jboss-cli.sh --connect

# Ver estado del servidor
:read-attribute(name=server-state)

# Listar deployments
deployment-info

# Reload
:reload
```

## 🌐 URLs del Lab

| Servicio | URL | Credenciales |
|----------|-----|--------------|
| Admin Console | http://localhost:9990 | admin / Admin123! |
| Aplicaciones | http://localhost:8080 | - |
| Oracle DB | localhost:1521 | FILEUN / FileunPass123 |

## 📖 Guías y Documentación

- [CLI Cheatsheet](docs/cli-cheatsheet.md) - Comandos más usados
- [Admin Console Guide](docs/admin-console-guide.md) - Uso de la consola web
- [Best Practices](docs/best-practices.md) - Mejores prácticas
- [Troubleshooting](docs/troubleshooting-guide.md) - Solución de problemas

## 🤝 Contribuciones

¿Encontraste un error? ¿Tienes una mejora? ¡Los PRs son bienvenidos!

1. Fork el repositorio
2. Crea tu feature branch (`git checkout -b feature/nueva-funcionalidad`)
3. Commit tus cambios (`git commit -am 'Agrega nueva funcionalidad'`)
4. Push al branch (`git push origin feature/nueva-funcionalidad`)
5. Abre un Pull Request

## 📝 Notas

- Este lab usa **WildFly 31** (equivalente a JBoss EAP 8)
- Configuraciones no son para producción (fines educativos)
- Las credenciales son de ejemplo, cámbialas en entornos reales
- Los datos se persisten en volumes de Docker

## 📜 Licencia

MIT License - Siéntete libre de usar para aprender y enseñar

## 🙏 Agradecimientos

Creado para aprender administración de JBoss EAP 8 de manera práctica y segura.

---

**¿Listo para empezar?** 🚀
```bash
docker-compose up -d && docker logs jboss-lab -f
```

¡Disfruta aprendiendo JBoss! 🎓