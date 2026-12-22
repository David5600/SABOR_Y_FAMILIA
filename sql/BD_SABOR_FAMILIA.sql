-- =====================================================================
--  SABOR & FAMILIA  -  Script de base de datos (MySQL 8)
--  Base de datos : BD_SABOR_FAMILIA
--
--  Como ejecutarlo:
--    MySQL Workbench -> File > Open SQL Script -> elegir este archivo -> rayo (Execute).
--    o por consola:   mysql -u root -p < BD_SABOR_FAMILIA.sql
--
--  ATENCION: la primera instruccion BORRA la base BD_SABOR_FAMILIA si ya existe,
--  para poder volver a crearla limpia. Si ya tienes datos propios, comenta esa linea.
--
--  Cuentas de prueba (contrasenas guardadas con hash PBKDF2, no en texto plano):
--    ADMINISTRADOR  admin@saborfamilia.pe        Admin123*
--    TRABAJADOR     trabajador@saborfamilia.pe   Trabajador123*
--    USUARIO        cliente@saborfamilia.pe      Cliente123*
-- =====================================================================

DROP DATABASE IF EXISTS BD_SABOR_FAMILIA;
CREATE DATABASE BD_SABOR_FAMILIA
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE BD_SABOR_FAMILIA;

SET NAMES utf8mb4;

-- ---------------------------------------------------------------------
--  CUENTAS
-- ---------------------------------------------------------------------
CREATE TABLE roles (
  id_rol   INT          NOT NULL AUTO_INCREMENT,
  nombre   VARCHAR(20)  NOT NULL,
  CONSTRAINT pk_roles PRIMARY KEY (id_rol),
  CONSTRAINT uq_roles_nombre UNIQUE (nombre)
) ENGINE=InnoDB;

-- Todas las cuentas (administrador, trabajadores y clientes) viven aqui;
-- el rol decide que puede hacer cada una.
CREATE TABLE usuarios (
  id_usuario      INT           NOT NULL AUTO_INCREMENT,
  id_rol          INT           NOT NULL,
  nombres         VARCHAR(80)   NOT NULL,
  apellidos       VARCHAR(80)   NOT NULL,
  correo          VARCHAR(120)  NOT NULL,
  clave           VARCHAR(255)  NOT NULL COMMENT 'hash PBKDF2 con sal: pbkdf2$iteraciones$sal$hash',
  telefono        VARCHAR(15)   NULL,
  estado          TINYINT(1)    NOT NULL DEFAULT 1,
  fecha_registro  DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  ultimo_acceso   DATETIME      NULL,
  CONSTRAINT pk_usuarios PRIMARY KEY (id_usuario),
  CONSTRAINT uq_usuarios_correo UNIQUE (correo),
  CONSTRAINT fk_usuarios_rol FOREIGN KEY (id_rol) REFERENCES roles (id_rol),
  INDEX idx_usuarios_rol (id_rol),
  INDEX idx_usuarios_nombre (apellidos, nombres)
) ENGINE=InnoDB;

