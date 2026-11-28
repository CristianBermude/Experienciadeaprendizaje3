# Banco Académico UDB — Sistema de Gestión Bancaria Académica
### Ciclo 02/2026 · Programación Orientada a Objetos (POO901) · UDB Virtual
> **Experiencia de Aprendizaje 3 — Fase 3: Plataforma Web Completa con Servlets, JSP, JavaBeans, Control de Roles y Despliegue en Tomcat**

---

## 🏛️ Descripción del Proyecto

El **Banco Académico UDB** es una solución bancaria integral desarrollada bajo el paradigma orientado a objetos, diseñada con separación estricta en capas (Modelo, Datos/DAO, Lógica de Negocio y Presentación).

El proyecto consta de tres fases evolutivas completadas:
- **Fase 1 (Completada)**: Sistema Desktop Base (Gestión de Clientes CRUD, Creación y Administración de Cuentas Bancarias con Swing, POO, MySQL y JDBC).
- **Fase 2 (Completada)**: Sistema Desktop Completo con Transacciones bancarias simuladas (depósitos, retiros con saldo suficiente, transferencias atómicas ACID con `commit`/`rollback`), Reportes consolidados y bitácora de auditoría mediante **Apache Log4J 2**.
- **Fase 3 (Completada)**: Migración a Plataforma Web moderna utilizando Java EE / Jakarta Servlets, JSP, JavaBeans y servidor Apache Tomcat, implementando autenticación y control de acceso basado en roles (**ADMINISTRADOR**, **CAJERO**, **CLIENTE**) reutilizando al 100% las capas de servicio y persistencia.

---

## 🚀 Guía de Puesta en Marcha y Ejecución Web (Fase 3)

La plataforma web se ejecuta de forma inmediata con **Docker Compose**, levantando simultáneamente el contenedor de **MySQL 8.0** y el servidor **Apache Tomcat 9**:

### 1. Compilar y Empaquetar el Archivo WAR:
```bash
./build_war.sh
```
*(Este script compila los paquetes Java con compatibilidad Java 17 LTS, inyecta la configuración Log4j 2, empaqueta las vistas JSP y genera `dist/banco.war`)*

### 2. Iniciar los Contenedores (Base de Datos + Servidor Web Tomcat):
```bash
docker compose up -d
```

