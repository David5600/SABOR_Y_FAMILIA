# SABOR & FAMILIA — Sistema web de restaurante

Java 21 · JSP · Servlets · JDBC · MySQL 8 · Apache Tomcat 9 · Eclipse.
Sin Maven, sin Gradle, sin frameworks. Todo lo que necesita la web (Bootstrap, iconos, fuentes y gráficos) **ya viene dentro del proyecto**: funciona aunque no tengas internet.

---

## 1. Qué necesitas instalado

| Programa | Versión | Nota |
|---|---|---|
| JDK | **21** | Eclipse debe usar este JDK |
| Eclipse | "IDE for Enterprise Java and Web Developers" | El que trae *Dynamic Web Project* |
| Apache Tomcat | **9.0.x** | Usa `javax.servlet` (no Tomcat 10/11) |
| MySQL Server | 8.x | Con MySQL Workbench es lo más fácil |

---

## 2. Puesta en marcha (6 pasos)

### Paso 1 — Crear la base de datos
1. Abre **MySQL Workbench** y conéctate a tu servidor local.
2. `File > Open SQL Script…` → elige `SABOR_Y_FAMILIA\sql\BD_SABOR_FAMILIA.sql`.
3. Pulsa el **rayo** (Execute). Al terminar verás la base `BD_SABOR_FAMILIA` con 19 tablas, 85 procedimientos y datos de prueba.

> Por consola (CMD) también sirve: `mysql -u root -p < sql\BD_SABOR_FAMILIA.sql`
> ⚠️ El script **borra y recrea** `BD_SABOR_FAMILIA` si ya existía. Si ya tienes datos propios, comenta la primera instrucción (`DROP DATABASE…`).

### Paso 2 — Importar el proyecto en Eclipse
1. `File > Import… > General > Existing Projects into Workspace`.
2. *Select root directory* → la carpeta `SABOR_Y_FAMILIA` (o *Select archive file* → el ZIP).
3. Marca el proyecto **SABOR_Y_FAMILIA** → `Finish`.

### Paso 3 — Java 21 y Tomcat 9
* **Java 21:** clic derecho en el proyecto → `Properties > Java Build Path > Libraries`. Debe decir `JRE System Library [JavaSE-21]`. Si no, `Edit… > Alternate JRE` y elige tu JDK 21.
* **Tomcat 9:** `Window > Preferences > Server > Runtime Environments > Add… > Apache Tomcat v9.0` y apunta a la carpeta donde descomprimiste Tomcat.
  Luego, en el proyecto: `Properties > Targeted Runtimes` → marca **Apache Tomcat v9.0**.
  (Si Eclipse muestra errores rojos de `javax.servlet`, es casi siempre porque falta este paso.)

