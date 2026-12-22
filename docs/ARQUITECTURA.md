# Arquitectura de SABOR & FAMILIA

## Capas y responsabilidades
```
JSP (vista) ← forward ← Servlet (controlador) → Interface → Modelo (JDBC) → Procedimiento almacenado → MySQL
```
* **Servlet:** lee y valida parámetros, decide qué mostrar o a dónde redirigir. No contiene SQL ni reglas de negocio.
* **Modelo:** único lugar con JDBC. Cada método llama a un procedimiento almacenado con `CallableStatement` y parámetros enlazados (nunca concatena texto en SQL).
* **Procedimiento almacenado:** reglas que deben cumplirse siempre (stock, mesa libre, cupón vigente, precio real, no tocar pedidos finalizados…).
* **Reglas del flujo de estados:** una sola fuente, `util/enums/EstadoPedido.java` (la usan servlets, modelo y JSP).
* **Fábrica:** `DAOFactory.getDaoFactory(DAOFactory.MYSQL)` entrega implementaciones de las interfaces; cambiar de motor solo exige otra fábrica.

## Un pedido es una transacción
`PedidoModel.registrar` abre una conexión sin autocommit y llama, en orden: `sp_crear_pedido` → `sp_agregar_detalle_pedido` (una por plato) → `sp_registrar_delivery` → `sp_recalcular_total` → `sp_aplicar_cupon` → `sp_registrar_pago` → `commit`. Si algo falla (sin stock, mesa ocupada, cupón vencido) se hace `rollback` y no queda nada a medias. Los precios los lee la base de datos; lo que mande el navegador no cuenta.

## Configuración de la base de datos
* Las credenciales viven fuera del código, en `src/main/resources/database.properties` (ignorado por Git). La plantilla versionada es `src/main/resources/database.properties.example`; no contiene credenciales reales y nunca debe rellenarse con ellas.
* `util.Conexion` resuelve la configuración en este orden: 1) archivo indicado por `-Dsf.db.archivo=RUTA`; 2) recurso del classpath `/database.properties`. Cada valor puede sobrescribirse con `-Dsf.db.usuario`, `-Dsf.db.clave`, `-Dsf.db.nombre`, `-Dsf.db.servidor` y `-Dsf.db.puerto` (pensado para pruebas automatizadas). Los valores por defecto no sensibles son `localhost`, `3306` y `BD_SABOR_FAMILIA`.
* Si faltan `usuario` o `clave`, `Conexion` lanza `DAOException` con un mensaje de ayuda (sin imprimir valores) y la aplicación muestra la página de error amigable con código 500.
* Flujo de publicación en Eclipse: `src/main/resources/database.properties` → el builder lo copia a `build/classes/database.properties` → WTP lo publica en `WEB-INF/classes/database.properties` del servidor. Por eso el archivo debe estar dentro del proyecto (si se crea fuera de Eclipse, hay que refrescar el proyecto con `F5`) y el servidor se inicia con **Run on Server sobre el proyecto**, no sobre un archivo desplegado.
* Síntomas típicos si el archivo no está en el classpath: en consola `No se encontro database.properties en el classpath.` y `Falta configurar el usuario y la clave de MySQL.`; en el navegador, HTTP 500 en `/inicio`.

## Seguridad aplicada
| Riesgo | Medida |
|---|---|
| Contraseñas | PBKDF2-SHA256, 120 000 iteraciones y sal aleatoria por cuenta; comparación en tiempo constante; se verifica en Java (no en SQL) |
| SQL Injection | Solo procedimientos con parámetros; probado con `' OR '1'='1` |
| XSS | Toda salida con `<c:out>` o etiquetas propias que escapan; política CSP sin scripts en línea (`script-src 'self'`) |
| CSRF | Token por sesión exigido a todo POST (campo `_csrf`, URL o cabecera `X-CSRF-Token`) |
| Fijación de sesión | La sesión se renueva al iniciar sesión (el carrito se conserva) |
| Fuerza bruta | 5 fallos seguidos bloquean 10 minutos (por IP + correo) |
| Accesos por rol | `AccesoFiltro`: `/admin/*` solo ADMINISTRADOR, `/trabajador/*` solo TRABAJADOR, `/cliente/*` solo USUARIO; revalida en la base cada 2 min (cuenta desactivada = sesión cerrada) |
| Cuentas | Mensajes de login idénticos para correo inexistente y clave mala; el hash nunca viaja en la sesión |
| Subida de fotos | Se comprueba el contenido real (JPG/PNG/WEBP), no la extensión; nombre aleatorio; se guarda fuera de la carpeta web; no se aceptan SVG |
| Redirecciones | Solo a rutas internas permitidas para el tipo de cuenta |
| Errores | El navegador nunca ve trazas; van a la consola de Tomcat |
| Pagos | Simulados; no se piden ni guardan números de tarjeta |

## Qué se mejoró respecto a AppBoleteria (referencia)
* Conexión configurada en un archivo externo `database.properties` (excluido de Git; plantilla `database.properties.example`), con prioridad de las propiedades `-Dsf.db.*`. No hay credenciales en el código.
* Contraseñas con sal e iteraciones (no un hash simple), verificadas en Java.
* Errores técnicos y de negocio se distinguen con excepciones (`DAOException`, `NegocioException`) en vez de devolver `null` o imprimir y seguir.
* Un único filtro por zona y por rol; el trabajador no entra al panel del administrador.
* Cerrar sesión por POST con token; protección CSRF general.
* Transacciones para operaciones de varios pasos.
* JSP dentro de `WEB-INF` y recursos estáticos incluidos (sin depender de CDN).

## Base de datos (19 tablas)
`roles`, `usuarios`, `trabajadores`, `tokens_recuperacion`, `categorias`, `productos`, `producto_imagenes`, `inventario`, `movimientos_inventario`, `mesas`, `zonas_delivery`, `promociones`, `pedidos`, `detalle_pedido`, `historial_estados`, `pagos`, `delivery`, `configuracion`, `mensajes_contacto`.
Las tres clases de cuenta comparten `usuarios` (columna `id_rol`); `trabajadores` guarda los datos laborales. Todas las relaciones tienen clave foránea; los importes llevan restricciones `CHECK`.

## Pruebas incluidas
* `test.TestConexion` (Java Application): comprueba la conexión con MySQL usando `database.properties` (o las propiedades `-Dsf.db.*`).
* `test.TestModelos` (Java Application): 31 comprobaciones de la capa de datos (login, carta, pedido completo con cupón, flujo de estados, mesa ocupada, cancelación que devuelve stock, reportes).
* El proyecto se verificó además ejecutándolo sobre Tomcat 9 con MySQL 8: más de 120 comprobaciones de las pantallas de los tres tipos de cuenta, permisos, CSRF, subida de archivos y recuperación de contraseña. También se comprobó la publicación automática de `database.properties` desde Eclipse (WTP) y el acceso a la aplicación en `http://localhost:8080/SABOR_Y_FAMILIA/`.