### 3. Acceder a la Plataforma Web:
Abra su navegador web e ingrese a:
👉 **[http://localhost:8080/banco](http://localhost:8080/banco)**

---

## 👥 Cuentas de Acceso y Roles del Sistema

La pantalla de inicio de sesión incluye botones de autocompletado rápido para facilitar la demostración de la rúbrica:

| Rol | Usuario | Contraseña | Alcance y Módulos Disponibles |
|---|---|---|---|
| **ADMINISTRADOR** | `admin` | `admin123` | Dashboard gerencial, Gestión total de Clientes (CRUD), Cuentas bancarias, Operaciones de ventanilla, 5 Reportes consolidados y Visor de auditoría Log4J en vivo. |
| **CAJERO** | `cajero1` | `cajero123` | Dashboard operativo, Apertura y consulta de Cuentas, Operaciones financieras de ventanilla (Depósitos, Retiros con validación de saldo, Transferencias) y Reportes operativos. |
| **CLIENTE** | `crivera` | `cliente123` | Portal de banca en línea personal, consulta de cuentas propias, saldos consolidados, historial personal de transacciones y transferencias electrónicas entre cuentas. |

---

## 🧪 Ejecución de Suites de Pruebas Automatizadas

El proyecto incluye suites completas de pruebas unitarias y de integración para cada fase:

```bash
# Compilar clases en bin/
javac -encoding UTF-8 -cp "lib/*:bin" -d bin $(find src -name "*.java" ! -name "GeneradorCapturas.java")
cp src/log4j2.xml bin/

# 1. Pruebas de Fase 3 (Autenticación, Roles, Banca Cliente y WAR) — 14 pruebas:
java -cp "bin:lib/*" banco.TestIntegracionFase3

# 2. Pruebas de Fase 2 (Transacciones ACID, Rollback, Reportes y Log4J) — 23 pruebas:
java -cp "bin:lib/*" banco.TestIntegracionFase2

# 3. Pruebas de Fase 1 (Conectividad JDBC y CRUD) — 4 pruebas:
java -cp "bin:lib/*" banco.TestIntegracion

# 4. (Opcional) Ejecutar la versión Desktop Swing de Fase 2:
java -cp "bin:lib/*" banco.Main
```

---

## 📂 Estructura del Proyecto

```
Experienciadeaprendizaje3/
├── build_war.sh                    # Script automatizado de compilación y empaquetado WAR
├── docker-compose.yml              # Configuración multicontenedor: MySQL 8.0 (3308) y Tomcat 9 (8080)
├── lib/
│   ├── mysql-connector-j-9.1.0.jar # Driver JDBC oficial de MySQL
│   ├── log4j-api-2.24.1.jar        # API oficial de Apache Log4j 2
│   ├── log4j-core-2.24.1.jar       # Motor de logging de Apache Log4j 2
│   ├── javax.servlet-api-4.0.1.jar # Especificación Servlet para compilación
│   └── jstl-1.2.jar                # Taglibs estándar para JSP
├── sql/
│   └── 01_esquema_banco.sql        # Script DDL/DML: Clientes, Cuentas, Transacciones, Usuarios
├── src/
│   ├── log4j2.xml                  # Configuración de bitácora física (logs/banco.log) y consola
│   └── banco/
│       ├── Main.java               # Punto de entrada de la aplicación Swing Desktop
│       ├── TestIntegracion.java    # Suite de pruebas de Fase 1
│       ├── TestIntegracionFase2.java # Suite de transacciones ACID y reportes de Fase 2
│       ├── TestIntegracionFase3.java # Suite de autenticación, roles y web de Fase 3
│       ├── modelo/                 # JavaBeans: Persona, Cliente, Cuenta, CuentaAhorro, CuentaCorriente, Transaccion, Usuario
│       ├── datos/                  # ConexionBD, ClienteDAO, CuentaDAO, TransaccionDAO, UsuarioDAO
│       ├── servicio/               # BancoServicio (Fachada de negocio desacoplada, ACID y roles)
│       ├── excepciones/            # BancoException, FondosInsuficientesException, AutenticacionException, etc.
│       ├── util/                   # Validador territorial, Formateador monetario/fechas
│       ├── vista/                  # Interfaz gráfica Swing Desktop (VentanaPrincipal)
│       └── controlador/            # Servlets MVC y Filtros Web:
│           ├── AuthFilter.java     # Filtro de seguridad y RBAC para rutas /app/*
│           ├── AuthServlet.java    # Controlador de Login y Logout
│           ├── DashboardServlet.java # Controlador del panel adaptable por rol
│           ├── OperacionesServlet.java # Controlador de depósitos, retiros y transferencias
│           ├── ClientesServlet.java # Controlador de clientes
│           ├── CuentasServlet.java # Controlador de cuentas
│           ├── ReportesServlet.java # Controlador de reportes gerenciales
│           └── LogsServlet.java    # Controlador del visor de bitácora Log4j
├── web/                            # Recursos de la Plataforma Web (JSP y Assets)
│   ├── index.jsp                   # Redirección inicial al servlet de autenticación
│   ├── css/
│   │   └── styles.css              # Estilos personalizados y paleta bancaria UDB
│   └── WEB-INF/
│       ├── web.xml                 # Descriptor de despliegue de la aplicación web
│       └── views/                  # Vistas protegidas por el patrón MVC
│           ├── layout/             # Plantillas modulares de Header y Footer
│           ├── login.jsp           # Pantalla de inicio de sesión con botones demo
│           ├── dashboard.jsp       # Panel interactivo según rol (Admin/Cajero/Cliente)
│           ├── operaciones.jsp     # Formulario de transacciones y tabla de movimientos
│           ├── clientes.jsp        # Módulo CRUD de clientes con modales
│           ├── cuentas.jsp         # Módulo de apertura y bloqueo de cuentas
│           ├── reportes.jsp        # 5 Reportes gerenciales y cuadre de totales
│           └── visor_logs.jsp      # Visor web de auditoría Log4j 2
└── README.md                       # Documentación técnica de inicio rápido
```

---

## 📋 Entregables de la Fase 3 en el Repositorio

| Entregable Solicitado | Ubicación / Estado |
|---|---|
| **Arquitectura Web MVC** | Controladores en `src/banco/controlador/`, vistas en `web/WEB-INF/views/`. |
| **Control de Acceso basado en Roles (RBAC)** | `AuthFilter.java` con validación para `ADMINISTRADOR`, `CAJERO` y `CLIENTE`. |
| **Reutilización de Capas POO** | Reutilización al 100% de `banco.modelo`, `banco.datos`, `banco.servicio` y `banco.excepciones`. |
| **Gestión de Sesión** | `HttpSession` con expiración automática, inicio/cierre seguro y redirección. |
| **Empaquetado y Despliegue en Tomcat** | Script `./build_war.sh` y despliegue contenedorizado en `docker-compose.yml`. |
| **Auditoría Web con Log4J 2** | `LogsServlet.java` y `visor_logs.jsp` con visualización en vivo de `logs/banco.log`. |
| **Suites de Pruebas Automatizadas** | 41 pruebas automatizadas aprobadas (Fase 1: 4, Fase 2: 23, Fase 3: 14) al 100%. |