-- Datos laborales de las cuentas con rol TRABAJADOR
CREATE TABLE trabajadores (
  id_trabajador  INT           NOT NULL AUTO_INCREMENT,
  id_usuario     INT           NOT NULL,
  dni            CHAR(8)       NOT NULL,
  turno          ENUM('MANANA','TARDE','NOCHE','COMPLETO') NOT NULL DEFAULT 'COMPLETO',
  fecha_ingreso  DATE          NOT NULL,
  observaciones  VARCHAR(255)  NULL,
  CONSTRAINT pk_trabajadores PRIMARY KEY (id_trabajador),
  CONSTRAINT uq_trabajadores_usuario UNIQUE (id_usuario),
  CONSTRAINT uq_trabajadores_dni UNIQUE (dni),
  CONSTRAINT fk_trabajadores_usuario FOREIGN KEY (id_usuario) REFERENCES usuarios (id_usuario) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Recuperacion de contrasena. Solo se guarda el hash SHA-256 del token.
CREATE TABLE tokens_recuperacion (
  id_token     INT       NOT NULL AUTO_INCREMENT,
  id_usuario   INT       NOT NULL,
  token_hash   CHAR(64)  NOT NULL,
  expira       DATETIME  NOT NULL,
  usado        TINYINT(1) NOT NULL DEFAULT 0,
  creado       DATETIME  NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_tokens PRIMARY KEY (id_token),
  CONSTRAINT uq_tokens_hash UNIQUE (token_hash),
  CONSTRAINT fk_tokens_usuario FOREIGN KEY (id_usuario) REFERENCES usuarios (id_usuario) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
--  CARTA
-- ---------------------------------------------------------------------
CREATE TABLE categorias (
  id_categoria  INT           NOT NULL AUTO_INCREMENT,
  nombre        VARCHAR(60)   NOT NULL,
  descripcion   VARCHAR(255)  NULL,
  imagen        VARCHAR(255)  NULL,
  orden         INT           NOT NULL DEFAULT 0,
  estado        TINYINT(1)    NOT NULL DEFAULT 1,
  CONSTRAINT pk_categorias PRIMARY KEY (id_categoria),
  CONSTRAINT uq_categorias_nombre UNIQUE (nombre),
  INDEX idx_categorias_orden (orden)
) ENGINE=InnoDB;

CREATE TABLE productos (
  id_producto     INT            NOT NULL AUTO_INCREMENT,
  id_categoria    INT            NOT NULL,
  nombre          VARCHAR(100)   NOT NULL,
  descripcion     VARCHAR(500)   NULL,
  precio          DECIMAL(10,2)  NOT NULL,
  imagen          VARCHAR(255)   NULL COMMENT 'ruta relativa a la raiz web, ej. img/platos/entradas/causa.jpg',
  disponible      TINYINT(1)     NOT NULL DEFAULT 1,
  destacado       TINYINT(1)     NOT NULL DEFAULT 0,
  estado          TINYINT(1)     NOT NULL DEFAULT 1 COMMENT '0 = retirado de la carta (borrado logico)',
  fecha_registro  DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_productos PRIMARY KEY (id_producto),
  CONSTRAINT uq_productos_cat_nombre UNIQUE (id_categoria, nombre),
  CONSTRAINT fk_productos_categoria FOREIGN KEY (id_categoria) REFERENCES categorias (id_categoria),
  CONSTRAINT ck_productos_precio CHECK (precio >= 0),
  INDEX idx_productos_nombre (nombre),
  INDEX idx_productos_precio (precio)
) ENGINE=InnoDB;

-- Fotografias adicionales de cada plato (la principal esta en productos.imagen)
CREATE TABLE producto_imagenes (
  id_imagen    INT           NOT NULL AUTO_INCREMENT,
  id_producto  INT           NOT NULL,
  ruta         VARCHAR(255)  NOT NULL,
  orden        INT           NOT NULL DEFAULT 0,
  CONSTRAINT pk_producto_imagenes PRIMARY KEY (id_imagen),
  CONSTRAINT fk_prodimg_producto FOREIGN KEY (id_producto) REFERENCES productos (id_producto) ON DELETE CASCADE,
  INDEX idx_prodimg_producto (id_producto, orden)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
--  INVENTARIO
-- ---------------------------------------------------------------------
CREATE TABLE inventario (
  id_inventario  INT          NOT NULL AUTO_INCREMENT,
  id_producto    INT          NOT NULL,
  stock_actual   INT          NOT NULL DEFAULT 0,
  stock_minimo   INT          NOT NULL DEFAULT 5,
  unidad         VARCHAR(20)  NOT NULL DEFAULT 'porciones',
  CONSTRAINT pk_inventario PRIMARY KEY (id_inventario),
  CONSTRAINT uq_inventario_producto UNIQUE (id_producto),
  CONSTRAINT fk_inventario_producto FOREIGN KEY (id_producto) REFERENCES productos (id_producto) ON DELETE CASCADE,
  CONSTRAINT ck_inventario_stock CHECK (stock_actual >= 0 AND stock_minimo >= 0)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
--  LOCAL: MESAS, ZONAS DE DELIVERY, PROMOCIONES
-- ---------------------------------------------------------------------
CREATE TABLE mesas (
  id_mesa    INT          NOT NULL AUTO_INCREMENT,
  numero     INT          NOT NULL,
  capacidad  INT          NOT NULL DEFAULT 4,
  ubicacion  VARCHAR(60)  NULL,
  estado     ENUM('DISPONIBLE','OCUPADA','RESERVADA','INACTIVA') NOT NULL DEFAULT 'DISPONIBLE',
  CONSTRAINT pk_mesas PRIMARY KEY (id_mesa),
  CONSTRAINT uq_mesas_numero UNIQUE (numero),
  CONSTRAINT ck_mesas_capacidad CHECK (capacidad > 0)
) ENGINE=InnoDB;

CREATE TABLE zonas_delivery (
  id_zona               INT            NOT NULL AUTO_INCREMENT,
  nombre                VARCHAR(80)    NOT NULL,
  costo_envio           DECIMAL(8,2)   NOT NULL DEFAULT 0,
  tiempo_estimado_min   INT            NOT NULL DEFAULT 40,
  activa                TINYINT(1)     NOT NULL DEFAULT 1,
  CONSTRAINT pk_zonas PRIMARY KEY (id_zona),
  CONSTRAINT uq_zonas_nombre UNIQUE (nombre),
  CONSTRAINT ck_zonas_costo CHECK (costo_envio >= 0)
) ENGINE=InnoDB;

CREATE TABLE promociones (
  id_promocion   INT            NOT NULL AUTO_INCREMENT,
  titulo         VARCHAR(100)   NOT NULL,
  descripcion    VARCHAR(300)   NULL,
  tipo           ENUM('PORCENTAJE','MONTO') NOT NULL DEFAULT 'PORCENTAJE',
  valor          DECIMAL(8,2)   NOT NULL,
  codigo         VARCHAR(30)    NOT NULL COMMENT 'cupon que escribe el cliente al confirmar el pedido',
  minimo_compra  DECIMAL(8,2)   NOT NULL DEFAULT 0,
  fecha_inicio   DATE           NOT NULL,
  fecha_fin      DATE           NOT NULL,
  imagen         VARCHAR(255)   NULL,
  activa         TINYINT(1)     NOT NULL DEFAULT 1,
  CONSTRAINT pk_promociones PRIMARY KEY (id_promocion),
  CONSTRAINT uq_promociones_codigo UNIQUE (codigo),
  CONSTRAINT ck_promociones_valor CHECK (valor > 0),
  CONSTRAINT ck_promociones_fechas CHECK (fecha_fin >= fecha_inicio)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
--  PEDIDOS
-- ---------------------------------------------------------------------
CREATE TABLE pedidos (
  id_pedido            INT            NOT NULL AUTO_INCREMENT,
  codigo               VARCHAR(30)    NOT NULL,
  id_usuario           INT            NOT NULL,
  modalidad            ENUM('DELIVERY','RECOJO','MESA') NOT NULL,
  estado               ENUM('PENDIENTE','CONFIRMADO','EN_PREPARACION','LISTO','EN_CAMINO','ENTREGADO','CANCELADO') NOT NULL DEFAULT 'PENDIENTE',
  subtotal             DECIMAL(10,2)  NOT NULL DEFAULT 0,
  descuento            DECIMAL(10,2)  NOT NULL DEFAULT 0,
  costo_envio          DECIMAL(10,2)  NOT NULL DEFAULT 0,
  total                DECIMAL(10,2)  NOT NULL DEFAULT 0,
  id_promocion         INT            NULL,
  id_mesa              INT            NULL,
  fecha_recojo         DATETIME       NULL,
  observaciones        VARCHAR(300)   NULL,
  fecha_pedido         DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP,
  fecha_actualizacion  DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT pk_pedidos PRIMARY KEY (id_pedido),
  CONSTRAINT uq_pedidos_codigo UNIQUE (codigo),
  CONSTRAINT fk_pedidos_usuario FOREIGN KEY (id_usuario) REFERENCES usuarios (id_usuario),
  CONSTRAINT fk_pedidos_promocion FOREIGN KEY (id_promocion) REFERENCES promociones (id_promocion) ON DELETE SET NULL,
  CONSTRAINT fk_pedidos_mesa FOREIGN KEY (id_mesa) REFERENCES mesas (id_mesa) ON DELETE SET NULL,
  CONSTRAINT ck_pedidos_montos CHECK (subtotal >= 0 AND descuento >= 0 AND costo_envio >= 0 AND total >= 0),
  INDEX idx_pedidos_usuario (id_usuario, fecha_pedido),
  INDEX idx_pedidos_estado (estado),
  INDEX idx_pedidos_fecha (fecha_pedido)
) ENGINE=InnoDB;

CREATE TABLE detalle_pedido (
  id_detalle       INT            NOT NULL AUTO_INCREMENT,
  id_pedido        INT            NOT NULL,
  id_producto      INT            NOT NULL,
  nombre_producto  VARCHAR(100)   NOT NULL COMMENT 'copia del nombre al momento de la compra',
  precio_unitario  DECIMAL(10,2)  NOT NULL COMMENT 'copia del precio al momento de la compra',
  cantidad         INT            NOT NULL,
  subtotal         DECIMAL(10,2)  NOT NULL,
  CONSTRAINT pk_detalle_pedido PRIMARY KEY (id_detalle),
  CONSTRAINT uq_detalle_pedido_producto UNIQUE (id_pedido, id_producto),
  CONSTRAINT fk_detalle_pedido FOREIGN KEY (id_pedido) REFERENCES pedidos (id_pedido) ON DELETE CASCADE,
  CONSTRAINT fk_detalle_producto FOREIGN KEY (id_producto) REFERENCES productos (id_producto),
  CONSTRAINT ck_detalle_cantidad CHECK (cantidad > 0),
  INDEX idx_detalle_pedido (id_pedido),
  INDEX idx_detalle_producto (id_producto)
) ENGINE=InnoDB;

CREATE TABLE historial_estados (
  id_historial  INT           NOT NULL AUTO_INCREMENT,
  id_pedido     INT           NOT NULL,
  estado        ENUM('PENDIENTE','CONFIRMADO','EN_PREPARACION','LISTO','EN_CAMINO','ENTREGADO','CANCELADO') NOT NULL,
  id_usuario    INT           NULL,
  comentario    VARCHAR(200)  NULL,
  fecha         DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_historial PRIMARY KEY (id_historial),
  CONSTRAINT fk_historial_pedido FOREIGN KEY (id_pedido) REFERENCES pedidos (id_pedido) ON DELETE CASCADE,
  CONSTRAINT fk_historial_usuario FOREIGN KEY (id_usuario) REFERENCES usuarios (id_usuario) ON DELETE SET NULL,
  INDEX idx_historial_pedido (id_pedido, fecha)
) ENGINE=InnoDB;

-- Pagos SIMULADOS: no se guardan numeros de tarjeta ni datos bancarios.
CREATE TABLE pagos (
  id_pago            INT            NOT NULL AUTO_INCREMENT,
  id_pedido          INT            NOT NULL,
  metodo             ENUM('EFECTIVO','TARJETA','YAPE','PLIN') NOT NULL,
  importe            DECIMAL(10,2)  NOT NULL,
  estado             ENUM('PENDIENTE','PAGADO','ANULADO') NOT NULL DEFAULT 'PENDIENTE',
  codigo_operacion   VARCHAR(40)    NOT NULL,
  referencia         VARCHAR(60)    NULL COMMENT 'dato no sensible: titular o celular enmascarado',
  fecha_registro     DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP,
  fecha_pago         DATETIME       NULL,
  CONSTRAINT pk_pagos PRIMARY KEY (id_pago),
  CONSTRAINT uq_pagos_pedido UNIQUE (id_pedido),
  CONSTRAINT uq_pagos_codigo UNIQUE (codigo_operacion),
  CONSTRAINT fk_pagos_pedido FOREIGN KEY (id_pedido) REFERENCES pedidos (id_pedido) ON DELETE CASCADE,
  CONSTRAINT ck_pagos_importe CHECK (importe >= 0),
  INDEX idx_pagos_estado (estado),
  INDEX idx_pagos_fecha (fecha_pago)
) ENGINE=InnoDB;

CREATE TABLE delivery (
  id_delivery   INT           NOT NULL AUTO_INCREMENT,
  id_pedido     INT           NOT NULL,
  id_zona       INT           NOT NULL,
  direccion     VARCHAR(200)  NOT NULL,
  referencia    VARCHAR(200)  NULL,
  telefono      VARCHAR(15)   NOT NULL,
  costo_envio   DECIMAL(8,2)  NOT NULL DEFAULT 0,
  fecha_salida  DATETIME      NULL,
  fecha_entrega DATETIME      NULL,
  CONSTRAINT pk_delivery PRIMARY KEY (id_delivery),
  CONSTRAINT uq_delivery_pedido UNIQUE (id_pedido),
  CONSTRAINT fk_delivery_pedido FOREIGN KEY (id_pedido) REFERENCES pedidos (id_pedido) ON DELETE CASCADE,
  CONSTRAINT fk_delivery_zona FOREIGN KEY (id_zona) REFERENCES zonas_delivery (id_zona)
) ENGINE=InnoDB;

CREATE TABLE movimientos_inventario (
  id_movimiento    INT           NOT NULL AUTO_INCREMENT,
  id_producto      INT           NOT NULL,
  tipo             ENUM('ENTRADA','SALIDA','AJUSTE') NOT NULL,
  cantidad         INT           NOT NULL,
  stock_resultante INT           NOT NULL,
  motivo           VARCHAR(150)  NULL,
  id_pedido        INT           NULL,
  id_usuario       INT           NULL,
  fecha            DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_movimientos PRIMARY KEY (id_movimiento),
  CONSTRAINT fk_mov_producto FOREIGN KEY (id_producto) REFERENCES productos (id_producto) ON DELETE CASCADE,
  CONSTRAINT fk_mov_pedido FOREIGN KEY (id_pedido) REFERENCES pedidos (id_pedido) ON DELETE SET NULL,
  CONSTRAINT fk_mov_usuario FOREIGN KEY (id_usuario) REFERENCES usuarios (id_usuario) ON DELETE SET NULL,
  INDEX idx_mov_producto (id_producto, fecha)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
--  CONFIGURACION Y CONTACTO
-- ---------------------------------------------------------------------
CREATE TABLE configuracion (
  clave        VARCHAR(40)   NOT NULL,
  valor        VARCHAR(300)  NOT NULL,
  descripcion  VARCHAR(120)  NULL,
  CONSTRAINT pk_configuracion PRIMARY KEY (clave)
) ENGINE=InnoDB;

CREATE TABLE mensajes_contacto (
  id_mensaje  INT           NOT NULL AUTO_INCREMENT,
  nombre      VARCHAR(100)  NOT NULL,
  correo      VARCHAR(120)  NOT NULL,
  telefono    VARCHAR(15)   NULL,
  asunto      VARCHAR(120)  NOT NULL,
  mensaje     VARCHAR(1000) NOT NULL,
  leido       TINYINT(1)    NOT NULL DEFAULT 0,
  fecha       DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_mensajes PRIMARY KEY (id_mensaje),
  INDEX idx_mensajes_leido (leido, fecha)
) ENGINE=InnoDB;
-- ---------------------------------------------------------------------
--  PROCEDIMIENTOS ALMACENADOS
--  Convencion: los errores de negocio se lanzan con SIGNAL SQLSTATE '45000'
--  y un mensaje en espanol; la capa Java los muestra tal cual al usuario.
-- ---------------------------------------------------------------------
DELIMITER $$

-- =============================== CUENTAS ===============================

CREATE PROCEDURE sp_login_obtener(IN p_correo VARCHAR(120))
BEGIN
  SELECT u.id_usuario, u.id_rol, r.nombre AS rol, u.nombres, u.apellidos, u.correo,
         u.clave, u.telefono, u.estado, u.fecha_registro, u.ultimo_acceso
    FROM usuarios u
    JOIN roles r ON r.id_rol = u.id_rol
   WHERE u.correo = p_correo;
END$$

CREATE PROCEDURE sp_registrar_acceso(IN p_id_usuario INT)
BEGIN
  UPDATE usuarios SET ultimo_acceso = NOW() WHERE id_usuario = p_id_usuario;
END$$

CREATE PROCEDURE sp_registrar_usuario(
  IN  p_rol        VARCHAR(20),
  IN  p_nombres    VARCHAR(80),
  IN  p_apellidos  VARCHAR(80),
  IN  p_correo     VARCHAR(120),
  IN  p_clave      VARCHAR(255),
  IN  p_telefono   VARCHAR(15),
  OUT p_id_usuario INT)
BEGIN
  DECLARE v_rol INT;
  SELECT id_rol INTO v_rol FROM roles WHERE nombre = p_rol;
  IF v_rol IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El rol indicado no existe';
  END IF;
  IF EXISTS (SELECT 1 FROM usuarios WHERE correo = p_correo) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ya existe una cuenta con ese correo';
  END IF;
  INSERT INTO usuarios (id_rol, nombres, apellidos, correo, clave, telefono)
  VALUES (v_rol, p_nombres, p_apellidos, p_correo, p_clave, p_telefono);
  SET p_id_usuario = LAST_INSERT_ID();
END$$

CREATE PROCEDURE sp_obtener_usuario(IN p_id_usuario INT)
BEGIN
  SELECT u.id_usuario, u.id_rol, r.nombre AS rol, u.nombres, u.apellidos, u.correo,
         u.telefono, u.estado, u.fecha_registro, u.ultimo_acceso
    FROM usuarios u
    JOIN roles r ON r.id_rol = u.id_rol
   WHERE u.id_usuario = p_id_usuario;
END$$

-- Datos personales: los edita la propia persona (perfil) o el administrador
CREATE PROCEDURE sp_actualizar_usuario(
  IN p_id_usuario INT,
  IN p_nombres    VARCHAR(80),
  IN p_apellidos  VARCHAR(80),
  IN p_correo     VARCHAR(120),
  IN p_telefono   VARCHAR(15))
BEGIN
  IF EXISTS (SELECT 1 FROM usuarios WHERE correo = p_correo AND id_usuario <> p_id_usuario) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ya existe otra cuenta con ese correo';
  END IF;
  UPDATE usuarios
     SET nombres = p_nombres, apellidos = p_apellidos, correo = p_correo, telefono = p_telefono
   WHERE id_usuario = p_id_usuario;
END$$

CREATE PROCEDURE sp_cambiar_clave(IN p_id_usuario INT, IN p_clave VARCHAR(255))
BEGIN
  UPDATE usuarios SET clave = p_clave WHERE id_usuario = p_id_usuario;
  -- Cualquier enlace de recuperacion pendiente deja de servir
  UPDATE tokens_recuperacion SET usado = 1 WHERE id_usuario = p_id_usuario AND usado = 0;
END$$

CREATE PROCEDURE sp_obtener_clave(IN p_id_usuario INT)
BEGIN
  SELECT clave FROM usuarios WHERE id_usuario = p_id_usuario;
END$$

CREATE PROCEDURE sp_cambiar_estado_usuario(IN p_id_usuario INT, IN p_estado TINYINT)
BEGIN
  UPDATE usuarios SET estado = p_estado WHERE id_usuario = p_id_usuario;
END$$

-- Clientes (rol USUARIO). p_buscar filtra por nombre, apellido o correo.
CREATE PROCEDURE sp_listar_usuarios(IN p_buscar VARCHAR(80))
BEGIN
  SELECT u.id_usuario, u.id_rol, r.nombre AS rol, u.nombres, u.apellidos, u.correo,
         u.telefono, u.estado, u.fecha_registro, u.ultimo_acceso
    FROM usuarios u
    JOIN roles r ON r.id_rol = u.id_rol
   WHERE r.nombre = 'USUARIO'
     AND (p_buscar IS NULL OR p_buscar = ''
          OR u.nombres LIKE CONCAT('%', p_buscar, '%')
          OR u.apellidos LIKE CONCAT('%', p_buscar, '%')
          OR u.correo LIKE CONCAT('%', p_buscar, '%'))
   ORDER BY u.fecha_registro DESC, u.id_usuario DESC;
END$$

-- p_resultado: 1 eliminado, 0 no existe, -1 tiene pedidos (conviene desactivarlo)
CREATE PROCEDURE sp_eliminar_usuario(IN p_id_usuario INT, OUT p_resultado INT)
BEGIN
  IF NOT EXISTS (SELECT 1 FROM usuarios u JOIN roles r ON r.id_rol = u.id_rol
                  WHERE u.id_usuario = p_id_usuario AND r.nombre = 'USUARIO') THEN
    SET p_resultado = 0;
  ELSEIF EXISTS (SELECT 1 FROM pedidos WHERE id_usuario = p_id_usuario) THEN
    SET p_resultado = -1;
  ELSE
    DELETE FROM usuarios WHERE id_usuario = p_id_usuario;
    SET p_resultado = 1;
  END IF;
END$$

-- ----------------------------- Trabajadores -----------------------------

CREATE PROCEDURE sp_registrar_trabajador(
  IN  p_nombres        VARCHAR(80),
  IN  p_apellidos      VARCHAR(80),
  IN  p_correo         VARCHAR(120),
  IN  p_clave          VARCHAR(255),
  IN  p_telefono       VARCHAR(15),
  IN  p_dni            CHAR(8),
  IN  p_turno          VARCHAR(10),
  IN  p_fecha_ingreso  DATE,
  IN  p_observaciones  VARCHAR(255),
  OUT p_id_trabajador  INT)
BEGIN
  DECLARE v_id_usuario INT;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  IF EXISTS (SELECT 1 FROM trabajadores WHERE dni = p_dni) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ya existe un trabajador con ese DNI';
  END IF;

  START TRANSACTION;
  CALL sp_registrar_usuario('TRABAJADOR', p_nombres, p_apellidos, p_correo, p_clave, p_telefono, v_id_usuario);
  INSERT INTO trabajadores (id_usuario, dni, turno, fecha_ingreso, observaciones)
  VALUES (v_id_usuario, p_dni, p_turno, p_fecha_ingreso, p_observaciones);
  SET p_id_trabajador = LAST_INSERT_ID();
  COMMIT;
END$$

CREATE PROCEDURE sp_obtener_trabajador(IN p_id_trabajador INT)
BEGIN
  SELECT t.id_trabajador, t.dni, t.turno, t.fecha_ingreso, t.observaciones,
         u.id_usuario, u.id_rol, r.nombre AS rol, u.nombres, u.apellidos, u.correo,
         u.telefono, u.estado, u.fecha_registro, u.ultimo_acceso
    FROM trabajadores t
    JOIN usuarios u ON u.id_usuario = t.id_usuario
    JOIN roles r ON r.id_rol = u.id_rol
   WHERE t.id_trabajador = p_id_trabajador;
END$$

CREATE PROCEDURE sp_listar_trabajadores(IN p_buscar VARCHAR(80))
BEGIN
  SELECT t.id_trabajador, t.dni, t.turno, t.fecha_ingreso, t.observaciones,
         u.id_usuario, u.id_rol, r.nombre AS rol, u.nombres, u.apellidos, u.correo,
         u.telefono, u.estado, u.fecha_registro, u.ultimo_acceso
    FROM trabajadores t
    JOIN usuarios u ON u.id_usuario = t.id_usuario
    JOIN roles r ON r.id_rol = u.id_rol
   WHERE p_buscar IS NULL OR p_buscar = ''
      OR u.nombres LIKE CONCAT('%', p_buscar, '%')
      OR u.apellidos LIKE CONCAT('%', p_buscar, '%')
      OR u.correo LIKE CONCAT('%', p_buscar, '%')
      OR t.dni LIKE CONCAT('%', p_buscar, '%')
   ORDER BY u.apellidos, u.nombres;
END$$

CREATE PROCEDURE sp_actualizar_trabajador(
  IN p_id_trabajador INT,
  IN p_nombres       VARCHAR(80),
  IN p_apellidos     VARCHAR(80),
  IN p_correo        VARCHAR(120),
  IN p_telefono      VARCHAR(15),
  IN p_dni           CHAR(8),
  IN p_turno         VARCHAR(10),
  IN p_fecha_ingreso DATE,
  IN p_observaciones VARCHAR(255),
  IN p_estado        TINYINT)
BEGIN
  DECLARE v_id_usuario INT;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  SELECT id_usuario INTO v_id_usuario FROM trabajadores WHERE id_trabajador = p_id_trabajador;
  IF v_id_usuario IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El trabajador no existe';
  END IF;
  IF EXISTS (SELECT 1 FROM trabajadores WHERE dni = p_dni AND id_trabajador <> p_id_trabajador) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ya existe otro trabajador con ese DNI';
  END IF;

  START TRANSACTION;
  CALL sp_actualizar_usuario(v_id_usuario, p_nombres, p_apellidos, p_correo, p_telefono);
  UPDATE usuarios SET estado = p_estado WHERE id_usuario = v_id_usuario;
  UPDATE trabajadores
     SET dni = p_dni, turno = p_turno, fecha_ingreso = p_fecha_ingreso, observaciones = p_observaciones
   WHERE id_trabajador = p_id_trabajador;
  COMMIT;
END$$

CREATE PROCEDURE sp_eliminar_trabajador(IN p_id_trabajador INT)
BEGIN
  -- Al borrar la cuenta se borra la ficha (ON DELETE CASCADE); su historial de estados queda sin autor.
  DELETE FROM usuarios WHERE id_usuario = (SELECT id_usuario FROM trabajadores WHERE id_trabajador = p_id_trabajador);
END$$

-- ------------------------ Recuperacion de contrasena ------------------------

-- Devuelve en p_id_usuario el dueno del correo (NULL si no existe o esta inactivo).
CREATE PROCEDURE sp_crear_token_recuperacion(
  IN  p_correo     VARCHAR(120),
  IN  p_token_hash CHAR(64),
  IN  p_minutos    INT,
  OUT p_id_usuario INT)
BEGIN
  SET p_id_usuario = NULL;
  SELECT id_usuario INTO p_id_usuario FROM usuarios WHERE correo = p_correo AND estado = 1;
  IF p_id_usuario IS NOT NULL THEN
    UPDATE tokens_recuperacion SET usado = 1 WHERE id_usuario = p_id_usuario AND usado = 0;
    INSERT INTO tokens_recuperacion (id_usuario, token_hash, expira)
    VALUES (p_id_usuario, p_token_hash, DATE_ADD(NOW(), INTERVAL p_minutos MINUTE));
  END IF;
END$$

CREATE PROCEDURE sp_validar_token_recuperacion(IN p_token_hash CHAR(64))
BEGIN
  SELECT id_usuario
    FROM tokens_recuperacion
   WHERE token_hash = p_token_hash AND usado = 0 AND expira > NOW();
END$$

-- =============================== CATALOGO ===============================

CREATE PROCEDURE sp_listar_categorias(IN p_solo_activas TINYINT)
BEGIN
  SELECT c.id_categoria, c.nombre, c.descripcion, c.imagen, c.orden, c.estado,
         (SELECT COUNT(*) FROM productos p
           WHERE p.id_categoria = c.id_categoria AND p.estado = 1) AS total_platos
    FROM categorias c
   WHERE p_solo_activas = 0 OR c.estado = 1
   ORDER BY c.orden, c.nombre;
END$$

CREATE PROCEDURE sp_obtener_categoria(IN p_id_categoria INT)
BEGIN
  SELECT c.id_categoria, c.nombre, c.descripcion, c.imagen, c.orden, c.estado,
         (SELECT COUNT(*) FROM productos p
           WHERE p.id_categoria = c.id_categoria AND p.estado = 1) AS total_platos
    FROM categorias c
   WHERE c.id_categoria = p_id_categoria;
END$$

CREATE PROCEDURE sp_registrar_categoria(
  IN  p_nombre      VARCHAR(60),
  IN  p_descripcion VARCHAR(255),
  IN  p_imagen      VARCHAR(255),
  IN  p_orden       INT,
  OUT p_id_categoria INT)
BEGIN
  IF EXISTS (SELECT 1 FROM categorias WHERE nombre = p_nombre) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ya existe una categoría con ese nombre';
  END IF;
  INSERT INTO categorias (nombre, descripcion, imagen, orden) VALUES (p_nombre, p_descripcion, p_imagen, p_orden);
  SET p_id_categoria = LAST_INSERT_ID();
END$$

CREATE PROCEDURE sp_actualizar_categoria(
  IN p_id_categoria INT,
  IN p_nombre       VARCHAR(60),
  IN p_descripcion  VARCHAR(255),
  IN p_imagen       VARCHAR(255),
  IN p_orden        INT,
  IN p_estado       TINYINT)
BEGIN
  IF EXISTS (SELECT 1 FROM categorias WHERE nombre = p_nombre AND id_categoria <> p_id_categoria) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ya existe otra categoría con ese nombre';
  END IF;
  UPDATE categorias
     SET nombre = p_nombre, descripcion = p_descripcion,
         imagen = COALESCE(p_imagen, imagen), orden = p_orden, estado = p_estado
   WHERE id_categoria = p_id_categoria;
END$$

-- p_resultado: 1 eliminada, 0 no existe, -1 todavia tiene platos
CREATE PROCEDURE sp_eliminar_categoria(IN p_id_categoria INT, OUT p_resultado INT)
BEGIN
  IF NOT EXISTS (SELECT 1 FROM categorias WHERE id_categoria = p_id_categoria) THEN
    SET p_resultado = 0;
  ELSEIF EXISTS (SELECT 1 FROM productos WHERE id_categoria = p_id_categoria) THEN
    SET p_resultado = -1;
  ELSE
    DELETE FROM categorias WHERE id_categoria = p_id_categoria;
    SET p_resultado = 1;
  END IF;
END$$

-- Carta publica. p_orden: PRECIO_ASC | PRECIO_DESC | NOMBRE.  Parametros NULL = sin filtro.
CREATE PROCEDURE sp_buscar_productos(
  IN p_texto        VARCHAR(100),
  IN p_id_categoria INT,
  IN p_precio_min   DECIMAL(10,2),
  IN p_precio_max   DECIMAL(10,2),
  IN p_orden        VARCHAR(12))
BEGIN
  SELECT p.id_producto, p.id_categoria, c.nombre AS categoria, p.nombre, p.descripcion,
         p.precio, p.imagen, p.disponible, p.destacado, p.estado,
         i.stock_actual, i.stock_minimo
    FROM productos p
    JOIN categorias c ON c.id_categoria = p.id_categoria
    LEFT JOIN inventario i ON i.id_producto = p.id_producto
   WHERE p.estado = 1 AND c.estado = 1
     AND (p_texto IS NULL OR p_texto = '' OR p.nombre LIKE CONCAT('%', p_texto, '%')
                         OR p.descripcion LIKE CONCAT('%', p_texto, '%'))
     AND (p_id_categoria IS NULL OR p.id_categoria = p_id_categoria)
     AND (p_precio_min IS NULL OR p.precio >= p_precio_min)
     AND (p_precio_max IS NULL OR p.precio <= p_precio_max)
   ORDER BY CASE WHEN p_orden = 'PRECIO_ASC'  THEN p.precio END ASC,
            CASE WHEN p_orden = 'PRECIO_DESC' THEN p.precio END DESC,
            CASE WHEN p_orden = 'NOMBRE' OR p_orden IS NULL OR p_orden = '' THEN c.orden END ASC,
            p.nombre ASC;
END$$

CREATE PROCEDURE sp_listar_destacados(IN p_limite INT)
BEGIN
  SELECT p.id_producto, p.id_categoria, c.nombre AS categoria, p.nombre, p.descripcion,
         p.precio, p.imagen, p.disponible, p.destacado, p.estado,
         i.stock_actual, i.stock_minimo
    FROM productos p
    JOIN categorias c ON c.id_categoria = p.id_categoria
    LEFT JOIN inventario i ON i.id_producto = p.id_producto
   WHERE p.estado = 1 AND c.estado = 1 AND p.destacado = 1
   ORDER BY p.id_producto
   LIMIT p_limite;
END$$

-- Administracion: incluye platos no disponibles; los retirados (estado = 0) no se listan.
CREATE PROCEDURE sp_listar_productos_admin(IN p_id_categoria INT, IN p_texto VARCHAR(100))
BEGIN
  SELECT p.id_producto, p.id_categoria, c.nombre AS categoria, p.nombre, p.descripcion,
         p.precio, p.imagen, p.disponible, p.destacado, p.estado,
         i.stock_actual, i.stock_minimo
    FROM productos p
    JOIN categorias c ON c.id_categoria = p.id_categoria
    LEFT JOIN inventario i ON i.id_producto = p.id_producto
   WHERE p.estado = 1
     AND (p_id_categoria IS NULL OR p.id_categoria = p_id_categoria)
     AND (p_texto IS NULL OR p_texto = '' OR p.nombre LIKE CONCAT('%', p_texto, '%'))
   ORDER BY c.orden, p.nombre;
END$$

CREATE PROCEDURE sp_obtener_producto(IN p_id_producto INT)
BEGIN
  SELECT p.id_producto, p.id_categoria, c.nombre AS categoria, p.nombre, p.descripcion,
         p.precio, p.imagen, p.disponible, p.destacado, p.estado,
         i.stock_actual, i.stock_minimo
    FROM productos p
    JOIN categorias c ON c.id_categoria = p.id_categoria
    LEFT JOIN inventario i ON i.id_producto = p.id_producto
   WHERE p.id_producto = p_id_producto AND p.estado = 1;
END$$

CREATE PROCEDURE sp_registrar_producto(
  IN  p_id_categoria INT,
  IN  p_nombre       VARCHAR(100),
  IN  p_descripcion  VARCHAR(500),
  IN  p_precio       DECIMAL(10,2),
  IN  p_imagen       VARCHAR(255),
  IN  p_disponible   TINYINT,
  IN  p_destacado    TINYINT,
  IN  p_stock_inicial INT,
  IN  p_stock_minimo INT,
  OUT p_id_producto  INT)
BEGIN
  DECLARE v_existente INT;
  SELECT id_producto INTO v_existente FROM productos
   WHERE id_categoria = p_id_categoria AND nombre = p_nombre LIMIT 1;
  IF v_existente IS NOT NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ya existe un plato con ese nombre en la categoría';
  END IF;
  INSERT INTO productos (id_categoria, nombre, descripcion, precio, imagen, disponible, destacado)
  VALUES (p_id_categoria, p_nombre, p_descripcion, p_precio, p_imagen, p_disponible, p_destacado);
  SET p_id_producto = LAST_INSERT_ID();
  INSERT INTO inventario (id_producto, stock_actual, stock_minimo)
  VALUES (p_id_producto, p_stock_inicial, p_stock_minimo);
  IF p_stock_inicial > 0 THEN
    INSERT INTO movimientos_inventario (id_producto, tipo, cantidad, stock_resultante, motivo)
    VALUES (p_id_producto, 'ENTRADA', p_stock_inicial, p_stock_inicial, 'Stock inicial');
  END IF;
END$$

-- p_imagen NULL = conservar la foto actual
CREATE PROCEDURE sp_actualizar_producto(
  IN p_id_producto  INT,
  IN p_id_categoria INT,
  IN p_nombre       VARCHAR(100),
  IN p_descripcion  VARCHAR(500),
  IN p_precio       DECIMAL(10,2),
  IN p_imagen       VARCHAR(255),
  IN p_disponible   TINYINT,
  IN p_destacado    TINYINT)
BEGIN
  IF EXISTS (SELECT 1 FROM productos
              WHERE id_categoria = p_id_categoria AND nombre = p_nombre AND id_producto <> p_id_producto) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ya existe otro plato con ese nombre en la categoría';
  END IF;
  UPDATE productos
     SET id_categoria = p_id_categoria, nombre = p_nombre, descripcion = p_descripcion,
         precio = p_precio, imagen = COALESCE(p_imagen, imagen),
         disponible = p_disponible, destacado = p_destacado
   WHERE id_producto = p_id_producto AND estado = 1;
END$$

CREATE PROCEDURE sp_cambiar_disponibilidad(IN p_id_producto INT, IN p_disponible TINYINT)
BEGIN
  UPDATE productos SET disponible = p_disponible WHERE id_producto = p_id_producto;
END$$

-- p_resultado: 1 eliminado de verdad, 2 retirado de la carta (ya tiene ventas), 0 no existe
CREATE PROCEDURE sp_eliminar_producto(IN p_id_producto INT, OUT p_resultado INT)
BEGIN
  IF NOT EXISTS (SELECT 1 FROM productos WHERE id_producto = p_id_producto AND estado = 1) THEN
    SET p_resultado = 0;
  ELSEIF EXISTS (SELECT 1 FROM detalle_pedido WHERE id_producto = p_id_producto) THEN
    UPDATE productos SET estado = 0, disponible = 0, destacado = 0 WHERE id_producto = p_id_producto;
    SET p_resultado = 2;
  ELSE
    DELETE FROM productos WHERE id_producto = p_id_producto;
    SET p_resultado = 1;
  END IF;
END$$

CREATE PROCEDURE sp_listar_imagenes_producto(IN p_id_producto INT)
BEGIN
  SELECT id_imagen, id_producto, ruta, orden
    FROM producto_imagenes
   WHERE id_producto = p_id_producto
   ORDER BY orden, id_imagen;
END$$

CREATE PROCEDURE sp_agregar_imagen_producto(IN p_id_producto INT, IN p_ruta VARCHAR(255))
BEGIN
  DECLARE v_orden INT;
  SELECT COALESCE(MAX(orden), 0) + 1 INTO v_orden FROM producto_imagenes WHERE id_producto = p_id_producto;
  INSERT INTO producto_imagenes (id_producto, ruta, orden) VALUES (p_id_producto, p_ruta, v_orden);
END$$

CREATE PROCEDURE sp_obtener_imagen_producto(IN p_id_imagen INT)
BEGIN
  SELECT id_imagen, id_producto, ruta, orden FROM producto_imagenes WHERE id_imagen = p_id_imagen;
END$$

CREATE PROCEDURE sp_eliminar_imagen_producto(IN p_id_imagen INT)
BEGIN
  DELETE FROM producto_imagenes WHERE id_imagen = p_id_imagen;
END$$

DELIMITER ;
DELIMITER $$

-- ================================ MESAS ================================

CREATE PROCEDURE sp_listar_mesas(IN p_solo_disponibles TINYINT)
BEGIN
  SELECT id_mesa, numero, capacidad, ubicacion, estado
    FROM mesas
   WHERE p_solo_disponibles = 0 OR estado = 'DISPONIBLE'
   ORDER BY numero;
END$$

CREATE PROCEDURE sp_obtener_mesa(IN p_id_mesa INT)
BEGIN
  SELECT id_mesa, numero, capacidad, ubicacion, estado FROM mesas WHERE id_mesa = p_id_mesa;
END$$

CREATE PROCEDURE sp_registrar_mesa(
  IN p_numero INT, IN p_capacidad INT, IN p_ubicacion VARCHAR(60), IN p_estado VARCHAR(12))
BEGIN
  IF EXISTS (SELECT 1 FROM mesas WHERE numero = p_numero) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ya existe una mesa con ese número';
  END IF;
  INSERT INTO mesas (numero, capacidad, ubicacion, estado) VALUES (p_numero, p_capacidad, p_ubicacion, p_estado);
END$$

CREATE PROCEDURE sp_actualizar_mesa(
  IN p_id_mesa INT, IN p_numero INT, IN p_capacidad INT, IN p_ubicacion VARCHAR(60), IN p_estado VARCHAR(12))
BEGIN
  IF EXISTS (SELECT 1 FROM mesas WHERE numero = p_numero AND id_mesa <> p_id_mesa) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ya existe otra mesa con ese número';
  END IF;
  UPDATE mesas SET numero = p_numero, capacidad = p_capacidad, ubicacion = p_ubicacion, estado = p_estado
   WHERE id_mesa = p_id_mesa;
END$$

CREATE PROCEDURE sp_cambiar_estado_mesa(IN p_id_mesa INT, IN p_estado VARCHAR(12))
BEGIN
  UPDATE mesas SET estado = p_estado WHERE id_mesa = p_id_mesa;
END$$

-- p_resultado: 1 eliminada, 0 no existe, -1 tiene pedidos asociados (mejor marcarla INACTIVA)
CREATE PROCEDURE sp_eliminar_mesa(IN p_id_mesa INT, OUT p_resultado INT)
BEGIN
  IF NOT EXISTS (SELECT 1 FROM mesas WHERE id_mesa = p_id_mesa) THEN
    SET p_resultado = 0;
  ELSEIF EXISTS (SELECT 1 FROM pedidos WHERE id_mesa = p_id_mesa) THEN
    SET p_resultado = -1;
  ELSE
    DELETE FROM mesas WHERE id_mesa = p_id_mesa;
    SET p_resultado = 1;
  END IF;
END$$

-- ========================= ZONAS DE DELIVERY ==========================

CREATE PROCEDURE sp_listar_zonas(IN p_solo_activas TINYINT)
BEGIN
  SELECT id_zona, nombre, costo_envio, tiempo_estimado_min, activa
    FROM zonas_delivery
   WHERE p_solo_activas = 0 OR activa = 1
   ORDER BY nombre;
END$$

CREATE PROCEDURE sp_obtener_zona(IN p_id_zona INT)
BEGIN
  SELECT id_zona, nombre, costo_envio, tiempo_estimado_min, activa FROM zonas_delivery WHERE id_zona = p_id_zona;
END$$

CREATE PROCEDURE sp_registrar_zona(
  IN p_nombre VARCHAR(80), IN p_costo DECIMAL(8,2), IN p_tiempo INT, IN p_activa TINYINT)
BEGIN
  IF EXISTS (SELECT 1 FROM zonas_delivery WHERE nombre = p_nombre) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ya existe una zona con ese nombre';
  END IF;
  INSERT INTO zonas_delivery (nombre, costo_envio, tiempo_estimado_min, activa)
  VALUES (p_nombre, p_costo, p_tiempo, p_activa);
END$$

CREATE PROCEDURE sp_actualizar_zona(
  IN p_id_zona INT, IN p_nombre VARCHAR(80), IN p_costo DECIMAL(8,2), IN p_tiempo INT, IN p_activa TINYINT)
BEGIN
  IF EXISTS (SELECT 1 FROM zonas_delivery WHERE nombre = p_nombre AND id_zona <> p_id_zona) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ya existe otra zona con ese nombre';
  END IF;
  UPDATE zonas_delivery
     SET nombre = p_nombre, costo_envio = p_costo, tiempo_estimado_min = p_tiempo, activa = p_activa
   WHERE id_zona = p_id_zona;
END$$

CREATE PROCEDURE sp_eliminar_zona(IN p_id_zona INT, OUT p_resultado INT)
BEGIN
  IF NOT EXISTS (SELECT 1 FROM zonas_delivery WHERE id_zona = p_id_zona) THEN
    SET p_resultado = 0;
  ELSEIF EXISTS (SELECT 1 FROM delivery WHERE id_zona = p_id_zona) THEN
    SET p_resultado = -1;
  ELSE
    DELETE FROM zonas_delivery WHERE id_zona = p_id_zona;
    SET p_resultado = 1;
  END IF;
END$$

-- ============================ PROMOCIONES =============================

-- p_solo_vigentes = 1: activas y dentro de su rango de fechas (lo que ve el cliente)
CREATE PROCEDURE sp_listar_promociones(IN p_solo_vigentes TINYINT)
BEGIN
  SELECT id_promocion, titulo, descripcion, tipo, valor, codigo, minimo_compra,
         fecha_inicio, fecha_fin, imagen, activa
    FROM promociones
   WHERE p_solo_vigentes = 0
      OR (activa = 1 AND CURDATE() BETWEEN fecha_inicio AND fecha_fin)
   ORDER BY fecha_fin DESC, id_promocion DESC;
END$$

CREATE PROCEDURE sp_obtener_promocion(IN p_id_promocion INT)
BEGIN
  SELECT id_promocion, titulo, descripcion, tipo, valor, codigo, minimo_compra,
         fecha_inicio, fecha_fin, imagen, activa
    FROM promociones WHERE id_promocion = p_id_promocion;
END$$

CREATE PROCEDURE sp_registrar_promocion(
  IN p_titulo VARCHAR(100), IN p_descripcion VARCHAR(300), IN p_tipo VARCHAR(10),
  IN p_valor DECIMAL(8,2), IN p_codigo VARCHAR(30), IN p_minimo DECIMAL(8,2),
  IN p_inicio DATE, IN p_fin DATE, IN p_imagen VARCHAR(255), IN p_activa TINYINT)
BEGIN
  IF EXISTS (SELECT 1 FROM promociones WHERE codigo = p_codigo) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ya existe una promoción con ese código';
  END IF;
  INSERT INTO promociones (titulo, descripcion, tipo, valor, codigo, minimo_compra, fecha_inicio, fecha_fin, imagen, activa)
  VALUES (p_titulo, p_descripcion, p_tipo, p_valor, p_codigo, p_minimo, p_inicio, p_fin, p_imagen, p_activa);
END$$

CREATE PROCEDURE sp_actualizar_promocion(
  IN p_id_promocion INT, IN p_titulo VARCHAR(100), IN p_descripcion VARCHAR(300), IN p_tipo VARCHAR(10),
  IN p_valor DECIMAL(8,2), IN p_codigo VARCHAR(30), IN p_minimo DECIMAL(8,2),
  IN p_inicio DATE, IN p_fin DATE, IN p_imagen VARCHAR(255), IN p_activa TINYINT)
BEGIN
  IF EXISTS (SELECT 1 FROM promociones WHERE codigo = p_codigo AND id_promocion <> p_id_promocion) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ya existe otra promoción con ese código';
  END IF;
  UPDATE promociones
     SET titulo = p_titulo, descripcion = p_descripcion, tipo = p_tipo, valor = p_valor, codigo = p_codigo,
         minimo_compra = p_minimo, fecha_inicio = p_inicio, fecha_fin = p_fin,
         imagen = COALESCE(p_imagen, imagen), activa = p_activa
   WHERE id_promocion = p_id_promocion;
END$$

CREATE PROCEDURE sp_eliminar_promocion(IN p_id_promocion INT)
BEGIN
  -- pedidos.id_promocion es ON DELETE SET NULL: los pedidos viejos conservan su descuento
  DELETE FROM promociones WHERE id_promocion = p_id_promocion;
END$$

-- Para mostrar el cupon en el carrito antes de confirmar. No modifica nada.
CREATE PROCEDURE sp_validar_cupon(IN p_codigo VARCHAR(30), IN p_subtotal DECIMAL(10,2))
BEGIN
  SELECT id_promocion, titulo, descripcion, tipo, valor, codigo, minimo_compra,
         fecha_inicio, fecha_fin, imagen, activa,
         CASE WHEN tipo = 'PORCENTAJE' THEN ROUND(p_subtotal * valor / 100, 2)
              ELSE LEAST(valor, p_subtotal) END AS descuento_calculado
    FROM promociones
   WHERE codigo = p_codigo AND activa = 1
     AND CURDATE() BETWEEN fecha_inicio AND fecha_fin
     AND p_subtotal >= minimo_compra;
END$$

-- ============================== INVENTARIO ==============================

CREATE PROCEDURE sp_listar_inventario(IN p_solo_bajo TINYINT, IN p_buscar VARCHAR(100))
BEGIN
  SELECT p.id_producto, p.nombre, c.nombre AS categoria, i.stock_actual, i.stock_minimo, i.unidad,
         (i.stock_actual <= i.stock_minimo) AS bajo
    FROM inventario i
    JOIN productos p ON p.id_producto = i.id_producto AND p.estado = 1
    JOIN categorias c ON c.id_categoria = p.id_categoria
   WHERE (p_solo_bajo = 0 OR i.stock_actual <= i.stock_minimo)
     AND (p_buscar IS NULL OR p_buscar = '' OR p.nombre LIKE CONCAT('%', p_buscar, '%'))
   ORDER BY (i.stock_actual <= i.stock_minimo) DESC, c.orden, p.nombre;
END$$

CREATE PROCEDURE sp_obtener_inventario(IN p_id_producto INT)
BEGIN
  SELECT p.id_producto, p.nombre, c.nombre AS categoria, i.stock_actual, i.stock_minimo, i.unidad,
         (i.stock_actual <= i.stock_minimo) AS bajo
    FROM inventario i
    JOIN productos p ON p.id_producto = i.id_producto
    JOIN categorias c ON c.id_categoria = p.id_categoria
   WHERE i.id_producto = p_id_producto;
END$$

-- ENTRADA suma, SALIDA resta (sin dejar el stock en negativo), AJUSTE fija el stock al valor indicado.
CREATE PROCEDURE sp_registrar_movimiento(
  IN p_id_producto INT, IN p_tipo VARCHAR(10), IN p_cantidad INT,
  IN p_motivo VARCHAR(150), IN p_id_usuario INT)
BEGIN
  DECLARE v_actual INT;
  DECLARE v_nuevo INT;

  SELECT stock_actual INTO v_actual FROM inventario WHERE id_producto = p_id_producto FOR UPDATE;
  IF v_actual IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El plato no tiene inventario registrado';
  END IF;
  IF p_cantidad < 0 OR (p_cantidad = 0 AND p_tipo <> 'AJUSTE') THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La cantidad debe ser mayor que cero';
  END IF;

  IF p_tipo = 'ENTRADA' THEN
    SET v_nuevo = v_actual + p_cantidad;
  ELSEIF p_tipo = 'SALIDA' THEN
    IF p_cantidad > v_actual THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La salida es mayor que el stock disponible';
    END IF;
    SET v_nuevo = v_actual - p_cantidad;
  ELSEIF p_tipo = 'AJUSTE' THEN
    SET v_nuevo = p_cantidad;
  ELSE
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tipo de movimiento no válido';
  END IF;

  UPDATE inventario SET stock_actual = v_nuevo WHERE id_producto = p_id_producto;
  INSERT INTO movimientos_inventario (id_producto, tipo, cantidad, stock_resultante, motivo, id_usuario)
  VALUES (p_id_producto, p_tipo, p_cantidad, v_nuevo, p_motivo, p_id_usuario);
END$$

CREATE PROCEDURE sp_actualizar_stock_minimo(IN p_id_producto INT, IN p_stock_minimo INT, IN p_unidad VARCHAR(20))
BEGIN
  UPDATE inventario SET stock_minimo = p_stock_minimo, unidad = p_unidad WHERE id_producto = p_id_producto;
END$$

CREATE PROCEDURE sp_listar_movimientos(IN p_id_producto INT, IN p_limite INT)
BEGIN
  SELECT m.id_movimiento, m.id_producto, p.nombre AS producto, m.tipo, m.cantidad, m.stock_resultante,
         m.motivo, m.id_pedido, m.id_usuario,
         CONCAT(u.nombres, ' ', u.apellidos) AS usuario, m.fecha
    FROM movimientos_inventario m
    JOIN productos p ON p.id_producto = m.id_producto
    LEFT JOIN usuarios u ON u.id_usuario = m.id_usuario
   WHERE p_id_producto IS NULL OR m.id_producto = p_id_producto
   ORDER BY m.fecha DESC, m.id_movimiento DESC
   LIMIT p_limite;
END$$

-- =============================== PEDIDOS ===============================
-- Estos procedimientos NO abren transaccion: la capa Java los llama todos
-- dentro de una misma transaccion (commit al final, rollback si algo falla).

CREATE PROCEDURE sp_crear_pedido(
  IN  p_id_usuario    INT,
  IN  p_modalidad     VARCHAR(10),
  IN  p_id_mesa       INT,
  IN  p_fecha_recojo  DATETIME,
  IN  p_observaciones VARCHAR(300),
  OUT p_id_pedido     INT,
  OUT p_codigo        VARCHAR(30))
BEGIN
  DECLARE v_estado_mesa VARCHAR(12);

  IF NOT EXISTS (SELECT 1 FROM usuarios u JOIN roles r ON r.id_rol = u.id_rol
                  WHERE u.id_usuario = p_id_usuario AND u.estado = 1 AND r.nombre = 'USUARIO') THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tu cuenta no puede realizar pedidos';
  END IF;

  IF p_modalidad = 'MESA' THEN
    SELECT estado INTO v_estado_mesa FROM mesas WHERE id_mesa = p_id_mesa FOR UPDATE;
    IF v_estado_mesa IS NULL OR v_estado_mesa <> 'DISPONIBLE' THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La mesa elegida ya no está disponible';
    END IF;
    UPDATE mesas SET estado = 'OCUPADA' WHERE id_mesa = p_id_mesa;
  END IF;

  -- La capa Java valida que la hora de recojo sea futura y este dentro del horario de atencion
  IF p_modalidad = 'RECOJO' AND p_fecha_recojo IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Indica la hora de recojo';
  END IF;

  INSERT INTO pedidos (codigo, id_usuario, modalidad, id_mesa, fecha_recojo, observaciones)
  VALUES (CONCAT('TMP', UUID_SHORT()), p_id_usuario, p_modalidad,
          IF(p_modalidad = 'MESA', p_id_mesa, NULL),
          IF(p_modalidad = 'RECOJO', p_fecha_recojo, NULL),
          p_observaciones);
  SET p_id_pedido = LAST_INSERT_ID();
  SET p_codigo = CONCAT('SF-', LPAD(p_id_pedido, 6, '0'));
  UPDATE pedidos SET codigo = p_codigo WHERE id_pedido = p_id_pedido;

  INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario)
  VALUES (p_id_pedido, 'PENDIENTE', p_id_usuario, 'Pedido registrado');
END$$

-- El precio sale SIEMPRE de la base de datos, nunca de lo que mande el navegador.
CREATE PROCEDURE sp_agregar_detalle_pedido(IN p_id_pedido INT, IN p_id_producto INT, IN p_cantidad INT)
BEGIN
  DECLARE v_nombre VARCHAR(100);
  DECLARE v_precio DECIMAL(10,2);
  DECLARE v_tiene_stock INT DEFAULT 0;
  DECLARE v_stock INT;

  IF p_cantidad < 1 OR p_cantidad > 50 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La cantidad por plato debe estar entre 1 y 50';
  END IF;

  SELECT p.nombre, p.precio INTO v_nombre, v_precio
    FROM productos p
    JOIN categorias c ON c.id_categoria = p.id_categoria
   WHERE p.id_producto = p_id_producto AND p.estado = 1 AND p.disponible = 1 AND c.estado = 1;
  IF v_nombre IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Uno de los platos ya no está disponible';
  END IF;

  SELECT COUNT(*) INTO v_tiene_stock FROM inventario WHERE id_producto = p_id_producto;
  IF v_tiene_stock > 0 THEN
    UPDATE inventario SET stock_actual = stock_actual - p_cantidad
     WHERE id_producto = p_id_producto AND stock_actual >= p_cantidad;
    IF ROW_COUNT() = 0 THEN
      SET @msg = CONCAT('No hay stock suficiente de ', v_nombre);
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = @msg;
    END IF;
    SELECT stock_actual INTO v_stock FROM inventario WHERE id_producto = p_id_producto;
    INSERT INTO movimientos_inventario (id_producto, tipo, cantidad, stock_resultante, motivo, id_pedido)
    VALUES (p_id_producto, 'SALIDA', p_cantidad, v_stock, 'Venta', p_id_pedido);
  END IF;

  INSERT INTO detalle_pedido (id_pedido, id_producto, nombre_producto, precio_unitario, cantidad, subtotal)
  VALUES (p_id_pedido, p_id_producto, v_nombre, v_precio, p_cantidad, v_precio * p_cantidad);
END$$

CREATE PROCEDURE sp_recalcular_total(IN p_id_pedido INT)
BEGIN
  UPDATE pedidos p
     SET p.subtotal = (SELECT COALESCE(SUM(d.subtotal), 0) FROM detalle_pedido d WHERE d.id_pedido = p.id_pedido),
         p.total = GREATEST(0,
                     (SELECT COALESCE(SUM(d.subtotal), 0) FROM detalle_pedido d WHERE d.id_pedido = p.id_pedido)
                     - p.descuento + p.costo_envio)
   WHERE p.id_pedido = p_id_pedido;
END$$

CREATE PROCEDURE sp_registrar_delivery(
  IN p_id_pedido  INT,
  IN p_id_zona    INT,
  IN p_direccion  VARCHAR(200),
  IN p_referencia VARCHAR(200),
  IN p_telefono   VARCHAR(15))
BEGIN
  DECLARE v_costo DECIMAL(8,2);
  SELECT costo_envio INTO v_costo FROM zonas_delivery WHERE id_zona = p_id_zona AND activa = 1;
  IF v_costo IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La zona de reparto elegida no está disponible';
  END IF;
  INSERT INTO delivery (id_pedido, id_zona, direccion, referencia, telefono, costo_envio)
  VALUES (p_id_pedido, p_id_zona, p_direccion, p_referencia, p_telefono, v_costo);
  UPDATE pedidos SET costo_envio = v_costo WHERE id_pedido = p_id_pedido;
  CALL sp_recalcular_total(p_id_pedido);
END$$

CREATE PROCEDURE sp_aplicar_cupon(IN p_id_pedido INT, IN p_codigo VARCHAR(30))
BEGIN
  DECLARE v_subtotal DECIMAL(10,2);
  DECLARE v_id INT;
  DECLARE v_tipo VARCHAR(10);
  DECLARE v_valor DECIMAL(8,2);
  DECLARE v_minimo DECIMAL(8,2);
  DECLARE v_desc DECIMAL(10,2);

  SELECT COALESCE(SUM(subtotal), 0) INTO v_subtotal FROM detalle_pedido WHERE id_pedido = p_id_pedido;

  SELECT id_promocion, tipo, valor, minimo_compra INTO v_id, v_tipo, v_valor, v_minimo
    FROM promociones
   WHERE codigo = p_codigo AND activa = 1 AND CURDATE() BETWEEN fecha_inicio AND fecha_fin;
  IF v_id IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El cupón no existe o ya no está vigente';
  END IF;
  IF v_subtotal < v_minimo THEN
    SET @msg = CONCAT('El cupón requiere una compra mínima de S/ ', FORMAT(v_minimo, 2));
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = @msg;
  END IF;

  IF v_tipo = 'PORCENTAJE' THEN
    SET v_desc = ROUND(v_subtotal * v_valor / 100, 2);
  ELSE
    SET v_desc = LEAST(v_valor, v_subtotal);
  END IF;

  UPDATE pedidos SET id_promocion = v_id, descuento = v_desc WHERE id_pedido = p_id_pedido;
  CALL sp_recalcular_total(p_id_pedido);
END$$

-- Pago SIMULADO. Tarjeta, Yape y Plin quedan PAGADO al instante; Efectivo queda
-- PENDIENTE hasta que el pedido se entrega.
CREATE PROCEDURE sp_registrar_pago(
  IN  p_id_pedido  INT,
  IN  p_metodo     VARCHAR(10),
  IN  p_referencia VARCHAR(60),
  OUT p_codigo     VARCHAR(40),
  OUT p_estado     VARCHAR(10))
BEGIN
  DECLARE v_total DECIMAL(10,2);
  DECLARE v_id_pago INT;

  SELECT total INTO v_total FROM pedidos WHERE id_pedido = p_id_pedido;
  SET p_estado = IF(p_metodo = 'EFECTIVO', 'PENDIENTE', 'PAGADO');

  INSERT INTO pagos (id_pedido, metodo, importe, estado, codigo_operacion, referencia, fecha_pago)
  VALUES (p_id_pedido, p_metodo, v_total, p_estado, CONCAT('TMP', UUID_SHORT()), p_referencia,
          IF(p_estado = 'PAGADO', NOW(), NULL));
  SET v_id_pago = LAST_INSERT_ID();

  SET p_codigo = CONCAT('SIM-', LEFT(p_metodo, 3), '-', LPAD(v_id_pago, 6, '0'), '-',
                        UPPER(SUBSTRING(MD5(CONCAT(UUID_SHORT(), RAND())), 1, 4)));
  UPDATE pagos SET codigo_operacion = p_codigo WHERE id_pago = v_id_pago;
END$$

-- Columnas comunes de las listas de pedidos (cliente, trabajador y administrador)
CREATE PROCEDURE sp_listar_pedidos_usuario(IN p_id_usuario INT)
BEGIN
  SELECT p.id_pedido, p.codigo, p.id_usuario, CONCAT(u.nombres, ' ', u.apellidos) AS cliente,
         u.telefono AS telefono_cliente, p.modalidad, p.estado, p.subtotal, p.descuento,
         p.costo_envio, p.total, p.fecha_pedido, p.fecha_actualizacion, p.fecha_recojo,
         m.numero AS numero_mesa, pg.metodo AS metodo_pago, pg.estado AS estado_pago,
         (SELECT COALESCE(SUM(d.cantidad), 0) FROM detalle_pedido d WHERE d.id_pedido = p.id_pedido) AS items
    FROM pedidos p
    JOIN usuarios u ON u.id_usuario = p.id_usuario
    LEFT JOIN mesas m ON m.id_mesa = p.id_mesa
    LEFT JOIN pagos pg ON pg.id_pedido = p.id_pedido
   WHERE p.id_usuario = p_id_usuario
   ORDER BY p.fecha_pedido DESC, p.id_pedido DESC;
END$$

-- p_grupo: POR_ATENDER (pendiente, confirmado) | EN_CURSO (en preparacion, listo, en camino)
--          | FINALIZADOS (entregado, cancelado) | NULL = todos
CREATE PROCEDURE sp_listar_pedidos(
  IN p_grupo     VARCHAR(12),
  IN p_estado    VARCHAR(15),
  IN p_modalidad VARCHAR(10),
  IN p_desde     DATE,
  IN p_hasta     DATE,
  IN p_buscar    VARCHAR(80))
BEGIN
  SELECT p.id_pedido, p.codigo, p.id_usuario, CONCAT(u.nombres, ' ', u.apellidos) AS cliente,
         u.telefono AS telefono_cliente, p.modalidad, p.estado, p.subtotal, p.descuento,
         p.costo_envio, p.total, p.fecha_pedido, p.fecha_actualizacion, p.fecha_recojo,
         m.numero AS numero_mesa, pg.metodo AS metodo_pago, pg.estado AS estado_pago,
         (SELECT COALESCE(SUM(d.cantidad), 0) FROM detalle_pedido d WHERE d.id_pedido = p.id_pedido) AS items
    FROM pedidos p
    JOIN usuarios u ON u.id_usuario = p.id_usuario
    LEFT JOIN mesas m ON m.id_mesa = p.id_mesa
    LEFT JOIN pagos pg ON pg.id_pedido = p.id_pedido
   WHERE (p_grupo IS NULL OR p_grupo = ''
          OR (p_grupo = 'POR_ATENDER' AND p.estado IN ('PENDIENTE','CONFIRMADO'))
          OR (p_grupo = 'EN_CURSO' AND p.estado IN ('EN_PREPARACION','LISTO','EN_CAMINO'))
          OR (p_grupo = 'FINALIZADOS' AND p.estado IN ('ENTREGADO','CANCELADO')))
     AND (p_estado IS NULL OR p_estado = '' OR p.estado = p_estado)
     AND (p_modalidad IS NULL OR p_modalidad = '' OR p.modalidad = p_modalidad)
     AND (p_desde IS NULL OR p.fecha_pedido >= p_desde)
     AND (p_hasta IS NULL OR p.fecha_pedido < DATE_ADD(p_hasta, INTERVAL 1 DAY))
     AND (p_buscar IS NULL OR p_buscar = '' OR p.codigo LIKE CONCAT('%', p_buscar, '%')
          OR u.nombres LIKE CONCAT('%', p_buscar, '%') OR u.apellidos LIKE CONCAT('%', p_buscar, '%'))
   ORDER BY
     CASE WHEN p_grupo IN ('POR_ATENDER', 'EN_CURSO') THEN p.fecha_pedido END ASC,
     p.fecha_pedido DESC
   LIMIT 500;
END$$

CREATE PROCEDURE sp_obtener_pedido(IN p_id_pedido INT)
BEGIN
  SELECT p.id_pedido, p.codigo, p.id_usuario, u.nombres, u.apellidos, u.correo, u.telefono AS telefono_cliente,
         p.modalidad, p.estado, p.subtotal, p.descuento, p.costo_envio, p.total,
         p.id_promocion, pr.codigo AS codigo_cupon, p.id_mesa, m.numero AS numero_mesa, m.capacidad AS capacidad_mesa,
         p.fecha_recojo, p.observaciones, p.fecha_pedido, p.fecha_actualizacion,
         pg.id_pago, pg.metodo AS metodo_pago, pg.estado AS estado_pago, pg.codigo_operacion,
         pg.referencia AS referencia_pago, pg.fecha_pago,
         d.id_zona, z.nombre AS zona, d.direccion, d.referencia AS referencia_entrega,
         d.telefono AS telefono_entrega, d.fecha_salida, d.fecha_entrega,
         z.tiempo_estimado_min
    FROM pedidos p
    JOIN usuarios u ON u.id_usuario = p.id_usuario
    LEFT JOIN promociones pr ON pr.id_promocion = p.id_promocion
    LEFT JOIN mesas m ON m.id_mesa = p.id_mesa
    LEFT JOIN pagos pg ON pg.id_pedido = p.id_pedido
    LEFT JOIN delivery d ON d.id_pedido = p.id_pedido
    LEFT JOIN zonas_delivery z ON z.id_zona = d.id_zona
   WHERE p.id_pedido = p_id_pedido;
END$$

CREATE PROCEDURE sp_listar_detalle_pedido(IN p_id_pedido INT)
BEGIN
  SELECT d.id_detalle, d.id_pedido, d.id_producto, d.nombre_producto, d.precio_unitario,
         d.cantidad, d.subtotal, pr.imagen
    FROM detalle_pedido d
    LEFT JOIN productos pr ON pr.id_producto = d.id_producto
   WHERE d.id_pedido = p_id_pedido
   ORDER BY d.id_detalle;
END$$

CREATE PROCEDURE sp_listar_historial_pedido(IN p_id_pedido INT)
BEGIN
  SELECT h.id_historial, h.id_pedido, h.estado, h.comentario, h.fecha,
         CONCAT(u.nombres, ' ', u.apellidos) AS usuario
    FROM historial_estados h
    LEFT JOIN usuarios u ON u.id_usuario = h.id_usuario
   WHERE h.id_pedido = p_id_pedido
   ORDER BY h.fecha, h.id_historial;
END$$

-- Aplica el cambio de estado y sus consecuencias (mesa, pago, stock, delivery).
-- Que transicion esta permitida lo decide la capa Java (EstadoPedido); aqui solo se
-- protege lo irreversible: un pedido ENTREGADO o CANCELADO ya no cambia.
CREATE PROCEDURE sp_cambiar_estado_pedido(
  IN p_id_pedido  INT,
  IN p_estado     VARCHAR(15),
  IN p_id_usuario INT,
  IN p_comentario VARCHAR(200))
BEGIN
  DECLARE v_actual VARCHAR(15);
  DECLARE v_modalidad VARCHAR(10);
  DECLARE v_mesa INT;

  SELECT estado, modalidad, id_mesa INTO v_actual, v_modalidad, v_mesa
    FROM pedidos WHERE id_pedido = p_id_pedido FOR UPDATE;
  IF v_actual IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El pedido no existe';
  END IF;
  IF v_actual IN ('ENTREGADO', 'CANCELADO') THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El pedido ya está finalizado y no puede cambiar de estado';
  END IF;
  IF p_estado = 'EN_CAMINO' AND v_modalidad <> 'DELIVERY' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Solo los pedidos de delivery pasan a "En camino"';
  END IF;

  UPDATE pedidos SET estado = p_estado WHERE id_pedido = p_id_pedido;
  INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario)
  VALUES (p_id_pedido, p_estado, p_id_usuario, p_comentario);

  IF p_estado = 'EN_CAMINO' THEN
    UPDATE delivery SET fecha_salida = NOW() WHERE id_pedido = p_id_pedido;
  END IF;

  IF p_estado = 'ENTREGADO' THEN
    UPDATE delivery SET fecha_entrega = NOW() WHERE id_pedido = p_id_pedido;
    UPDATE pagos SET estado = 'PAGADO', fecha_pago = COALESCE(fecha_pago, NOW())
     WHERE id_pedido = p_id_pedido AND estado = 'PENDIENTE';
    IF v_mesa IS NOT NULL THEN
      UPDATE mesas SET estado = 'DISPONIBLE' WHERE id_mesa = v_mesa AND estado = 'OCUPADA';
    END IF;
  END IF;

  IF p_estado = 'CANCELADO' THEN
    -- El stock vuelve a la carta
    UPDATE inventario i
      JOIN detalle_pedido d ON d.id_producto = i.id_producto AND d.id_pedido = p_id_pedido
       SET i.stock_actual = i.stock_actual + d.cantidad;
    INSERT INTO movimientos_inventario (id_producto, tipo, cantidad, stock_resultante, motivo, id_pedido, id_usuario)
    SELECT d.id_producto, 'ENTRADA', d.cantidad, i.stock_actual, 'Pedido cancelado', p_id_pedido, p_id_usuario
      FROM detalle_pedido d
      JOIN inventario i ON i.id_producto = d.id_producto
     WHERE d.id_pedido = p_id_pedido;
    UPDATE pagos SET estado = 'ANULADO' WHERE id_pedido = p_id_pedido AND estado <> 'ANULADO';
    IF v_mesa IS NOT NULL THEN
      UPDATE mesas SET estado = 'DISPONIBLE' WHERE id_mesa = v_mesa AND estado = 'OCUPADA';
    END IF;
  END IF;
END$$

-- ================================ PAGOS ================================

CREATE PROCEDURE sp_listar_pagos(
  IN p_metodo VARCHAR(10), IN p_estado VARCHAR(10), IN p_desde DATE, IN p_hasta DATE)
BEGIN
  SELECT pg.id_pago, pg.id_pedido, p.codigo AS codigo_pedido,
         CONCAT(u.nombres, ' ', u.apellidos) AS cliente, pg.metodo, pg.importe, pg.estado,
         pg.codigo_operacion, pg.referencia, pg.fecha_registro, pg.fecha_pago
    FROM pagos pg
    JOIN pedidos p ON p.id_pedido = pg.id_pedido
    JOIN usuarios u ON u.id_usuario = p.id_usuario
   WHERE (p_metodo IS NULL OR p_metodo = '' OR pg.metodo = p_metodo)
     AND (p_estado IS NULL OR p_estado = '' OR pg.estado = p_estado)
     AND (p_desde IS NULL OR pg.fecha_registro >= p_desde)
     AND (p_hasta IS NULL OR pg.fecha_registro < DATE_ADD(p_hasta, INTERVAL 1 DAY))
   ORDER BY pg.fecha_registro DESC, pg.id_pago DESC
   LIMIT 500;
END$$

CREATE PROCEDURE sp_actualizar_estado_pago(IN p_id_pago INT, IN p_estado VARCHAR(10))
BEGIN
  UPDATE pagos
     SET estado = p_estado,
         fecha_pago = CASE WHEN p_estado = 'PAGADO' THEN COALESCE(fecha_pago, NOW()) ELSE fecha_pago END
   WHERE id_pago = p_id_pago;
END$$

-- =============================== DELIVERY ===============================

CREATE PROCEDURE sp_listar_delivery(IN p_id_zona INT, IN p_activos TINYINT)
BEGIN
  SELECT p.id_pedido, p.codigo, CONCAT(u.nombres, ' ', u.apellidos) AS cliente,
         d.direccion, d.referencia, d.telefono, z.nombre AS zona, d.costo_envio,
         p.estado, p.total, p.fecha_pedido, d.fecha_salida, d.fecha_entrega
    FROM delivery d
    JOIN pedidos p ON p.id_pedido = d.id_pedido
    JOIN usuarios u ON u.id_usuario = p.id_usuario
    JOIN zonas_delivery z ON z.id_zona = d.id_zona
   WHERE (p_id_zona IS NULL OR d.id_zona = p_id_zona)
     AND (p_activos = 0 OR p.estado NOT IN ('ENTREGADO', 'CANCELADO'))
   ORDER BY p.fecha_pedido DESC
   LIMIT 300;
END$$

-- ====================== DASHBOARD Y REPORTES ======================

CREATE PROCEDURE sp_dashboard_resumen()
BEGIN
  SELECT
    (SELECT COUNT(*) FROM usuarios u JOIN roles r ON r.id_rol = u.id_rol WHERE r.nombre = 'USUARIO')      AS total_usuarios,
    (SELECT COUNT(*) FROM usuarios u JOIN roles r ON r.id_rol = u.id_rol WHERE r.nombre = 'TRABAJADOR')   AS total_trabajadores,
    (SELECT COUNT(*) FROM pedidos WHERE DATE(fecha_pedido) = CURDATE())                                  AS pedidos_hoy,
    (SELECT COUNT(*) FROM pedidos WHERE estado = 'PENDIENTE')                                            AS pedidos_pendientes,
    (SELECT COUNT(*) FROM pedidos WHERE estado IN ('CONFIRMADO','EN_PREPARACION','LISTO','EN_CAMINO'))   AS pedidos_en_curso,
    (SELECT COUNT(*) FROM pedidos WHERE estado = 'ENTREGADO')                                            AS pedidos_completados,
    (SELECT COALESCE(SUM(importe), 0) FROM pagos WHERE estado = 'PAGADO')                                AS ingresos,
    (SELECT COALESCE(SUM(importe), 0) FROM pagos WHERE estado = 'PAGADO' AND DATE(fecha_pago) = CURDATE()) AS ingresos_hoy,
    (SELECT COUNT(*) FROM productos WHERE estado = 1 AND disponible = 1)                                 AS productos_disponibles,
    (SELECT COUNT(*) FROM inventario i JOIN productos p ON p.id_producto = i.id_producto
      WHERE p.estado = 1 AND i.stock_actual <= i.stock_minimo)                                           AS productos_poco_stock;
END$$

CREATE PROCEDURE sp_listar_poco_stock(IN p_limite INT)
BEGIN
  SELECT p.id_producto, p.nombre, c.nombre AS categoria, i.stock_actual, i.stock_minimo, i.unidad,
         (i.stock_actual <= i.stock_minimo) AS bajo
    FROM inventario i
    JOIN productos p ON p.id_producto = i.id_producto AND p.estado = 1
    JOIN categorias c ON c.id_categoria = p.id_categoria
   WHERE i.stock_actual <= i.stock_minimo
   ORDER BY i.stock_actual, p.nombre
   LIMIT p_limite;
END$$

CREATE PROCEDURE sp_reporte_resumen(IN p_desde DATE, IN p_hasta DATE)
BEGIN
  SELECT COUNT(*) AS pedidos,
         COALESCE(SUM(CASE WHEN estado <> 'CANCELADO' THEN total END), 0) AS ventas,
         COALESCE(AVG(CASE WHEN estado <> 'CANCELADO' THEN total END), 0) AS ticket_promedio,
         COALESCE(SUM(estado = 'CANCELADO'), 0) AS cancelados,
         COALESCE(SUM(estado = 'ENTREGADO'), 0) AS entregados
    FROM pedidos
   WHERE fecha_pedido >= p_desde AND fecha_pedido < DATE_ADD(p_hasta, INTERVAL 1 DAY);
END$$

CREATE PROCEDURE sp_reporte_ventas_diarias(IN p_desde DATE, IN p_hasta DATE)
BEGIN
  SELECT DATE(fecha_pedido) AS fecha, COUNT(*) AS pedidos, COALESCE(SUM(total), 0) AS ventas
    FROM pedidos
   WHERE estado <> 'CANCELADO'
     AND fecha_pedido >= p_desde AND fecha_pedido < DATE_ADD(p_hasta, INTERVAL 1 DAY)
   GROUP BY DATE(fecha_pedido)
   ORDER BY fecha;
END$$

CREATE PROCEDURE sp_reporte_top_productos(IN p_desde DATE, IN p_hasta DATE, IN p_limite INT)
BEGIN
  SELECT d.nombre_producto AS producto, SUM(d.cantidad) AS unidades, SUM(d.subtotal) AS monto
    FROM detalle_pedido d
    JOIN pedidos p ON p.id_pedido = d.id_pedido
   WHERE p.estado <> 'CANCELADO'
     AND p.fecha_pedido >= p_desde AND p.fecha_pedido < DATE_ADD(p_hasta, INTERVAL 1 DAY)
   GROUP BY d.nombre_producto
   ORDER BY unidades DESC, monto DESC
   LIMIT p_limite;
END$$

CREATE PROCEDURE sp_reporte_por_modalidad(IN p_desde DATE, IN p_hasta DATE)
BEGIN
  SELECT modalidad, COUNT(*) AS pedidos, COALESCE(SUM(total), 0) AS ventas
    FROM pedidos
   WHERE estado <> 'CANCELADO'
     AND fecha_pedido >= p_desde AND fecha_pedido < DATE_ADD(p_hasta, INTERVAL 1 DAY)
   GROUP BY modalidad
   ORDER BY ventas DESC;
END$$

CREATE PROCEDURE sp_reporte_por_metodo(IN p_desde DATE, IN p_hasta DATE)
BEGIN
  SELECT pg.metodo, COUNT(*) AS pagos, COALESCE(SUM(pg.importe), 0) AS monto
    FROM pagos pg
    JOIN pedidos p ON p.id_pedido = pg.id_pedido
   WHERE pg.estado = 'PAGADO'
     AND p.fecha_pedido >= p_desde AND p.fecha_pedido < DATE_ADD(p_hasta, INTERVAL 1 DAY)
   GROUP BY pg.metodo
   ORDER BY monto DESC;
END$$

CREATE PROCEDURE sp_reporte_por_categoria(IN p_desde DATE, IN p_hasta DATE)
BEGIN
  SELECT c.nombre AS categoria, SUM(d.cantidad) AS unidades, SUM(d.subtotal) AS monto
    FROM detalle_pedido d
    JOIN pedidos p ON p.id_pedido = d.id_pedido
    JOIN productos pr ON pr.id_producto = d.id_producto
    JOIN categorias c ON c.id_categoria = pr.id_categoria
   WHERE p.estado <> 'CANCELADO'
     AND p.fecha_pedido >= p_desde AND p.fecha_pedido < DATE_ADD(p_hasta, INTERVAL 1 DAY)
   GROUP BY c.nombre
   ORDER BY monto DESC;
END$$

-- ====================== CONFIGURACION Y CONTACTO ======================

CREATE PROCEDURE sp_listar_configuracion()
BEGIN
  SELECT clave, valor, descripcion FROM configuracion ORDER BY clave;
END$$

CREATE PROCEDURE sp_guardar_configuracion(IN p_clave VARCHAR(40), IN p_valor VARCHAR(300))
BEGIN
  UPDATE configuracion SET valor = p_valor WHERE clave = p_clave;
END$$

CREATE PROCEDURE sp_registrar_mensaje(
  IN p_nombre VARCHAR(100), IN p_correo VARCHAR(120), IN p_telefono VARCHAR(15),
  IN p_asunto VARCHAR(120), IN p_mensaje VARCHAR(1000))
BEGIN
  INSERT INTO mensajes_contacto (nombre, correo, telefono, asunto, mensaje)
  VALUES (p_nombre, p_correo, p_telefono, p_asunto, p_mensaje);
END$$

CREATE PROCEDURE sp_listar_mensajes()
BEGIN
  SELECT id_mensaje, nombre, correo, telefono, asunto, mensaje, leido, fecha
    FROM mensajes_contacto ORDER BY leido, fecha DESC LIMIT 200;
END$$

CREATE PROCEDURE sp_marcar_mensaje_leido(IN p_id_mensaje INT, IN p_leido TINYINT)
BEGIN
  UPDATE mensajes_contacto SET leido = p_leido WHERE id_mensaje = p_id_mensaje;
END$$

CREATE PROCEDURE sp_eliminar_mensaje(IN p_id_mensaje INT)
BEGIN
  DELETE FROM mensajes_contacto WHERE id_mensaje = p_id_mensaje;
END$$

DELIMITER ;

-- ---------------------------------------------------------------------
--  DATOS INICIALES
-- ---------------------------------------------------------------------
USE BD_SABOR_FAMILIA;
SET NAMES utf8mb4;

INSERT INTO roles (id_rol, nombre) VALUES (1, 'ADMINISTRADOR'), (2, 'TRABAJADOR'), (3, 'USUARIO');

-- Contrasenas: Admin123* / Trabajador123* / Cliente123*  (hash PBKDF2-SHA256, 120000 iteraciones)
INSERT INTO usuarios (id_usuario, id_rol, nombres, apellidos, correo, clave, telefono, estado, fecha_registro) VALUES
 (1, 1, 'Marcela', 'Quispe Rojas', 'admin@saborfamilia.pe', 'pbkdf2$120000$c2Ytc2FsdC1hZG1pbi0wMDAx$la2EYuKp+7OsBU5g3PNrWJVNJdUGFsu2ZujC/+cr7yk=', '987654321', 1, NOW() - INTERVAL 60 DAY),
 (2, 2, 'Jorge', 'Salazar Díaz', 'trabajador@saborfamilia.pe', 'pbkdf2$120000$c2Ytc2FsdC10cmFiLTAwMDAx$jiSNEdoegeFOYoSFVttp3GymQ7ajYiLVhq68frEdEI0=', '986543210', 1, NOW() - INTERVAL 50 DAY),
 (3, 2, 'Rosa', 'Cárdenas Vela', 'rosa.cardenas@saborfamilia.pe', 'pbkdf2$120000$c2Ytc2FsdC10cmFiLTAwMDAx$jiSNEdoegeFOYoSFVttp3GymQ7ajYiLVhq68frEdEI0=', '985432109', 1, NOW() - INTERVAL 45 DAY),
 (4, 3, 'Camila', 'Torres Huamán', 'cliente@saborfamilia.pe', 'pbkdf2$120000$c2Ytc2FsdC1jbGktMDAwMDAx$89PGdwc5lhhMB15cUbQO4/rQyO9H5PzsdyTEG1sNHGw=', '984321098', 1, NOW() - INTERVAL 30 DAY),
 (5, 3, 'Luis', 'Ramírez Paredes', 'luis.ramirez@correo.pe', 'pbkdf2$120000$c2Ytc2FsdC1jbGktMDAwMDAx$89PGdwc5lhhMB15cUbQO4/rQyO9H5PzsdyTEG1sNHGw=', '983210987', 1, NOW() - INTERVAL 20 DAY),
 (6, 3, 'Andrea', 'Flores Medina', 'andrea.flores@correo.pe', 'pbkdf2$120000$c2Ytc2FsdC1jbGktMDAwMDAx$89PGdwc5lhhMB15cUbQO4/rQyO9H5PzsdyTEG1sNHGw=', '982109876', 1, NOW() - INTERVAL 12 DAY);

INSERT INTO trabajadores (id_usuario, dni, turno, fecha_ingreso, observaciones) VALUES
 (2, '45871236', 'COMPLETO', CURDATE() - INTERVAL 400 DAY, 'Atiende el panel de pedidos en horario de almuerzo y cena'),
 (3, '47125896', 'TARDE', CURDATE() - INTERVAL 200 DAY, NULL);

INSERT INTO configuracion (clave, valor, descripcion) VALUES
 ('nombre_restaurante', 'Sabor & Familia', 'Nombre del restaurante'),
 ('eslogan', 'La sazón de casa, servida en familia', 'Frase que acompaña al logotipo'),
 ('telefono', '(01) 555-0123', 'Teléfono de atención'),
 ('whatsapp', '999888777', 'Número de WhatsApp (sin espacios)'),
 ('correo', 'hola@saborfamilia.pe', 'Correo de contacto'),
 ('direccion', 'Av. Los Olivos 245, Lima, Perú', 'Dirección del local'),
 ('horario_texto', 'Lunes a domingo, de 11:00 a 22:00', 'Horario que se muestra en la web'),
 ('hora_apertura', '11:00', 'Hora de apertura (HH:mm), limita la hora de recojo'),
 ('hora_cierre', '22:00', 'Hora de cierre (HH:mm), limita la hora de recojo'),
 ('minutos_minimos_recojo', '30', 'Minutos mínimos entre el pedido y el recojo'),
 ('pedido_minimo_delivery', '25.00', 'Monto mínimo (S/) para pedidos con delivery');


INSERT INTO categorias (id_categoria, nombre, descripcion, imagen, orden) VALUES
 (1, 'Entradas', 'Para abrir el apetito: clásicos peruanos para compartir.', 'img/categorias/entradas.jpg', 1),
 (2, 'Sopas', 'Caldos y chupes caseros, reconfortantes y bien servidos.', 'img/categorias/sopas.jpg', 2),
 (3, 'Platos criollos', 'La sazón de casa: guisos y salteados de siempre.', 'img/categorias/platos-criollos.jpg', 3),
 (4, 'Carnes y parrillas', 'Cortes jugosos y pollo a la brasa con guarniciones.', 'img/categorias/carnes-y-parrillas.jpg', 4),
 (5, 'Pastas', 'Tallarines a la peruana y recetas italianas con toque criollo.', 'img/categorias/pastas.jpg', 5),
 (6, 'Pescados y mariscos', 'Pesca fresca del día, de la costa a tu mesa.', 'img/categorias/pescados-y-mariscos.jpg', 6),
 (7, 'Bebidas', 'Refrescos, chicha y jugos para acompañar.', 'img/categorias/bebidas.jpg', 7),
 (8, 'Postres', 'El final dulce que no puede faltar.', 'img/categorias/postres.jpg', 8),
 (9, 'Combos familiares', 'Porciones generosas para compartir en familia.', 'img/categorias/combos-familiares.jpg', 9);

INSERT INTO productos (id_producto, id_categoria, nombre, descripcion, precio, imagen, disponible, destacado) VALUES
 (1, 1, 'Papa a la huancaína', 'Papas sancochadas bañadas en crema de ají amarillo, queso fresco y galleta de soda.', 16.00, 'img/platos/entradas/papa-a-la-huancaina.jpg', 1, 0),
 (2, 1, 'Causa limeña', 'Capas de papa amarilla sazonada con limón y ají, rellena de pollo y palta.', 18.00, 'img/platos/entradas/causa-limena.jpg', 1, 1),
 (3, 1, 'Anticuchos de corazón', 'Brochetas de corazón de res marinadas en ají panca, con papa dorada y choclo.', 24.00, 'img/platos/entradas/anticuchos-de-corazon.jpg', 1, 1),
 (4, 1, 'Choritos a la chalaca', 'Choros frescos cubiertos con salsa criolla de cebolla, tomate, ají y limón.', 26.00, 'img/platos/entradas/choritos-a-la-chalaca.jpg', 1, 0),
 (5, 1, 'Tequeños (8 unidades)', 'Crujientes rollitos de masa wantán rellenos de queso, con guacamole.', 20.00, 'img/platos/entradas/tequenos-8-unidades.jpg', 1, 0),
 (6, 2, 'Caldo de gallina', 'Caldo tradicional con fideos, huevo, papa y presa de gallina de corral.', 18.00, 'img/platos/sopas/caldo-de-gallina.jpg', 1, 0),
 (7, 2, 'Chupe de camarones', 'Chupe arequipeño con camarones, choclo, habas, queso y huevo escalfado.', 38.00, 'img/platos/sopas/chupe-de-camarones.jpg', 1, 1),
 (8, 2, 'Parihuela', 'Sopa marina picante con pescado, mariscos y un toque de ají panca.', 42.00, 'img/platos/sopas/parihuela.jpg', 1, 0),
 (9, 2, 'Sopa criolla', 'Sopa de carne con fideos, huevo y leche, sazonada con ají panca.', 20.00, 'img/platos/sopas/sopa-criolla.jpg', 1, 0),
 (10, 3, 'Lomo saltado', 'Trozos de lomo fino salteados al wok con cebolla, tomate y ají amarillo, con papas fritas y arroz.', 28.00, 'img/platos/platos-criollos/lomo-saltado.jpg', 1, 1),
 (11, 3, 'Ají de gallina', 'Pechuga deshilachada en cremosa salsa de ají amarillo, con arroz, papa y aceituna.', 22.00, 'img/platos/platos-criollos/aji-de-gallina.jpg', 1, 1),
 (12, 3, 'Arroz tapado', 'Arroz moldeado en capas de arroz graneado con relleno jugoso de carne sazonada, aceitunas, pasas y huevo, acompañado de plátano frito.', 20.00, 'img/platos/platos-criollos/arroz-tapado.jpg', 1, 1),
 (13, 3, 'Seco de res con frejoles', 'Guiso de res al culantro, acompañado de frejoles canarios y arroz.', 26.00, 'img/platos/platos-criollos/seco-de-res-con-frejoles.jpg', 1, 0),
 (14, 3, 'Tacu tacu con lomo', 'Tacu tacu de frejoles y arroz coronado con lomo saltado y huevo frito.', 30.00, 'img/platos/platos-criollos/tacu-tacu-con-lomo.jpg', 1, 0),
 (15, 3, 'Rocoto relleno arequipeño', 'Rocoto arequipeño relleno de carne molida sazonada, cubierto con queso gratinado y acompañado de pastel de papa.', 24.00, 'img/platos/platos-criollos/rocoto-relleno-arequipeno.jpg', 1, 0),
 (16, 4, 'Pollo a la brasa', 'Cuarto de pollo marinado con especias peruanas y asado lentamente, servido con papas fritas, ensalada fresca y cremas de la casa.', 25.00, 'img/platos/carnes-y-parrillas/pollo-a-la-brasa.jpg', 1, 1),
 (17, 4, 'Bistec a lo pobre', 'Bistec de res con plátano frito, huevo, arroz y papas fritas.', 32.00, 'img/platos/carnes-y-parrillas/bistec-a-lo-pobre.jpg', 1, 0),
 (18, 4, 'Churrasco con papas', 'Corte de res a la parrilla al punto que prefieras, con papas rústicas.', 36.00, 'img/platos/carnes-y-parrillas/churrasco-con-papas.jpg', 1, 0),
 (19, 4, 'Parrilla personal', 'Bife, chorizo, pollo y anticuchos a las brasas con guarniciones.', 45.00, 'img/platos/carnes-y-parrillas/parrilla-personal.jpg', 1, 1),
 (20, 5, 'Tallarines a la huancaína con bistec', 'Tallarines bañados en cremosa salsa huancaína de ají amarillo y queso fresco, acompañados de bistec a la plancha.', 23.00, 'img/platos/pastas/tallarines-a-la-huancaina-con-bistec.jpg', 1, 1),
 (21, 5, 'Tallarines rojos con pollo', 'Pasta en salsa de tomate casera con pollo deshilachado y queso parmesano.', 22.00, 'img/platos/pastas/tallarines-rojos-con-pollo.jpg', 1, 0),
 (22, 5, 'Fettuccine al pesto', 'Fettuccine con pesto de albahaca, nueces y queso parmesano.', 26.00, 'img/platos/pastas/fettuccine-al-pesto.jpg', 1, 0),
 (23, 5, 'Tallarín saltado de pollo', 'Tallarines salteados al wok con pollo, cebolla china, pimiento y sillao.', 24.00, 'img/platos/pastas/tallarin-saltado-de-pollo.jpg', 1, 0),
 (24, 5, 'Lasaña criolla', 'Lasaña de carne y salsa de tomate gratinada con queso mozzarella.', 28.00, 'img/platos/pastas/lasana-criolla.jpg', 1, 0),
 (25, 6, 'Ceviche clásico', 'Pescado fresco marinado en limón con cebolla, ají limo, camote y choclo.', 30.00, 'img/platos/pescados-y-mariscos/ceviche-clasico.jpg', 1, 1),
 (26, 6, 'Arroz con mariscos', 'Arroz meloso con calamar, pulpo, conchas y camarones, con salsa criolla.', 34.00, 'img/platos/pescados-y-mariscos/arroz-con-mariscos.jpg', 1, 0),
 (27, 6, 'Sudado de pescado', 'Filete de pescado cocido en un sabroso aderezo de tomate, cebolla, ají amarillo y culantro, acompañado de yuca y choclo.', 32.00, 'img/platos/pescados-y-mariscos/sudado-de-pescado.jpg', 1, 0),
 (28, 6, 'Jalea mixta', 'Fritura de pescado y mariscos con yuca, salsa criolla y tártara.', 38.00, 'img/platos/pescados-y-mariscos/jalea-mixta.jpg', 1, 1),
 (29, 6, 'Tiradito al ají amarillo', 'Láminas de pescado fresco en crema de ají amarillo y limón.', 33.00, 'img/platos/pescados-y-mariscos/tiradito-al-aji-amarillo.jpg', 1, 0),
 (30, 7, 'Inca Kola personal', 'Gaseosa Inca Kola de 500 ml, bien helada.', 5.00, 'img/platos/bebidas/inca-kola-personal.jpg', 1, 0),
 (31, 7, 'Coca Cola personal', 'Gaseosa Coca Cola de 500 ml, bien helada.', 5.00, 'img/platos/bebidas/coca-cola-personal.jpg', 1, 0),
 (32, 7, 'Chicha morada (jarra 1 L)', 'Refresco tradicional de maíz morado con piña, canela y clavo.', 14.00, 'img/platos/bebidas/chicha-morada-jarra-1-l.jpg', 1, 1),
 (33, 7, 'Limonada frozen', 'Limonada frozen con hielo frappé, cremosa y refrescante.', 9.00, 'img/platos/bebidas/limonada-frozen.jpg', 1, 0),
 (34, 7, 'Maracuyá frozen', 'Jugo frozen de maracuyá, ácido y dulce a la vez.', 9.00, 'img/platos/bebidas/maracuya-frozen.jpg', 1, 0),
 (35, 7, 'Agua mineral', 'Agua mineral sin gas de 625 ml.', 4.00, 'img/platos/bebidas/agua-mineral.jpg', 1, 0),
 (36, 7, 'Cerveza Cusqueña', 'Cerveza Cusqueña dorada de 330 ml, bien fría.', 12.00, 'img/platos/bebidas/cerveza-cusquena.jpg', 1, 0),
 (37, 8, 'Suspiro a la limeña', 'Manjar blanco con merengue al oporto, el postre más limeño.', 10.00, 'img/platos/postres/suspiro-a-la-limena.jpg', 1, 1),
 (38, 8, 'Mazamorra morada', 'Postre de maíz morado con frutas secas, membrillo y canela.', 8.00, 'img/platos/postres/mazamorra-morada.jpg', 1, 0),
 (39, 8, 'Arroz con leche', 'Arroz cremoso con canela y pasas, servido tibio o frío.', 8.00, 'img/platos/postres/arroz-con-leche.jpg', 1, 0),
 (40, 8, 'Picarones', 'Buñuelos de camote y zapallo con miel de chancaca.', 12.00, 'img/platos/postres/picarones.jpg', 0, 0),
 (41, 8, 'Torta tres leches', 'Bizcocho esponjoso bañado en tres leches con crema chantilly.', 12.00, 'img/platos/postres/torta-tres-leches.jpg', 1, 0),
 (42, 9, 'Combo familiar criollo (4 personas)', 'Lomo saltado, ají de gallina, arroz con pollo, 2 chichas morada de 1 L y 4 suspiros a la limeña.', 119.00, 'img/platos/combos-familiares/combo-familiar-criollo-4-personas.jpg', 1, 1),
 (43, 9, 'Combo parrillero (4 personas)', 'Parrilla para 4 con bife, pollo, chorizo y anticuchos, papas, ensaladas y 2 jarras de limonada.', 139.00, 'img/platos/combos-familiares/combo-parrillero-4-personas.jpg', 1, 1),
 (44, 9, 'Combo marino (4 personas)', 'Ceviche clásico, jalea mixta, arroz con mariscos y 2 jarras de chicha morada.', 129.00, 'img/platos/combos-familiares/combo-marino-4-personas.jpg', 1, 0),
 (45, 9, 'Combo pollo y chaufa (3 personas)', 'Pollo a la plancha entero, arroz chaufa, ensalada y gaseosa de 1.5 L.', 79.00, 'img/platos/combos-familiares/combo-pollo-y-chaufa-3-personas.jpg', 1, 0);

INSERT INTO inventario (id_producto, stock_actual, stock_minimo) VALUES
 (1, 30, 5),
 (2, 30, 5),
 (3, 25, 5),
 (4, 20, 5),
 (5, 40, 10),
 (6, 25, 5),
 (7, 15, 5),
 (8, 4, 5),
 (9, 25, 5),
 (10, 40, 10),
 (11, 40, 10),
 (12, 40, 10),
 (13, 30, 5),
 (14, 25, 5),
 (15, 20, 5),
 (16, 35, 5),
 (17, 25, 5),
 (18, 20, 5),
 (19, 20, 5),
 (20, 35, 5),
 (21, 35, 5),
 (22, 25, 5),
 (23, 30, 5),
 (24, 18, 5),
 (25, 30, 5),
 (26, 20, 5),
 (27, 25, 5),
 (28, 18, 5),
 (29, 3, 5),
 (30, 80, 10),
 (31, 80, 10),
 (32, 30, 5),
 (33, 40, 10),
 (34, 40, 10),
 (35, 60, 10),
 (36, 48, 10),
 (37, 30, 5),
 (38, 25, 5),
 (39, 25, 5),
 (40, 20, 5),
 (41, 18, 5),
 (42, 12, 5),
 (43, 10, 5),
 (44, 10, 5),
 (45, 12, 5);

INSERT INTO movimientos_inventario (id_producto, tipo, cantidad, stock_resultante, motivo)
SELECT id_producto, 'ENTRADA', stock_actual, stock_actual, 'Stock inicial' FROM inventario;

INSERT INTO producto_imagenes (id_producto, ruta, orden) VALUES
 (1, 'img/platos/entradas/papa-a-la-huancaina-2.jpg', 1),
 (1, 'img/platos/entradas/papa-a-la-huancaina-3.jpg', 2),
 (2, 'img/platos/entradas/causa-limena-2.jpg', 1),
 (2, 'img/platos/entradas/causa-limena-3.jpg', 2),
 (3, 'img/platos/entradas/anticuchos-de-corazon-2.jpg', 1),
 (3, 'img/platos/entradas/anticuchos-de-corazon-3.jpg', 2),
 (4, 'img/platos/entradas/choritos-a-la-chalaca-2.jpg', 1),
 (4, 'img/platos/entradas/choritos-a-la-chalaca-3.jpg', 2),
 (5, 'img/platos/entradas/tequenos-8-unidades-2.jpg', 1),
 (5, 'img/platos/entradas/tequenos-8-unidades-3.jpg', 2),
 (6, 'img/platos/sopas/caldo-de-gallina-2.jpg', 1),
 (6, 'img/platos/sopas/caldo-de-gallina-3.jpg', 2),
 (7, 'img/platos/sopas/chupe-de-camarones-2.jpg', 1),
 (7, 'img/platos/sopas/chupe-de-camarones-3.jpg', 2),
 (8, 'img/platos/sopas/parihuela-2.jpg', 1),
 (8, 'img/platos/sopas/parihuela-3.jpg', 2),
 (9, 'img/platos/sopas/sopa-criolla-2.jpg', 1),
 (9, 'img/platos/sopas/sopa-criolla-3.jpg', 2),
 (10, 'img/platos/platos-criollos/lomo-saltado-2.jpg', 1),
 (10, 'img/platos/platos-criollos/lomo-saltado-3.jpg', 2),
 (11, 'img/platos/platos-criollos/aji-de-gallina-2.jpg', 1),
 (11, 'img/platos/platos-criollos/aji-de-gallina-3.jpg', 2),
 (13, 'img/platos/platos-criollos/seco-de-res-con-frejoles-2.jpg', 1),
 (13, 'img/platos/platos-criollos/seco-de-res-con-frejoles-3.jpg', 2),
 (14, 'img/platos/platos-criollos/tacu-tacu-con-lomo-2.jpg', 1),
 (14, 'img/platos/platos-criollos/tacu-tacu-con-lomo-3.jpg', 2),
 (17, 'img/platos/carnes-y-parrillas/bistec-a-lo-pobre-2.jpg', 1),
 (17, 'img/platos/carnes-y-parrillas/bistec-a-lo-pobre-3.jpg', 2),
 (18, 'img/platos/carnes-y-parrillas/churrasco-con-papas-2.jpg', 1),
 (18, 'img/platos/carnes-y-parrillas/churrasco-con-papas-3.jpg', 2),
 (19, 'img/platos/carnes-y-parrillas/parrilla-personal-2.jpg', 1),
 (19, 'img/platos/carnes-y-parrillas/parrilla-personal-3.jpg', 2),
 (21, 'img/platos/pastas/tallarines-rojos-con-pollo-2.jpg', 1),
 (21, 'img/platos/pastas/tallarines-rojos-con-pollo-3.jpg', 2),
 (22, 'img/platos/pastas/fettuccine-al-pesto-2.jpg', 1),
 (22, 'img/platos/pastas/fettuccine-al-pesto-3.jpg', 2),
 (23, 'img/platos/pastas/tallarin-saltado-de-pollo-2.jpg', 1),
 (23, 'img/platos/pastas/tallarin-saltado-de-pollo-3.jpg', 2),
 (24, 'img/platos/pastas/lasana-criolla-2.jpg', 1),
 (24, 'img/platos/pastas/lasana-criolla-3.jpg', 2),
 (25, 'img/platos/pescados-y-mariscos/ceviche-clasico-2.jpg', 1),
 (25, 'img/platos/pescados-y-mariscos/ceviche-clasico-3.jpg', 2),
 (26, 'img/platos/pescados-y-mariscos/arroz-con-mariscos-2.jpg', 1),
 (26, 'img/platos/pescados-y-mariscos/arroz-con-mariscos-3.jpg', 2),
 (28, 'img/platos/pescados-y-mariscos/jalea-mixta-2.jpg', 1),
 (28, 'img/platos/pescados-y-mariscos/jalea-mixta-3.jpg', 2),
 (29, 'img/platos/pescados-y-mariscos/tiradito-al-aji-amarillo-2.jpg', 1),
 (29, 'img/platos/pescados-y-mariscos/tiradito-al-aji-amarillo-3.jpg', 2),
 (30, 'img/platos/bebidas/inca-kola-personal-2.jpg', 1),
 (30, 'img/platos/bebidas/inca-kola-personal-3.jpg', 2),
 (31, 'img/platos/bebidas/coca-cola-personal-2.jpg', 1),
 (31, 'img/platos/bebidas/coca-cola-personal-3.jpg', 2),
 (32, 'img/platos/bebidas/chicha-morada-jarra-1-l-2.jpg', 1),
 (32, 'img/platos/bebidas/chicha-morada-jarra-1-l-3.jpg', 2),
 (33, 'img/platos/bebidas/limonada-frozen-2.jpg', 1),
 (33, 'img/platos/bebidas/limonada-frozen-3.jpg', 2),
 (34, 'img/platos/bebidas/maracuya-frozen-2.jpg', 1),
 (34, 'img/platos/bebidas/maracuya-frozen-3.jpg', 2),
 (35, 'img/platos/bebidas/agua-mineral-2.jpg', 1),
 (35, 'img/platos/bebidas/agua-mineral-3.jpg', 2),
 (36, 'img/platos/bebidas/cerveza-cusquena-2.jpg', 1),
 (36, 'img/platos/bebidas/cerveza-cusquena-3.jpg', 2),
 (37, 'img/platos/postres/suspiro-a-la-limena-2.jpg', 1),
 (37, 'img/platos/postres/suspiro-a-la-limena-3.jpg', 2),
 (38, 'img/platos/postres/mazamorra-morada-2.jpg', 1),
 (38, 'img/platos/postres/mazamorra-morada-3.jpg', 2),
 (39, 'img/platos/postres/arroz-con-leche-2.jpg', 1),
 (39, 'img/platos/postres/arroz-con-leche-3.jpg', 2),
 (40, 'img/platos/postres/picarones-2.jpg', 1),
 (40, 'img/platos/postres/picarones-3.jpg', 2),
 (41, 'img/platos/postres/torta-tres-leches-2.jpg', 1),
 (41, 'img/platos/postres/torta-tres-leches-3.jpg', 2),
 (42, 'img/platos/combos-familiares/combo-familiar-criollo-4-personas-2.jpg', 1),
 (42, 'img/platos/combos-familiares/combo-familiar-criollo-4-personas-3.jpg', 2),
 (43, 'img/platos/combos-familiares/combo-parrillero-4-personas-2.jpg', 1),
 (43, 'img/platos/combos-familiares/combo-parrillero-4-personas-3.jpg', 2),
 (44, 'img/platos/combos-familiares/combo-marino-4-personas-2.jpg', 1),
 (44, 'img/platos/combos-familiares/combo-marino-4-personas-3.jpg', 2),
 (45, 'img/platos/combos-familiares/combo-pollo-y-chaufa-3-personas-2.jpg', 1),
 (45, 'img/platos/combos-familiares/combo-pollo-y-chaufa-3-personas-3.jpg', 2);


INSERT INTO mesas (numero, capacidad, ubicacion, estado) VALUES
 (1, 2, 'Salón principal', 'DISPONIBLE'),
 (2, 2, 'Salón principal', 'DISPONIBLE'),
 (3, 4, 'Salón principal', 'DISPONIBLE'),
 (4, 4, 'Salón principal', 'DISPONIBLE'),
 (5, 4, 'Ventana', 'DISPONIBLE'),
 (6, 6, 'Ventana', 'DISPONIBLE'),
 (7, 6, 'Terraza', 'DISPONIBLE'),
 (8, 8, 'Terraza', 'DISPONIBLE'),
 (9, 4, 'Terraza', 'RESERVADA'),
 (10, 10, 'Salón familiar', 'DISPONIBLE');

INSERT INTO zonas_delivery (nombre, costo_envio, tiempo_estimado_min, activa) VALUES
 ('Los Olivos', 4.00, 25, 1),
 ('San Martín de Porres', 5.00, 30, 1),
 ('Independencia', 5.00, 30, 1),
 ('Comas', 7.00, 40, 1),
 ('Jesús María', 8.00, 40, 1),
 ('Miraflores', 10.00, 50, 1),
 ('San Isidro', 10.00, 50, 1),
 ('Surco', 12.00, 55, 1),
 ('La Molina', 14.00, 65, 0);

INSERT INTO promociones (titulo, descripcion, tipo, valor, codigo, minimo_compra, fecha_inicio, fecha_fin, imagen, activa) VALUES
 ('Bienvenida: 10% de descuento', 'Estrena tu cuenta con 10% menos en tu primer pedido de más de S/ 40.', 'PORCENTAJE', 10.00, 'BIENVENIDO10', 40.00, CURDATE() - INTERVAL 10 DAY, CURDATE() + INTERVAL 180 DAY, 'img/promociones/bienvenida.jpg', 1),
 ('Domingo en familia: S/ 15 menos', 'Los domingos, S/ 15 de descuento en compras desde S/ 100.', 'MONTO', 15.00, 'FAMILIA15', 100.00, CURDATE() - INTERVAL 10 DAY, CURDATE() + INTERVAL 120 DAY, 'img/promociones/familia.jpg', 1),
 ('Verano criollo: 15% en tu pedido', 'Disfruta 15% menos en toda la carta, desde S/ 60.', 'PORCENTAJE', 15.00, 'VERANO15', 60.00, CURDATE() - INTERVAL 5 DAY, CURDATE() + INTERVAL 60 DAY, 'img/promociones/verano.jpg', 1),
 ('Promoción de fiestas (vencida)', 'Ejemplo de promoción ya vencida: no aparece en la web.', 'PORCENTAJE', 20.00, 'FIESTAS20', 80.00, CURDATE() - INTERVAL 90 DAY, CURDATE() - INTERVAL 30 DAY, 'img/promociones/verano.jpg', 1);

-- Pedidos de demostracion (para que los paneles y reportes no se vean vacios)
INSERT INTO pedidos (id_pedido, codigo, id_usuario, modalidad, estado, subtotal, descuento, costo_envio, total, id_promocion, id_mesa, fecha_recojo, observaciones, fecha_pedido) VALUES (1, 'SF-000001', 4, 'DELIVERY', 'ENTREGADO', 66.00, 0.00, 4.00, 70.00, NULL, NULL, NULL, NULL, TIMESTAMP(CURDATE() - INTERVAL 6 DAY, '13:07:00'));
INSERT INTO detalle_pedido (id_pedido, id_producto, nombre_producto, precio_unitario, cantidad, subtotal) VALUES (1, 10, 'Lomo saltado', 28.00, 2, 56.00);
INSERT INTO detalle_pedido (id_pedido, id_producto, nombre_producto, precio_unitario, cantidad, subtotal) VALUES (1, 30, 'Inca Kola personal', 5.00, 2, 10.00);
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (1, 'PENDIENTE', 4, 'Pedido registrado', TIMESTAMP(CURDATE() - INTERVAL 6 DAY, '13:07:00'));
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (1, 'CONFIRMADO', 2, 'Actualizado por el equipo', TIMESTAMP(CURDATE() - INTERVAL 6 DAY, '13:13:00'));
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (1, 'EN_PREPARACION', 2, 'Actualizado por el equipo', TIMESTAMP(CURDATE() - INTERVAL 6 DAY, '13:19:00'));
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (1, 'LISTO', 2, 'Actualizado por el equipo', TIMESTAMP(CURDATE() - INTERVAL 6 DAY, '13:25:00'));
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (1, 'EN_CAMINO', 2, 'Actualizado por el equipo', TIMESTAMP(CURDATE() - INTERVAL 6 DAY, '13:31:00'));
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (1, 'ENTREGADO', 2, 'Actualizado por el equipo', TIMESTAMP(CURDATE() - INTERVAL 6 DAY, '13:37:00'));
INSERT INTO pagos (id_pedido, metodo, importe, estado, codigo_operacion, referencia, fecha_registro, fecha_pago) VALUES (1, 'YAPE', 70.00, 'PAGADO', 'SIM-YAP-000001-D013', 'Cel. *****321', TIMESTAMP(CURDATE() - INTERVAL 6 DAY, '13:07:00'), TIMESTAMP(CURDATE() - INTERVAL 6 DAY, '13:07:00'));
INSERT INTO delivery (id_pedido, id_zona, direccion, referencia, telefono, costo_envio, fecha_salida, fecha_entrega) VALUES (1, 1, 'Jr. Las Begonias 120, Los Olivos', 'Casa verde, portón negro', '984321098', 4.00, TIMESTAMP(CURDATE() - INTERVAL 6 DAY, '13:40:00'), TIMESTAMP(CURDATE() - INTERVAL 6 DAY, '14:05:00'));
INSERT INTO pedidos (id_pedido, codigo, id_usuario, modalidad, estado, subtotal, descuento, costo_envio, total, id_promocion, id_mesa, fecha_recojo, observaciones, fecha_pedido) VALUES (2, 'SF-000002', 5, 'RECOJO', 'ENTREGADO', 54.00, 0.00, 0.00, 54.00, NULL, NULL, TIMESTAMP(CURDATE() - INTERVAL 5 DAY, '21:00:00'), NULL, TIMESTAMP(CURDATE() - INTERVAL 5 DAY, '20:14:00'));
INSERT INTO detalle_pedido (id_pedido, id_producto, nombre_producto, precio_unitario, cantidad, subtotal) VALUES (2, 11, 'Ají de gallina', 22.00, 1, 22.00);
INSERT INTO detalle_pedido (id_pedido, id_producto, nombre_producto, precio_unitario, cantidad, subtotal) VALUES (2, 2, 'Causa limeña', 18.00, 1, 18.00);
INSERT INTO detalle_pedido (id_pedido, id_producto, nombre_producto, precio_unitario, cantidad, subtotal) VALUES (2, 32, 'Chicha morada (jarra 1 L)', 14.00, 1, 14.00);
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (2, 'PENDIENTE', 5, 'Pedido registrado', TIMESTAMP(CURDATE() - INTERVAL 5 DAY, '20:14:00'));
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (2, 'CONFIRMADO', 2, 'Actualizado por el equipo', TIMESTAMP(CURDATE() - INTERVAL 5 DAY, '20:20:00'));
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (2, 'EN_PREPARACION', 2, 'Actualizado por el equipo', TIMESTAMP(CURDATE() - INTERVAL 5 DAY, '20:26:00'));
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (2, 'LISTO', 2, 'Actualizado por el equipo', TIMESTAMP(CURDATE() - INTERVAL 5 DAY, '20:32:00'));
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (2, 'ENTREGADO', 2, 'Actualizado por el equipo', TIMESTAMP(CURDATE() - INTERVAL 5 DAY, '20:38:00'));
INSERT INTO pagos (id_pedido, metodo, importe, estado, codigo_operacion, referencia, fecha_registro, fecha_pago) VALUES (2, 'TARJETA', 54.00, 'PAGADO', 'SIM-TAR-000002-D026', 'Titular: Titular de prueba', TIMESTAMP(CURDATE() - INTERVAL 5 DAY, '20:14:00'), TIMESTAMP(CURDATE() - INTERVAL 5 DAY, '20:14:00'));
INSERT INTO pedidos (id_pedido, codigo, id_usuario, modalidad, estado, subtotal, descuento, costo_envio, total, id_promocion, id_mesa, fecha_recojo, observaciones, fecha_pedido) VALUES (3, 'SF-000003', 6, 'MESA', 'ENTREGADO', 134.00, 0.00, 0.00, 134.00, NULL, 6, NULL, NULL, TIMESTAMP(CURDATE() - INTERVAL 4 DAY, '14:21:00'));
INSERT INTO detalle_pedido (id_pedido, id_producto, nombre_producto, precio_unitario, cantidad, subtotal) VALUES (3, 25, 'Ceviche clásico', 30.00, 2, 60.00);
INSERT INTO detalle_pedido (id_pedido, id_producto, nombre_producto, precio_unitario, cantidad, subtotal) VALUES (3, 28, 'Jalea mixta', 38.00, 1, 38.00);
INSERT INTO detalle_pedido (id_pedido, id_producto, nombre_producto, precio_unitario, cantidad, subtotal) VALUES (3, 36, 'Cerveza Cusqueña', 12.00, 3, 36.00);
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (3, 'PENDIENTE', 6, 'Pedido registrado', TIMESTAMP(CURDATE() - INTERVAL 4 DAY, '14:21:00'));
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (3, 'CONFIRMADO', 2, 'Actualizado por el equipo', TIMESTAMP(CURDATE() - INTERVAL 4 DAY, '14:27:00'));
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (3, 'EN_PREPARACION', 2, 'Actualizado por el equipo', TIMESTAMP(CURDATE() - INTERVAL 4 DAY, '14:33:00'));
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (3, 'LISTO', 2, 'Actualizado por el equipo', TIMESTAMP(CURDATE() - INTERVAL 4 DAY, '14:39:00'));
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (3, 'ENTREGADO', 2, 'Actualizado por el equipo', TIMESTAMP(CURDATE() - INTERVAL 4 DAY, '14:45:00'));
INSERT INTO pagos (id_pedido, metodo, importe, estado, codigo_operacion, referencia, fecha_registro, fecha_pago) VALUES (3, 'EFECTIVO', 134.00, 'PAGADO', 'SIM-EFE-000003-D039', NULL, TIMESTAMP(CURDATE() - INTERVAL 4 DAY, '14:21:00'), TIMESTAMP(CURDATE() - INTERVAL 4 DAY, '14:21:00'));
INSERT INTO pedidos (id_pedido, codigo, id_usuario, modalidad, estado, subtotal, descuento, costo_envio, total, id_promocion, id_mesa, fecha_recojo, observaciones, fecha_pedido) VALUES (4, 'SF-000004', 4, 'DELIVERY', 'ENTREGADO', 79.00, 0.00, 5.00, 84.00, NULL, NULL, NULL, 'Sin ají, por favor', TIMESTAMP(CURDATE() - INTERVAL 3 DAY, '21:28:00'));
INSERT INTO detalle_pedido (id_pedido, id_producto, nombre_producto, precio_unitario, cantidad, subtotal) VALUES (4, 19, 'Parrilla personal', 45.00, 1, 45.00);
INSERT INTO detalle_pedido (id_pedido, id_producto, nombre_producto, precio_unitario, cantidad, subtotal) VALUES (4, 1, 'Papa a la huancaína', 16.00, 1, 16.00);
INSERT INTO detalle_pedido (id_pedido, id_producto, nombre_producto, precio_unitario, cantidad, subtotal) VALUES (4, 34, 'Maracuyá frozen', 9.00, 2, 18.00);
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (4, 'PENDIENTE', 4, 'Pedido registrado', TIMESTAMP(CURDATE() - INTERVAL 3 DAY, '21:28:00'));
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (4, 'CONFIRMADO', 2, 'Actualizado por el equipo', TIMESTAMP(CURDATE() - INTERVAL 3 DAY, '21:34:00'));
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (4, 'EN_PREPARACION', 2, 'Actualizado por el equipo', TIMESTAMP(CURDATE() - INTERVAL 3 DAY, '21:40:00'));
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (4, 'LISTO', 2, 'Actualizado por el equipo', TIMESTAMP(CURDATE() - INTERVAL 3 DAY, '21:46:00'));
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (4, 'EN_CAMINO', 2, 'Actualizado por el equipo', TIMESTAMP(CURDATE() - INTERVAL 3 DAY, '21:52:00'));
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (4, 'ENTREGADO', 2, 'Actualizado por el equipo', TIMESTAMP(CURDATE() - INTERVAL 3 DAY, '21:58:00'));
INSERT INTO pagos (id_pedido, metodo, importe, estado, codigo_operacion, referencia, fecha_registro, fecha_pago) VALUES (4, 'PLIN', 84.00, 'PAGADO', 'SIM-PLI-000004-D052', 'Cel. *****098', TIMESTAMP(CURDATE() - INTERVAL 3 DAY, '21:28:00'), TIMESTAMP(CURDATE() - INTERVAL 3 DAY, '21:28:00'));
INSERT INTO delivery (id_pedido, id_zona, direccion, referencia, telefono, costo_envio, fecha_salida, fecha_entrega) VALUES (4, 2, 'Av. Alfredo Mendiola 3456, SMP', 'Frente al grifo', '984321098', 5.00, TIMESTAMP(CURDATE() - INTERVAL 3 DAY, '21:40:00'), TIMESTAMP(CURDATE() - INTERVAL 3 DAY, '22:05:00'));
INSERT INTO pedidos (id_pedido, codigo, id_usuario, modalidad, estado, subtotal, descuento, costo_envio, total, id_promocion, id_mesa, fecha_recojo, observaciones, fecha_pedido) VALUES (5, 'SF-000005', 5, 'DELIVERY', 'CANCELADO', 40.00, 0.00, 5.00, 45.00, NULL, NULL, NULL, NULL, TIMESTAMP(CURDATE() - INTERVAL 3 DAY, '19:35:00'));
INSERT INTO detalle_pedido (id_pedido, id_producto, nombre_producto, precio_unitario, cantidad, subtotal) VALUES (5, 12, 'Arroz con pollo', 20.00, 2, 40.00);
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (5, 'PENDIENTE', 5, 'Pedido registrado', TIMESTAMP(CURDATE() - INTERVAL 3 DAY, '19:35:00'));
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (5, 'CANCELADO', 2, 'Cancelado por el cliente', TIMESTAMP(CURDATE() - INTERVAL 3 DAY, '19:41:00'));
INSERT INTO pagos (id_pedido, metodo, importe, estado, codigo_operacion, referencia, fecha_registro, fecha_pago) VALUES (5, 'EFECTIVO', 45.00, 'ANULADO', 'SIM-EFE-000005-D065', NULL, TIMESTAMP(CURDATE() - INTERVAL 3 DAY, '19:35:00'), NULL);
INSERT INTO delivery (id_pedido, id_zona, direccion, referencia, telefono, costo_envio, fecha_salida, fecha_entrega) VALUES (5, 3, 'Calle Los Pinos 88, Independencia', 'Edificio azul, 3er piso', '983210987', 5.00, NULL, NULL);
INSERT INTO pedidos (id_pedido, codigo, id_usuario, modalidad, estado, subtotal, descuento, costo_envio, total, id_promocion, id_mesa, fecha_recojo, observaciones, fecha_pedido) VALUES (6, 'SF-000006', 6, 'RECOJO', 'ENTREGADO', 64.00, 0.00, 0.00, 64.00, NULL, NULL, TIMESTAMP(CURDATE() - INTERVAL 2 DAY, '13:00:00'), NULL, TIMESTAMP(CURDATE() - INTERVAL 2 DAY, '12:42:00'));
INSERT INTO detalle_pedido (id_pedido, id_producto, nombre_producto, precio_unitario, cantidad, subtotal) VALUES (6, 20, 'Tallarines verdes', 23.00, 2, 46.00);
INSERT INTO detalle_pedido (id_pedido, id_producto, nombre_producto, precio_unitario, cantidad, subtotal) VALUES (6, 33, 'Limonada frozen', 9.00, 2, 18.00);
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (6, 'PENDIENTE', 6, 'Pedido registrado', TIMESTAMP(CURDATE() - INTERVAL 2 DAY, '12:42:00'));
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (6, 'CONFIRMADO', 2, 'Actualizado por el equipo', TIMESTAMP(CURDATE() - INTERVAL 2 DAY, '12:48:00'));
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (6, 'EN_PREPARACION', 2, 'Actualizado por el equipo', TIMESTAMP(CURDATE() - INTERVAL 2 DAY, '12:54:00'));
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (6, 'LISTO', 2, 'Actualizado por el equipo', TIMESTAMP(CURDATE() - INTERVAL 2 DAY, '12:59:00'));
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (6, 'ENTREGADO', 2, 'Actualizado por el equipo', TIMESTAMP(CURDATE() - INTERVAL 2 DAY, '12:59:00'));
INSERT INTO pagos (id_pedido, metodo, importe, estado, codigo_operacion, referencia, fecha_registro, fecha_pago) VALUES (6, 'YAPE', 64.00, 'PAGADO', 'SIM-YAP-000006-D078', 'Cel. *****987', TIMESTAMP(CURDATE() - INTERVAL 2 DAY, '12:42:00'), TIMESTAMP(CURDATE() - INTERVAL 2 DAY, '12:42:00'));
INSERT INTO pedidos (id_pedido, codigo, id_usuario, modalidad, estado, subtotal, descuento, costo_envio, total, id_promocion, id_mesa, fecha_recojo, observaciones, fecha_pedido) VALUES (7, 'SF-000007', 4, 'MESA', 'ENTREGADO', 139.00, 15.00, 0.00, 124.00, (SELECT id_promocion FROM promociones WHERE codigo = 'FAMILIA15'), 10, NULL, NULL, TIMESTAMP(CURDATE() - INTERVAL 2 DAY, '13:49:00'));
INSERT INTO detalle_pedido (id_pedido, id_producto, nombre_producto, precio_unitario, cantidad, subtotal) VALUES (7, 42, 'Combo familiar criollo (4 personas)', 119.00, 1, 119.00);
INSERT INTO detalle_pedido (id_pedido, id_producto, nombre_producto, precio_unitario, cantidad, subtotal) VALUES (7, 37, 'Suspiro a la limeña', 10.00, 2, 20.00);
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (7, 'PENDIENTE', 4, 'Pedido registrado', TIMESTAMP(CURDATE() - INTERVAL 2 DAY, '13:49:00'));
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (7, 'CONFIRMADO', 2, 'Actualizado por el equipo', TIMESTAMP(CURDATE() - INTERVAL 2 DAY, '13:55:00'));
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (7, 'EN_PREPARACION', 2, 'Actualizado por el equipo', TIMESTAMP(CURDATE() - INTERVAL 2 DAY, '13:59:00'));
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (7, 'LISTO', 2, 'Actualizado por el equipo', TIMESTAMP(CURDATE() - INTERVAL 2 DAY, '13:59:00'));
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (7, 'ENTREGADO', 2, 'Actualizado por el equipo', TIMESTAMP(CURDATE() - INTERVAL 2 DAY, '13:59:00'));
INSERT INTO pagos (id_pedido, metodo, importe, estado, codigo_operacion, referencia, fecha_registro, fecha_pago) VALUES (7, 'TARJETA', 124.00, 'PAGADO', 'SIM-TAR-000007-D091', 'Titular: Camila Torres', TIMESTAMP(CURDATE() - INTERVAL 2 DAY, '13:49:00'), TIMESTAMP(CURDATE() - INTERVAL 2 DAY, '13:49:00'));
INSERT INTO pedidos (id_pedido, codigo, id_usuario, modalidad, estado, subtotal, descuento, costo_envio, total, id_promocion, id_mesa, fecha_recojo, observaciones, fecha_pedido) VALUES (8, 'SF-000008', 5, 'DELIVERY', 'ENTREGADO', 89.00, 8.90, 4.00, 84.10, (SELECT id_promocion FROM promociones WHERE codigo = 'BIENVENIDO10'), NULL, NULL, 'Sin ají, por favor', TIMESTAMP(CURDATE() - INTERVAL 1 DAY, '20:56:00'));
INSERT INTO detalle_pedido (id_pedido, id_producto, nombre_producto, precio_unitario, cantidad, subtotal) VALUES (8, 16, 'Pollo a la plancha', 25.00, 2, 50.00);
INSERT INTO detalle_pedido (id_pedido, id_producto, nombre_producto, precio_unitario, cantidad, subtotal) VALUES (8, 23, 'Tallarín saltado de pollo', 24.00, 1, 24.00);
INSERT INTO detalle_pedido (id_pedido, id_producto, nombre_producto, precio_unitario, cantidad, subtotal) VALUES (8, 31, 'Coca Cola personal', 5.00, 3, 15.00);
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (8, 'PENDIENTE', 5, 'Pedido registrado', TIMESTAMP(CURDATE() - INTERVAL 1 DAY, '20:56:00'));
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (8, 'CONFIRMADO', 2, 'Actualizado por el equipo', TIMESTAMP(CURDATE() - INTERVAL 1 DAY, '20:59:00'));
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (8, 'EN_PREPARACION', 2, 'Actualizado por el equipo', TIMESTAMP(CURDATE() - INTERVAL 1 DAY, '20:59:00'));
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (8, 'LISTO', 2, 'Actualizado por el equipo', TIMESTAMP(CURDATE() - INTERVAL 1 DAY, '20:59:00'));
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (8, 'EN_CAMINO', 2, 'Actualizado por el equipo', TIMESTAMP(CURDATE() - INTERVAL 1 DAY, '20:59:00'));
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (8, 'ENTREGADO', 2, 'Actualizado por el equipo', TIMESTAMP(CURDATE() - INTERVAL 1 DAY, '20:59:00'));
INSERT INTO pagos (id_pedido, metodo, importe, estado, codigo_operacion, referencia, fecha_registro, fecha_pago) VALUES (8, 'PLIN', 84.10, 'PAGADO', 'SIM-PLI-000008-D104', 'Cel. *****987', TIMESTAMP(CURDATE() - INTERVAL 1 DAY, '20:56:00'), TIMESTAMP(CURDATE() - INTERVAL 1 DAY, '20:56:00'));
INSERT INTO delivery (id_pedido, id_zona, direccion, referencia, telefono, costo_envio, fecha_salida, fecha_entrega) VALUES (8, 1, 'Av. Universitaria 1520, Los Olivos', 'Costado de la farmacia', '983210987', 4.00, TIMESTAMP(CURDATE() - INTERVAL 1 DAY, '20:40:00'), TIMESTAMP(CURDATE() - INTERVAL 1 DAY, '21:05:00'));
INSERT INTO pedidos (id_pedido, codigo, id_usuario, modalidad, estado, subtotal, descuento, costo_envio, total, id_promocion, id_mesa, fecha_recojo, observaciones, fecha_pedido) VALUES (9, 'SF-000009', 4, 'DELIVERY', 'PENDIENTE', 49.00, 0.00, 4.00, 53.00, NULL, NULL, NULL, NULL, TIMESTAMP(CURDATE() - INTERVAL 0 DAY, '11:03:00'));
INSERT INTO detalle_pedido (id_pedido, id_producto, nombre_producto, precio_unitario, cantidad, subtotal) VALUES (9, 10, 'Lomo saltado', 28.00, 1, 28.00);
INSERT INTO detalle_pedido (id_pedido, id_producto, nombre_producto, precio_unitario, cantidad, subtotal) VALUES (9, 1, 'Papa a la huancaína', 16.00, 1, 16.00);
INSERT INTO detalle_pedido (id_pedido, id_producto, nombre_producto, precio_unitario, cantidad, subtotal) VALUES (9, 30, 'Inca Kola personal', 5.00, 1, 5.00);
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (9, 'PENDIENTE', 4, 'Pedido registrado', TIMESTAMP(CURDATE() - INTERVAL 0 DAY, '11:03:00'));
INSERT INTO pagos (id_pedido, metodo, importe, estado, codigo_operacion, referencia, fecha_registro, fecha_pago) VALUES (9, 'EFECTIVO', 53.00, 'PENDIENTE', 'SIM-EFE-000009-D117', NULL, TIMESTAMP(CURDATE() - INTERVAL 0 DAY, '11:03:00'), NULL);
INSERT INTO delivery (id_pedido, id_zona, direccion, referencia, telefono, costo_envio, fecha_salida, fecha_entrega) VALUES (9, 1, 'Jr. Las Begonias 120, Los Olivos', 'Casa verde, portón negro', '984321098', 4.00, NULL, NULL);
INSERT INTO pedidos (id_pedido, codigo, id_usuario, modalidad, estado, subtotal, descuento, costo_envio, total, id_promocion, id_mesa, fecha_recojo, observaciones, fecha_pedido) VALUES (10, 'SF-000010', 6, 'RECOJO', 'CONFIRMADO', 54.00, 0.00, 0.00, 54.00, NULL, NULL, TIMESTAMP(CURDATE() + INTERVAL 0 DAY, '21:00:00'), NULL, TIMESTAMP(CURDATE() - INTERVAL 0 DAY, '12:10:00'));
INSERT INTO detalle_pedido (id_pedido, id_producto, nombre_producto, precio_unitario, cantidad, subtotal) VALUES (10, 12, 'Arroz con pollo', 20.00, 2, 40.00);
INSERT INTO detalle_pedido (id_pedido, id_producto, nombre_producto, precio_unitario, cantidad, subtotal) VALUES (10, 32, 'Chicha morada (jarra 1 L)', 14.00, 1, 14.00);
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (10, 'PENDIENTE', 6, 'Pedido registrado', TIMESTAMP(CURDATE() - INTERVAL 0 DAY, '12:10:00'));
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (10, 'CONFIRMADO', 2, 'Actualizado por el equipo', TIMESTAMP(CURDATE() - INTERVAL 0 DAY, '12:16:00'));
INSERT INTO pagos (id_pedido, metodo, importe, estado, codigo_operacion, referencia, fecha_registro, fecha_pago) VALUES (10, 'YAPE', 54.00, 'PAGADO', 'SIM-YAP-000010-D130', 'Cel. *****987', TIMESTAMP(CURDATE() - INTERVAL 0 DAY, '12:10:00'), TIMESTAMP(CURDATE() - INTERVAL 0 DAY, '12:10:00'));
INSERT INTO pedidos (id_pedido, codigo, id_usuario, modalidad, estado, subtotal, descuento, costo_envio, total, id_promocion, id_mesa, fecha_recojo, observaciones, fecha_pedido) VALUES (11, 'SF-000011', 5, 'MESA', 'EN_PREPARACION', 92.00, 0.00, 0.00, 92.00, NULL, 3, NULL, NULL, TIMESTAMP(CURDATE() - INTERVAL 0 DAY, '12:17:00'));
INSERT INTO detalle_pedido (id_pedido, id_producto, nombre_producto, precio_unitario, cantidad, subtotal) VALUES (11, 7, 'Chupe de camarones', 38.00, 1, 38.00);
INSERT INTO detalle_pedido (id_pedido, id_producto, nombre_producto, precio_unitario, cantidad, subtotal) VALUES (11, 26, 'Arroz con mariscos', 34.00, 1, 34.00);
INSERT INTO detalle_pedido (id_pedido, id_producto, nombre_producto, precio_unitario, cantidad, subtotal) VALUES (11, 37, 'Suspiro a la limeña', 10.00, 2, 20.00);
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (11, 'PENDIENTE', 5, 'Pedido registrado', TIMESTAMP(CURDATE() - INTERVAL 0 DAY, '12:17:00'));
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (11, 'CONFIRMADO', 2, 'Actualizado por el equipo', TIMESTAMP(CURDATE() - INTERVAL 0 DAY, '12:23:00'));
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (11, 'EN_PREPARACION', 2, 'Actualizado por el equipo', TIMESTAMP(CURDATE() - INTERVAL 0 DAY, '12:29:00'));
INSERT INTO pagos (id_pedido, metodo, importe, estado, codigo_operacion, referencia, fecha_registro, fecha_pago) VALUES (11, 'EFECTIVO', 92.00, 'PENDIENTE', 'SIM-EFE-000011-D143', NULL, TIMESTAMP(CURDATE() - INTERVAL 0 DAY, '12:17:00'), NULL);
INSERT INTO pedidos (id_pedido, codigo, id_usuario, modalidad, estado, subtotal, descuento, costo_envio, total, id_promocion, id_mesa, fecha_recojo, observaciones, fecha_pedido) VALUES (12, 'SF-000012', 4, 'DELIVERY', 'EN_CAMINO', 80.00, 0.00, 10.00, 90.00, NULL, NULL, NULL, 'Sin ají, por favor', TIMESTAMP(CURDATE() - INTERVAL 0 DAY, '13:24:00'));
INSERT INTO detalle_pedido (id_pedido, id_producto, nombre_producto, precio_unitario, cantidad, subtotal) VALUES (12, 25, 'Ceviche clásico', 30.00, 1, 30.00);
INSERT INTO detalle_pedido (id_pedido, id_producto, nombre_producto, precio_unitario, cantidad, subtotal) VALUES (12, 27, 'Chicharrón de pescado', 32.00, 1, 32.00);
INSERT INTO detalle_pedido (id_pedido, id_producto, nombre_producto, precio_unitario, cantidad, subtotal) VALUES (12, 33, 'Limonada frozen', 9.00, 2, 18.00);
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (12, 'PENDIENTE', 4, 'Pedido registrado', TIMESTAMP(CURDATE() - INTERVAL 0 DAY, '13:24:00'));
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (12, 'CONFIRMADO', 2, 'Actualizado por el equipo', TIMESTAMP(CURDATE() - INTERVAL 0 DAY, '13:30:00'));
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (12, 'EN_PREPARACION', 2, 'Actualizado por el equipo', TIMESTAMP(CURDATE() - INTERVAL 0 DAY, '13:36:00'));
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (12, 'LISTO', 2, 'Actualizado por el equipo', TIMESTAMP(CURDATE() - INTERVAL 0 DAY, '13:42:00'));
INSERT INTO historial_estados (id_pedido, estado, id_usuario, comentario, fecha) VALUES (12, 'EN_CAMINO', 2, 'Actualizado por el equipo', TIMESTAMP(CURDATE() - INTERVAL 0 DAY, '13:48:00'));
INSERT INTO pagos (id_pedido, metodo, importe, estado, codigo_operacion, referencia, fecha_registro, fecha_pago) VALUES (12, 'TARJETA', 90.00, 'PAGADO', 'SIM-TAR-000012-D156', 'Titular: Camila Torres', TIMESTAMP(CURDATE() - INTERVAL 0 DAY, '13:24:00'), TIMESTAMP(CURDATE() - INTERVAL 0 DAY, '13:24:00'));
INSERT INTO delivery (id_pedido, id_zona, direccion, referencia, telefono, costo_envio, fecha_salida, fecha_entrega) VALUES (12, 6, 'Calle Berlín 450, Miraflores', 'Departamento 502', '984321098', 10.00, TIMESTAMP(CURDATE() - INTERVAL 0 DAY, '13:40:00'), NULL);
-- Mesas ocupadas por pedidos en curso
UPDATE mesas SET estado = 'OCUPADA' WHERE id_mesa IN (SELECT id_mesa FROM (SELECT id_mesa FROM pedidos WHERE modalidad = 'MESA' AND estado NOT IN ('ENTREGADO','CANCELADO') AND id_mesa IS NOT NULL) x);

INSERT INTO mensajes_contacto (nombre, correo, telefono, asunto, mensaje, leido) VALUES
 ('Patricia Vargas', 'patricia.vargas@correo.pe', '981234567', 'Reserva para cumpleaños', 'Hola, quisiera saber si pueden atender a 15 personas el sábado por la noche. Gracias.', 0);
