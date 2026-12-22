# SABOR & FAMILIA

**Sistema web de restaurante: carta en línea, pedidos, delivery, mesas, inventario y panel de administración.**

![Java](https://img.shields.io/badge/Java-21-orange)
![JSP](https://img.shields.io/badge/JSP%20%2B%20Servlets-Tomcat%209-blue)
![MySQL](https://img.shields.io/badge/MySQL-8.x-4479A1)
![Build](https://img.shields.io/badge/build-Eclipse%20Dynamic%20Web%20Project-lightgrey)

---

## Descripción general

**Sabor & Familia** es una aplicación web completa para gestionar un restaurante peruano: desde la página pública donde el cliente explora la carta y hace un pedido, hasta los paneles de **trabajador** (atención de pedidos) y **administrador** (platos, promociones, mesas, zonas de delivery, inventario, pagos, reportes y configuración).

Está desarrollada en **Java 21** con **JSP, Servlets, JDBC y MySQL 8**, y se ejecuta sobre **Apache Tomcat 9**. Es un *Dynamic Web Project* de Eclipse **sin Maven ni Gradle**; los JAR necesarios (`mysql-connector-j-9.1.0.jar` y `jstl-1.2.jar`) ya vienen en `src/main/webapp/WEB-INF/lib/`. Todos los recursos del frontend (Bootstrap 5, Bootstrap Icons, Chart.js, fuentes e imágenes) están incluidos en el proyecto, por lo que la web **funciona sin conexión a Internet**.

---

## Objetivo del proyecto

Ofrecer una solución académica y funcional que digitalice la operación de un restaurante:

- Permitir que los clientes consulten la carta, usen cupones y realicen pedidos con **delivery**, **recojo en local** o **atención en mesa**.
- Dar al personal de atención una bandeja para gestionar el ciclo de vida de cada pedido.
- Centralizar en un panel administrativo la gestión de la carta, el inventario, los pagos, los reportes y la configuración del negocio.
- Aplicar buenas prácticas de seguridad (contraseñas con PBKDF2, protección CSRF, control de acceso por rol, consultas solo mediante procedimientos almacenados).

---

## Características principales

### Sitio público
- Página de inicio con carrusel y platos destacados.
- Secciones *Nosotros*, *Promociones* y *Contacto* (guarda mensajes para el administrador).
- Carta con buscador en vivo, filtros por categoría y precio, y ordenamiento.
- Ventana de detalle del plato con carrusel de fotos.
- Registro de clientes, inicio de sesión y recuperación de contraseña.

### Cliente
- Carrito de compras y confirmación del pedido con tres modalidades: **delivery**, **recojo en local** y **atención en mesa**, cada una con su formulario.
- Pago **simulado** (efectivo, tarjeta, Yape, Plin); no hay pasarela real ni se guardan datos de tarjeta.
- Cupones de descuento, seguimiento del estado del pedido, historial, comprobante imprimible.
- Edición de datos personales y cambio de contraseña.

### Trabajador
- Pedidos organizados en *por atender*, *en curso* y *finalizados*.
- Detalle completo del pedido: cliente, dirección, mesa, hora de recojo y pago.
- Avance del estado del pedido y actualización automática de la bandeja cada 45 segundos.

### Administrador
- Dashboard con gráficos y alertas de stock.
- CRUD de clientes, trabajadores, categorías, platos (foto principal y galería), mesas, zonas de delivery y promociones.
- Gestión de pedidos y pagos.
- Inventario con historial de movimientos.
- Reportes con exportación a CSV.
- Configuración general del negocio y bandeja de mensajes de contacto.

### Seguridad
- Contraseñas con **PBKDF2-SHA256** (120 000 iteraciones y sal aleatoria por cuenta).
- Acceso a datos únicamente mediante **procedimientos almacenados** con parámetros enlazados.
- Protección **CSRF** en todas las peticiones POST.
- Control de acceso por rol (`/admin/*`, `/trabajador/*`, `/cliente/*`, `/cuenta/*`) con revalidación periódica contra la base de datos.
- Bloqueo temporal tras 5 intentos fallidos de inicio de sesión.
- Política CSP sin scripts en línea, escape de salida en las vistas y sesión renovada al iniciar sesión.

---

## Tecnologías utilizadas

| Capa | Tecnología |
|---|---|
| Lenguaje | Java 21 |
| Web | JSP, JSTL 1.2, Servlets (`javax.servlet`), taglib propia `sf` |
| Persistencia | JDBC + `mysql-connector-j-9.1.0.jar`, procedimientos almacenados |
| Base de datos | MySQL 8.x (`utf8mb4`) |
| Servidor de aplicaciones | Apache Tomcat 9.0.x |
| IDE / build | Eclipse *IDE for Enterprise Java and Web Developers* (Dynamic Web Project, sin Maven/Gradle) |
| Frontend | HTML5, CSS3, JavaScript, Bootstrap 5.3.3, Bootstrap Icons 1.11.3, Chart.js (todo local) |
| Tipografías | Playfair Display y Poppins (archivos `.woff2` locales) |

> **Importante:** el proyecto usa `javax.servlet`, por lo que debe ejecutarse en **Tomcat 9.0.x**. No es compatible con Tomcat 10/11 sin migrar los imports a `jakarta.*`.

---

## Requisitos previos

| Programa | Versión | Para qué se usa |
|---|---|---|
| **JDK** | **21** (LTS) | Compilar y ejecutar el proyecto; Eclipse debe usar este JDK |
| **Eclipse IDE** | *IDE for Enterprise Java and Web Developers* | Editar, compilar y publicar el *Dynamic Web Project* |
| **Apache Tomcat** | **9.0.x** | Contenedor de servlets configurado como runtime en Eclipse |
| **MySQL Server** | **8.x** | Base de datos `BD_SABOR_FAMILIA` (`utf8mb4`) |
| MySQL Workbench (opcional) | 8.x | Ejecutar el script SQL y administrar la base de datos con interfaz gráfica |

> **Tomcat 9 obligatorio:** el proyecto usa `javax.servlet`, por lo que no funciona en Tomcat 10/11 sin migrar los imports a `jakarta.*`.
>
> **Sin Maven ni Gradle:** los JAR necesarios (`mysql-connector-j-9.1.0.jar` y `jstl-1.2.jar`) y todos los recursos del frontend ya están incluidos en el proyecto.

---

## Instalación y configuración

Sigue los pasos en orden. Al terminar tendrás la base de datos creada, el proyecto importado en Eclipse y publicado en Tomcat con tu propia configuración local de MySQL.

### 1. Crear la base de datos

1. Abre **MySQL Workbench** y conéctate a tu servidor local.
2. `File > Open SQL Script…` y elige `sql/BD_SABOR_FAMILIA.sql`.
3. Ejecuta el script (botón del rayo). Se creará la base `BD_SABOR_FAMILIA` con **19 tablas**, **85 procedimientos almacenados** y datos de prueba.

Por consola también funciona (si `mysql` está en el `PATH`):

```bat
mysql -u root -p < sql\BD_SABOR_FAMILIA.sql
```

> ⚠️ El script **borra y recrea** `BD_SABOR_FAMILIA` si ya existe. Si tienes datos propios, comenta la línea `DROP DATABASE IF EXISTS BD_SABOR_FAMILIA;` antes de ejecutarlo.

### 2. Importar el proyecto en Eclipse

1. `File > Import… > General > Existing Projects into Workspace`.
2. En *Select root directory*, elige la carpeta `SABOR_Y_FAMILIA` (la que contiene `.project`; también puedes usar *Select archive file* si tienes un ZIP).
3. Marca el proyecto **SABOR_Y_FAMILIA** y pulsa `Finish`.
4. Si aparecen errores en el proyecto, completa los pasos 3 y 5.

### 3. Configurar Java 21 y Apache Tomcat 9

- **JDK 21:** `Window > Preferences > Java > Installed JREs > Add… > Standard VM` y selecciona la carpeta de tu JDK 21. Luego, en el proyecto: `Properties > Java Build Path > Libraries`; debe figurar `JRE System Library [JavaSE-21]`.
- **Tomcat 9:** `Window > Preferences > Server > Runtime Environments > Add… > Apache Tomcat v9.0` y apunta a la carpeta de Tomcat 9.0.x.
- En el proyecto: `Properties > Targeted Runtimes` → marca **Apache Tomcat v9.0** → `Apply and Close`.
- El proyecto ya trae las facetas Java 21 y Dynamic Web Module 4.0 en `.settings/`.

### 4. Driver JDBC y JSTL

No requiere acción manual: `mysql-connector-j-9.1.0.jar` y `jstl-1.2.jar` ya están en `src/main/webapp/WEB-INF/lib/` y Eclipse los reconoce como *Web App Libraries*. Tomcat los carga automáticamente al publicar la aplicación.

### 5. Crear y configurar `database.properties`

Las credenciales **no** se guardan en el código. El repositorio incluye la plantilla `src/main/resources/database.properties.example` (sin credenciales reales); tu archivo local es `src/main/resources/database.properties` y está excluido en `.gitignore`.

**Opción A — desde Eclipse (recomendada):**

1. En **Project Explorer**, expande `src/main/resources`.
2. Clic derecho en `database.properties.example` → `Copy` (o `Ctrl+C`).
3. Clic derecho en la carpeta `src/main/resources` → `Paste` (o `Ctrl+V`).
4. Renombra la copia como `database.properties` (clic derecho → `Rename…` o `F2`).
5. Ábrelo y escribe tus propios datos:

```properties
usuario=TU_USUARIO_MYSQL
clave=TU_CLAVE_MYSQL
nombre=BD_SABOR_FAMILIA
servidor=localhost
puerto=3306
```

6. Guarda con `Ctrl+S`.

**Opción B — si lo creas fuera de Eclipse** (Explorador de Windows o terminal): copia `database.properties.example` como `database.properties` en `src/main/resources/` y edítalo con tu editor. Después, en Eclipse, selecciona el proyecto **`SABOR_Y_FAMILIA`** en Project Explorer y pulsa **`F5`** (o clic derecho → `Refresh`). Así Eclipse descubre el archivo nuevo y lo copia a `build/classes`.

**Significado de cada propiedad:**

| Propiedad | Obligatoria | Descripción |
|---|---|---|
| `usuario` | Sí | Tu usuario de MySQL (por ejemplo, `root` o un usuario propio de la aplicación) |
| `clave` | Sí | La contraseña de ese usuario |
| `nombre` | No | Nombre de la base; por defecto `BD_SABOR_FAMILIA` |
| `servidor` | No | Host de MySQL; por defecto `localhost` |
| `puerto` | No | Puerto de MySQL; por defecto `3306` |

> **Usa tus propias credenciales:** no reutilices las de otra persona ni escribas contraseñas reales en `database.properties.example`, en el README o en el código. Si quieres un usuario exclusivo para la aplicación, puedes crearlo en MySQL (con permisos sobre `BD_SABOR_FAMILIA`):
>
> ```sql
> CREATE USER 'sabor_app'@'localhost' IDENTIFIED BY 'TU_CLAVE_SEGURA';
> GRANT SELECT, INSERT, UPDATE, DELETE, EXECUTE ON BD_SABOR_FAMILIA.* TO 'sabor_app'@'localhost';
> FLUSH PRIVILEGES;
> ```
>
> Luego usa `usuario=sabor_app` y `clave=TU_CLAVE_SEGURA` en tu `database.properties`.

**Cómo llega el archivo a Tomcat:** Eclipse compila `src/main/resources` y copia `database.properties` a `build/classes/database.properties`; al ejecutar **Run on Server**, WTP lo publica automáticamente en `WEB-INF/classes/database.properties` del servidor. Por eso el mismo archivo funciona en las pruebas (`Run As > Java Application`) y en la web desplegada (`Run on Server` o WAR). No edites las copias de `build/` ni las del servidor: edita siempre `src/main/resources/database.properties` y vuelve a publicar.

> **Si acabas de crear el archivo y la app dice que no lo encuentra:** selecciona el proyecto en Project Explorer, pulsa **`F5`** y ejecuta de nuevo **Run on Server sobre el proyecto**. Si aún no aparece, haz `Project > Clean…` sobre `SABOR_Y_FAMILIA`.
>
> **Seguridad:** `database.properties` está ignorado por Git (`.gitignore`); nunca lo añadas con `git add -f`. La plantilla `.example` sí se versiona y debe contener solo marcadores de posición.
>
> **Otras formas de configurar:** `-Dsf.db.archivo=RUTA` usa un `database.properties` ubicado fuera del proyecto o del WAR; `-Dsf.db.usuario`, `-Dsf.db.clave`, `-Dsf.db.nombre`, `-Dsf.db.servidor` y `-Dsf.db.puerto` sobrescriben los valores del archivo sin recompilar (pensadas para pruebas automatizadas).

### 6. Comprobar la conexión

Con el proyecto compilado y `database.properties` guardado, haz clic derecho en `src/main/java/test/TestConexion.java` → `Run As > Java Application`. Debe mostrar:

```
OK: conexion exitosa con MySQL.
```

Si aparece un error, revisa la tabla de [Problemas frecuentes](#problemas-frecuentes).

### 7. Ejecutar la aplicación con Run on Server

1. Comprueba que el servicio **MySQL** esté iniciado y que `TestConexion` funcione.
2. En **Project Explorer**, haz clic derecho sobre el **proyecto `SABOR_Y_FAMILIA`** (no sobre un archivo de `Servers`, `build` o `WEB-INF/classes`) → `Run As > Run on Server`.
3. Selecciona `Apache Tomcat v9.0` (o tu servidor Tomcat 9 configurado) → `Finish`.
4. Eclipse arranca Tomcat, compila y publica el proyecto automáticamente.
5. Abre en el navegador: **http://localhost:8080/SABOR_Y_FAMILIA/**

La página inicial redirige a `http://localhost:8080/SABOR_Y_FAMILIA/inicio`.

> **URL correcta:** la aplicación está publicada en el contexto `/SABOR_Y_FAMILIA`, no en la raíz de Tomcat. `http://localhost:8080/` devuelve **404** de Tomcat (es lo esperado).
>
> **No ejecutes `Conexion.java` desde el servidor:** el archivo desplegado en `.../WEB-INF/classes/util/Conexion.java` está dentro de `WEB-INF`, que Tomcat protege; abrirlo por URL da 404. Ejecuta siempre **Run on Server sobre el proyecto**.
>
> Si el puerto 8080 está ocupado, detén el otro proceso o cambia el puerto en la vista *Servers* (doble clic en el servidor) y usa la URL con el puerto nuevo.

---

## Comandos para ejecutar el proyecto

| Acción | Cómo ejecutarlo |
|---|---|
| Levantar la aplicación | Clic derecho en el proyecto `SABOR_Y_FAMILIA` → `Run As > Run on Server > Apache Tomcat v9.0 > Finish` |
| Abrir la web | `http://localhost:8080/SABOR_Y_FAMILIA/` (redirige a `/inicio`) |
| Probar la conexión a MySQL | `Run As > Java Application` sobre `src/main/java/test/TestConexion.java` |
| Prueba de humo de la capa de datos | `Run As > Java Application` sobre `src/main/java/test/TestModelos.java` (31 comprobaciones; usar sobre una base recién creada, ya que registra pedidos de prueba) |
| Generar un hash PBKDF2 | `Run As > Java Application` sobre `src/main/java/test/GeneradorHash.java` |
| Crear la base desde consola | `mysql -u root -p < sql\BD_SABOR_FAMILIA.sql` |
| Crear la configuración local de la BD | Copiar `src/main/resources/database.properties.example` como `src/main/resources/database.properties` y completar tus datos |
| Refrescar archivos creados fuera de Eclipse | Seleccionar el proyecto en Project Explorer y pulsar `F5` (o clic derecho → `Refresh`) |

**Opciones de configuración por propiedades de la JVM** (`VM arguments` en la configuración de ejecución):

- `-Dsf.uploads=RUTA` → cambia la carpeta donde se guardan las fotos subidas desde el panel (por defecto `<carpeta del usuario>/SABOR_FAMILIA_uploads`).
- `-Dsf.db.archivo=RUTA` → usa un `database.properties` ubicado en otra ruta (por ejemplo, fuera del proyecto o del WAR).
- `-Dsf.db.usuario`, `-Dsf.db.clave`, `-Dsf.db.nombre`, `-Dsf.db.servidor`, `-Dsf.db.puerto` → sobrescriben los valores de `database.properties` sin recompilar (pensadas para pruebas automatizadas).

---

## Cuentas de prueba

| Tipo | Correo | Contraseña | Entra a |
|---|---|---|---|
| Administrador | `admin@saborfamilia.pe` | `Admin123*` | `/admin/dashboard` |
| Trabajador | `trabajador@saborfamilia.pe` | `Trabajador123*` | `/trabajador/pedidos` |
| Usuario (cliente) | `cliente@saborfamilia.pe` | `Cliente123*` | `/inicio`, `/cliente/pedidos` |

**Cupones de ejemplo:** `BIENVENIDO10` (10 %, desde S/ 40), `FAMILIA15` (S/ 15, desde S/ 100), `VERANO15` (15 %, desde S/ 60).

> Son cuentas y datos **de demostración** definidos en el script SQL (contraseñas guardadas con hash PBKDF2). La pantalla de login muestra un recuadro con ellas; elimínalo de `login.jsp` antes de publicar el sitio en producción.

**Estados del pedido:** `Pendiente → Confirmado → En preparación → Listo → (En camino, solo delivery) → Entregado`, y `Cancelado`. El flujo lo controla `util/enums/EstadoPedido.java`.

---

## Estructura principal de carpetas

```text
SABOR_Y_FAMILIA/
├─ README.md                          Este archivo
├─ LEEME.md                           Guía rápida de puesta en marcha y problemas frecuentes
├─ .gitignore
├─ .project / .classpath / .settings/ Configuración del proyecto Eclipse (Java 21, Tomcat 9)
├─ sql/
│  └─ BD_SABOR_FAMILIA.sql            Script completo: tablas, procedimientos y datos de prueba
├─ docs/
│  └─ ARQUITECTURA.md                 Decisiones de diseño y seguridad
├─ build/classes/                     Salida de compilación de Eclipse (no se versiona)
└─ src/main/
   ├─ java/
   │  ├─ dao/                         DAOFactory, MysqlDAOFactory
   │  ├─ interfaces/                  Una interfaz por módulo (UsuarioInterface, PedidoInterface…)
   │  ├─ modelo/                      Implementaciones JDBC que llaman a procedimientos almacenados
   │  ├─ entidad/                     Clases de datos (Usuario, Producto, Pedido, Carrito…)
   │  ├─ servlet/                     Controladores (+ admin/, cliente/, trabajador/)
   │  ├─ filtro/                      Codificación/cabeceras, CSRF y control de acceso por rol
   │  ├─ listeners/                   Arranque (configuración) y contador de sesiones
   │  ├─ tags/                        Etiquetas y funciones EL (<sf:precio>, <sf:estado>, ${sf:fecha(x)})
   │  ├─ util/                        Conexion, Seguridad, Validador, SesionProject, enums…
   │  └─ test/                        TestConexion, TestModelos, GeneradorHash
   ├─ resources/
   │  ├─ database.properties.example  Plantilla versionada (sin credenciales reales)
   │  ├─ database.properties          Configuración local con tus credenciales (ignorado por Git)
   │  └─ LEEME.txt                    Nota de la carpeta
   └─ webapp/
      ├─ index.jsp                    Redirige a /inicio
      ├─ css/, js/, fonts/, img/      Recursos estáticos locales (incluye vendor/ y fotos)
      ├─ META-INF/MANIFEST.MF
      └─ WEB-INF/
         ├─ web.xml, sf.tld           Configuración web y taglib propia
         ├─ lib/                      mysql-connector-j-9.1.0.jar, jstl-1.2.jar
         ├─ fragmentos/               Cabeceras, pies, alertas y tarjetas reutilizables (.jspf)
         └─ vistas/                   Todas las JSP (público, cliente, trabajador, admin, cuenta)
```

`database.properties` no se versiona: cada persona crea el suyo a partir de `database.properties.example`. Las JSP viven en `WEB-INF/vistas`: no se puede acceder a ellas escribiendo su dirección; siempre pasan por un servlet.

### Rutas principales

| Zona | Rutas |
|---|---|
| Público | `/inicio`, `/menu`, `/nosotros`, `/promociones`, `/contacto`, `/carrito`, `/login`, `/registro`, `/recuperar`, `/logout` |
| Cliente | `/cliente/checkout`, `/cliente/pedidos`, `/cuenta/perfil` |
| Trabajador | `/trabajador/pedidos` |
| Administrador | `/admin/dashboard`, `/admin/usuarios`, `/admin/trabajadores`, `/admin/categorias`, `/admin/platos`, `/admin/mesas`, `/admin/delivery`, `/admin/promociones`, `/admin/pedidos`, `/admin/pagos`, `/admin/inventario`, `/admin/reportes`, `/admin/configuracion` |

---

## Base de datos

- Motor: **MySQL 8.x**, base `BD_SABOR_FAMILIA`, codificación `utf8mb4`.
- **19 tablas:** `roles`, `usuarios`, `trabajadores`, `tokens_recuperacion`, `categorias`, `productos`, `producto_imagenes`, `inventario`, `movimientos_inventario`, `mesas`, `zonas_delivery`, `promociones`, `pedidos`, `detalle_pedido`, `historial_estados`, `pagos`, `delivery`, `configuracion`, `mensajes_contacto`.
- **85 procedimientos almacenados** que concentran las reglas de negocio (stock, mesa libre, cupón vigente, precio real, transiciones de estado, etc.).
- Un pedido se registra como **transacción**: `sp_crear_pedido → sp_agregar_detalle_pedido → sp_registrar_delivery → sp_recalcular_total → sp_aplicar_cupon → sp_registrar_pago → commit` (con `rollback` ante cualquier fallo).
- Incluye datos de prueba: 9 categorías, platos con imágenes, mesas, zonas de delivery, promociones, cupones y cuentas demo.

---

## Pruebas incluidas

- **`test.TestConexion`**: verifica la conexión con MySQL.
- **`test.TestModelos`**: 31 comprobaciones de la capa de datos (login, carta, pedido completo con cupón, flujo de estados, mesa ocupada, cancelación que devuelve stock, reportes). Requiere la base recién creada con el script, porque inserta pedidos de prueba.
- **`test.GeneradorHash`**: utilidad para generar hashes PBKDF2.
- El proyecto fue verificado además ejecutándose sobre Tomcat 9 con MySQL 8 (pantallas de los tres tipos de cuenta, permisos, CSRF, subida de archivos y recuperación de contraseña).

---

## Imágenes y recursos

- Las fotografías de platos, categorías, banners y promociones provienen de **Wikimedia Commons** con licencias libres (CC BY, CC BY-SA, CC0 o dominio público). La atribución completa por archivo está en `src/main/webapp/img/CREDITOS-IMAGENES.txt`.
- Bootstrap 5.3.3 y Bootstrap Icons 1.11.3 se distribuyen bajo licencia MIT (ver `LICENSE-bootstrap.txt`); Chart.js también bajo licencia MIT (ver `LICENSE-chartjs.txt`).
- Las fotos subidas desde el panel de administración se guardan **fuera de Tomcat**, en `<carpeta del usuario>/SABOR_FAMILIA_uploads` (configurable con `-Dsf.uploads=RUTA`), y no se pierden al limpiar o reiniciar el servidor. Acepta JPG, PNG o WEBP de hasta 3 MB.
- Detalles de carpetas y medidas sugeridas: `src/main/webapp/img/LEEME-IMAGENES.txt`.

---

## Información adicional y notas para producción

- **Pagos simulados:** no existe pasarela de pago ni banco; no se solicitan ni almacenan datos de tarjeta.
- **Recuperación de contraseña:** el proyecto no envía correos, por lo que muestra el enlace de recuperación en pantalla. En producción se enviaría por correo.
- **Antes de publicar el sitio:** elimina el recuadro de cuentas de prueba de `login.jsp`, cambia las contraseñas de las cuentas semilla, usa HTTPS (y marca la cookie de sesión como `secure` en `web.xml`) y considera un pool de conexiones.
- **Credenciales:** `Conexion.java` no contiene usuarios ni contraseñas; se leen de `src/main/resources/database.properties` (o de la ruta indicada en `-Dsf.db.archivo`), que está excluido en `.gitignore`. La plantilla versionada es `src/main/resources/database.properties.example`, con marcadores de posición. En producción, usa un usuario de MySQL con permisos mínimos sobre `BD_SABOR_FAMILIA` y guarda `database.properties` fuera del proyecto o del WAR. El archivo `.gitignore` excluye además `build/`, artefactos compilados, archivos de IDE, `.env`, certificados, claves y carpetas de subidas.
- **Despliegue:** el proyecto está pensado para un contenedor de servlets **Tomcat 9 + MySQL 8**. Plataformas serverless orientadas a JavaScript/Next.js (como Vercel) **no ejecutan JSP/Tomcat de forma nativa**; para publicar la web en internet se necesita un hosting que soporte Java EE/Tomcat 9 y una base MySQL accesible, o bien una migración previa de la capa web.
- **Documentación adicional:**
  - [`LEEME.md`](LEEME.md) — guía rápida de instalación y solución de problemas frecuentes.
  - [`docs/ARQUITECTURA.md`](docs/ARQUITECTURA.md) — capas, transacciones, seguridad y mejoras de diseño.
  - [`sql/BD_SABOR_FAMILIA.sql`](sql/BD_SABOR_FAMILIA.sql) — esquema completo y datos iniciales.

---

## Problemas frecuentes

| Síntoma | Causa / solución |
|---|---|
| En consola: `No se encontro database.properties en el classpath.` o `Falta configurar el usuario y la clave de MySQL.` | El archivo no llegó al classpath. Verifica que exista `src/main/resources/database.properties` con `usuario` y `clave`; selecciona el proyecto en Project Explorer y pulsa **`F5`**; después ejecuta **Run on Server sobre el proyecto**. Si sigue igual, `Project > Clean…` sobre `SABOR_Y_FAMILIA` y vuelve a publicar. |
| Pantalla «Algo salió mal» (500) | Mira la consola de Tomcat en Eclipse: suele ser `database.properties` ausente (fila anterior), `Access denied` por usuario/clave incorrectos o `Unknown database` por no haber ejecutado el script SQL. |
| `Access denied for user …` en consola | Usuario o clave incorrectos en `database.properties`; corrige el archivo, guárdalo y republica. |
| `Unknown database 'bd_sabor_familia'` | Falta ejecutar el script `sql/BD_SABOR_FAMILIA.sql` (paso 1). |
| `No se encontró el driver de MySQL` | El JAR debe estar en `src/main/webapp/WEB-INF/lib` (ya viene incluido); refresca el proyecto con `F5`. |
| Errores rojos en `javax.servlet…` | Falta marcar Tomcat 9 en `Properties > Targeted Runtimes` (paso 3). |
| Error 404 al abrir `http://localhost:8080/` | Es la raíz de Tomcat, sin contexto. Usa **`http://localhost:8080/SABOR_Y_FAMILIA/`**. |
| Error 404 al abrir `/SABOR_Y_FAMILIA/WEB-INF/classes/util/Conexion.java` | Es normal: `WEB-INF` está protegido por Tomcat. No ejecutes archivos desplegados; usa **Run on Server sobre el proyecto**. |
| Puerto 8080 ocupado | Detén el proceso que lo usa o cambia el puerto en la vista *Servers* de Eclipse (doble clic en el servidor). |
| «Tu sesión expiró o el formulario no es válido» (403) | La página estuvo abierta mucho tiempo; recárgala y reintenta. |
| Tildes raras en MySQL Workbench | Es solo visualización; la base usa `utf8mb4`. |