### Paso 4 — El driver JDBC (mysql-connector-j-9.1.0.jar)
El JAR **ya está incluido** en `src\main\webapp\WEB-INF\lib\`, junto con `jstl-1.2.jar`. Eclipse lo reconoce solo (aparece en *Web App Libraries*) y Tomcat lo carga al ejecutar. **No tienes que hacer nada.**
Si prefieres usar tu propia copia del JAR: reemplaza el archivo dentro de esa carpeta y pulsa `F5` sobre el proyecto.

### Paso 5 — Tus credenciales de MySQL (el único archivo que editas)
Abre `src/main/java/util/Conexion.java` y cambia **solo estas tres líneas**:

```java
private static final String USUARIO = "root";
private static final String CLAVE = "TU_CLAVE_DE_MYSQL";
private static final String BASE_DE_DATOS = "BD_SABOR_FAMILIA";
```
Para comprobar: clic derecho en `src/main/java/test/TestConexion.java` → `Run As > Java Application`. Debe decir **OK: conexión exitosa con MySQL.**

### Paso 6 — Ejecutar
Clic derecho en el proyecto → `Run As > Run on Server > Apache Tomcat v9.0 > Finish`.
Abre: **http://localhost:8080/SABOR_Y_FAMILIA/**

---

## 3. Cuentas de prueba

| Tipo | Correo | Contraseña | Entra a |
|---|---|---|---|
| Administrador | `admin@saborfamilia.pe` | `Admin123*` | `/admin/dashboard` |
| Trabajador | `trabajador@saborfamilia.pe` | `Trabajador123*` | `/trabajador/pedidos` |
| Usuario (cliente) | `cliente@saborfamilia.pe` | `Cliente123*` | `/inicio`, `/cliente/pedidos` |

Cupones de ejemplo: `BIENVENIDO10` (10 %, desde S/ 40), `FAMILIA15` (S/ 15, desde S/ 100), `VERANO15` (15 %, desde S/ 60).
La pantalla de login muestra un recuadro con estas cuentas: **bórralo de `login.jsp` antes de publicar el sitio.**

---

## 4. Lo que incluye

* **Sitio público:** inicio con carrusel y destacados, nosotros, carta con buscador en vivo, filtros por categoría/precio y orden, ventana de detalle con carrusel de fotos, promociones, contacto, registro, login y recuperación de contraseña.
* **Cliente:** carrito, confirmación con **delivery / recojo en local / atención en mesa** (cada uno con su propio formulario), pago **simulado** (efectivo, tarjeta, Yape, Plin), cupones, seguimiento del pedido, historial, comprobante imprimible, edición de datos y cambio de contraseña.
* **Trabajador:** pedidos *por atender / en curso / finalizados*, detalle completo (cliente, dirección, mesa, hora de recojo, pago), avance de estado, actualización automática cada 45 s.
* **Administrador:** dashboard con gráficos y alertas de stock; CRUD de clientes, trabajadores, categorías, platos (con foto principal y galería), mesas, zonas de delivery, promociones; gestión de pedidos y pagos; inventario con historial de movimientos; reportes con exportación CSV; configuración general y bandeja de mensajes de contacto.
* **Estados del pedido:** Pendiente → Confirmado → En preparación → Listo → (En camino, solo delivery) → Entregado, y Cancelado. El flujo lo controla `util/enums/EstadoPedido.java`.

---

## 5. Tus fotografías reales
Las imágenes actuales son **provisionales** (SVG con el nombre del plato). Dos formas de cambiarlas:

1. **Desde el panel (recomendado):** Administrador → Platos → ✏️ Editar → *Fotografía principal* (y *Galería* para más fotos). Acepta JPG, PNG o WEBP de hasta 3 MB. Se guardan en `C:\Users\TU_USUARIO\SABOR_FAMILIA_uploads` (fuera de Tomcat, no se pierden al limpiar el servidor). La carpeta se puede cambiar con `-Dsf.uploads=RUTA`.
2. **Copiando archivos:** pon tu foto en `src/main/webapp/img/platos/<categoría>/` y, en la edición del plato, abre *Opciones avanzadas* y escribe su ruta (`img/platos/...`).

Detalle de carpetas y medidas sugeridas: `src/main/webapp/img/LEEME-IMAGENES.txt`.

---

## 6. Estructura

```
SABOR_Y_FAMILIA/
├─ sql/BD_SABOR_FAMILIA.sql         script completo (tablas, procedimientos, datos)
├─ docs/ARQUITECTURA.md             decisiones de diseño y seguridad
├─ src/main/java/
│  ├─ dao/         DAOFactory, MysqlDAOFactory
│  ├─ interfaces/  una interfaz por módulo (UsuarioInterface, PedidoInterface…)
│  ├─ modelo/      implementaciones JDBC (llaman procedimientos almacenados)
│  ├─ entidad/     clases de datos (Usuario, Producto, Pedido, Carrito…)
│  ├─ servlet/     controladores (+ admin/, cliente/, trabajador/)
│  ├─ filtro/      codificación y cabeceras, CSRF, control de acceso por rol
│  ├─ listeners/   arranque (configuración) y contador de sesiones
│  ├─ tags/        etiquetas y funciones EL (<sf:precio>, <sf:estado>, ${sf:fecha(x)})
│  ├─ util/        Conexion, Seguridad, Validador, SesionProject, enums…
│  └─ test/        TestConexion, TestModelos, GeneradorHash
└─ src/main/webapp/
   ├─ WEB-INF/ web.xml, sf.tld, lib/ (JDBC, JSTL), fragmentos/, vistas/ (todas las JSP)
   ├─ css/ js/ fonts/ img/          recursos estáticos (todo incluido)
   └─ index.jsp
```
Las JSP viven en `WEB-INF/vistas`: nadie puede abrirlas escribiendo su dirección; siempre pasan por un servlet.

---

## 7. Problemas frecuentes

| Síntoma | Causa / solución |
|---|---|
| Pantalla "Algo salió mal" y en consola `Access denied` | Usuario o clave incorrectos en `util/Conexion.java` |
| `Unknown database 'bd_sabor_familia'` | Falta ejecutar el script SQL (Paso 1) |
| `No se encontró el driver de MySQL` | El JAR debe estar en `WEB-INF/lib` (ya viene incluido) |
| Errores rojos en `javax.servlet…` | Falta marcar Tomcat 9 en *Targeted Runtimes* (Paso 3) |
| Error 404 al abrir la web | Usa la URL con el nombre del proyecto: `/SABOR_Y_FAMILIA/` |
| Puerto 8080 ocupado | Cambia el puerto en la vista *Servers* de Eclipse (doble clic en el servidor) |
| "Tu sesión expiró o el formulario no es válido" (403) | La página estuvo abierta mucho tiempo; recárgala y reintenta |
| Tildes raras en MySQL Workbench | Es solo visualización; la base usa `utf8mb4` |

---

## 8. Notas para publicarlo de verdad
* Los pagos son **simulados** (no hay pasarela ni banco; no se guardan datos de tarjeta).
* La recuperación de contraseña muestra el enlace en pantalla porque el proyecto no envía correos. En producción se enviaría por correo y la pantalla diría siempre lo mismo.
* Antes de publicar: quitar el recuadro de cuentas de prueba, cambiar las contraseñas de las cuentas semilla, usar HTTPS (y marcar la cookie de sesión como `secure` en `web.xml`) y usar un pool de conexiones.
