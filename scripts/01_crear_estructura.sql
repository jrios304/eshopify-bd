-- ============================================================
-- Script de Creación de Base de Datos e-Shopify
-- RDBMS: PostgreSQL 14+
-- Versión: 1.0 - Normalizada hasta 4FN
-- Fecha: Enero 2026
-- Autor: [Tu nombre]
-- ============================================================

-- Nota: Ejecutar este script en PostgreSQL después de crear la base de datos

-- ============================================================
-- PASO 1: ELIMINAR BASE DE DATOS SI EXISTE (OPCIONAL)
-- ============================================================
-- Descomentar si deseas recrear la BD desde cero
-- DROP DATABASE IF EXISTS e_shopify_db;
-- CREATE DATABASE e_shopify_db WITH ENCODING 'UTF8';

-- Conectarse a la base de datos e_shopify_db antes de continuar

-- ============================================================
-- PASO 2: ELIMINAR TABLAS SI EXISTEN (Para re-ejecución)
-- ============================================================
DROP TABLE IF EXISTS detalle_carrito CASCADE;
DROP TABLE IF EXISTS carrito CASCADE;
DROP TABLE IF EXISTS calificacion CASCADE;
DROP TABLE IF EXISTS pago CASCADE;
DROP TABLE IF EXISTS detalle_pedido CASCADE;
DROP TABLE IF EXISTS pedido CASCADE;
DROP TABLE IF EXISTS imagen_producto CASCADE;
DROP TABLE IF EXISTS producto_categoria CASCADE;
DROP TABLE IF EXISTS producto CASCADE;
DROP TABLE IF EXISTS categoria CASCADE;
DROP TABLE IF EXISTS vendedor CASCADE;
DROP TABLE IF EXISTS direccion CASCADE;
DROP TABLE IF EXISTS usuario_rol CASCADE;
DROP TABLE IF EXISTS rol CASCADE;
DROP TABLE IF EXISTS usuario CASCADE;

-- ============================================================
-- PASO 3: CREAR TIPOS ENUMERADOS (ENUMs)
-- ============================================================

-- Enum para tipo de autenticación
DROP TYPE IF EXISTS tipo_autenticacion_enum CASCADE;
CREATE TYPE tipo_autenticacion_enum AS ENUM ('email', 'google', 'facebook', 'apple');

-- Enum para estado del pedido
DROP TYPE IF EXISTS estado_pedido_enum CASCADE;
CREATE TYPE estado_pedido_enum AS ENUM ('pendiente', 'procesando', 'enviado', 'entregado', 'cancelado');

-- Enum para método de pago
DROP TYPE IF EXISTS metodo_pago_enum CASCADE;
CREATE TYPE metodo_pago_enum AS ENUM ('tarjeta_credito', 'tarjeta_debito', 'paypal', 'transferencia', 'efectivo');

-- Enum para estado del pago
DROP TYPE IF EXISTS estado_pago_enum CASCADE;
CREATE TYPE estado_pago_enum AS ENUM ('pendiente', 'aprobado', 'rechazado', 'reembolsado');

-- ============================================================
-- MÓDULO: USUARIO Y AUTENTICACIÓN
-- ============================================================

-- Tabla: USUARIO
CREATE TABLE usuario (
    id_usuario SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    telefono VARCHAR(20),
    password_hash VARCHAR(255) NOT NULL,
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    tipo_autenticacion tipo_autenticacion_enum DEFAULT 'email',
    activo BOOLEAN DEFAULT TRUE,
    ultima_sesion TIMESTAMP NULL,
    
    CONSTRAINT chk_email_formato CHECK (email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$')
);

COMMENT ON TABLE usuario IS 'Almacena información de los usuarios de la plataforma';
COMMENT ON COLUMN usuario.email IS 'Email único del usuario, usado para autenticación';

-- Tabla: ROL
CREATE TABLE rol (
    id_rol SERIAL PRIMARY KEY,
    nombre_rol VARCHAR(50) NOT NULL UNIQUE,
    descripcion VARCHAR(255)
);

COMMENT ON TABLE rol IS 'Define los roles disponibles en el sistema (admin, vendedor, comprador, etc.)';

-- Tabla: USUARIO_ROL (Tabla asociativa - 4FN)
CREATE TABLE usuario_rol (
    id_usuario INTEGER NOT NULL,
    id_rol INTEGER NOT NULL,
    fecha_asignacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    PRIMARY KEY (id_usuario, id_rol),
    FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario) ON DELETE CASCADE,
    FOREIGN KEY (id_rol) REFERENCES rol(id_rol) ON DELETE CASCADE
);

COMMENT ON TABLE usuario_rol IS 'Relación muchos a muchos entre usuarios y roles (4FN)';

-- Tabla: DIRECCION (3FN - elimina dependencia transitiva)
CREATE TABLE direccion (
    id_direccion SERIAL PRIMARY KEY,
    id_usuario INTEGER NOT NULL,
    alias VARCHAR(50),
    direccion_linea1 VARCHAR(255) NOT NULL,
    direccion_linea2 VARCHAR(255),
    ciudad VARCHAR(100) NOT NULL,
    estado_provincia VARCHAR(100),
    codigo_postal VARCHAR(20),
    pais VARCHAR(100) NOT NULL DEFAULT 'Colombia',
    es_principal BOOLEAN DEFAULT FALSE,
    activa BOOLEAN DEFAULT TRUE,
    
    FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario) ON DELETE CASCADE
);

COMMENT ON TABLE direccion IS 'Direcciones de envío de los usuarios (3FN - sin dependencia transitiva)';

-- Tabla: VENDEDOR (3FN - extensión de usuario)
CREATE TABLE vendedor (
    id_vendedor SERIAL PRIMARY KEY,
    id_usuario INTEGER NOT NULL UNIQUE,
    nombre_tienda VARCHAR(150) NOT NULL,
    email_contacto VARCHAR(150),
    telefono_contacto VARCHAR(20),
    descripcion_tienda TEXT,
    verificado BOOLEAN DEFAULT FALSE,
    fecha_verificacion TIMESTAMP NULL,
    calificacion_promedio NUMERIC(3,2) DEFAULT 0.00,
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario) ON DELETE CASCADE,
    CONSTRAINT chk_calificacion_rango CHECK (calificacion_promedio BETWEEN 0 AND 5)
);

COMMENT ON TABLE vendedor IS 'Información adicional para usuarios que son vendedores (3FN)';

-- ============================================================
-- MÓDULO: PRODUCTO Y CATÁLOGO
-- ============================================================

-- Tabla: CATEGORIA (con soporte para jerarquía)
CREATE TABLE categoria (
    id_categoria SERIAL PRIMARY KEY,
    nombre_categoria VARCHAR(100) NOT NULL UNIQUE,
    descripcion TEXT,
    id_categoria_padre INTEGER NULL,
    activa BOOLEAN DEFAULT TRUE,
    
    FOREIGN KEY (id_categoria_padre) REFERENCES categoria(id_categoria) ON DELETE SET NULL
);

COMMENT ON TABLE categoria IS 'Categorías de productos con soporte para jerarquía (subcategorías)';

-- Tabla: PRODUCTO
CREATE TABLE producto (
    id_producto SERIAL PRIMARY KEY,
    id_vendedor INTEGER NOT NULL,
    nombre VARCHAR(255) NOT NULL,
    descripcion TEXT,
    precio NUMERIC(10,2) NOT NULL,
    inventario_disponible INTEGER DEFAULT 0,
    sku VARCHAR(100) UNIQUE,
    peso NUMERIC(8,2),
    dimensiones VARCHAR(100),
    detalles_envio TEXT,
    activo BOOLEAN DEFAULT TRUE,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (id_vendedor) REFERENCES vendedor(id_vendedor) ON DELETE CASCADE,
    CONSTRAINT chk_precio_positivo CHECK (precio >= 0),
    CONSTRAINT chk_inventario_positivo CHECK (inventario_disponible >= 0)
);

COMMENT ON TABLE producto IS 'Productos disponibles en la plataforma';

-- Tabla: PRODUCTO_CATEGORIA (Tabla asociativa M:N - 4FN)
CREATE TABLE producto_categoria (
    id_producto INTEGER NOT NULL,
    id_categoria INTEGER NOT NULL,
    es_principal BOOLEAN DEFAULT FALSE,
    
    PRIMARY KEY (id_producto, id_categoria),
    FOREIGN KEY (id_producto) REFERENCES producto(id_producto) ON DELETE CASCADE,
    FOREIGN KEY (id_categoria) REFERENCES categoria(id_categoria) ON DELETE CASCADE
);

COMMENT ON TABLE producto_categoria IS 'Relación M:N entre productos y categorías (4FN)';

-- Tabla: IMAGEN_PRODUCTO (1FN - resuelve atributo multivaluado)
CREATE TABLE imagen_producto (
    id_imagen SERIAL PRIMARY KEY,
    id_producto INTEGER NOT NULL,
    url_imagen VARCHAR(500) NOT NULL,
    es_principal BOOLEAN DEFAULT FALSE,
    orden INTEGER DEFAULT 0,
    alt_text VARCHAR(255),
    
    FOREIGN KEY (id_producto) REFERENCES producto(id_producto) ON DELETE CASCADE
);

COMMENT ON TABLE imagen_producto IS 'Múltiples imágenes por producto (1FN - atributo atómico)';

-- ============================================================
-- MÓDULO: PEDIDOS
-- ============================================================

-- Tabla: PEDIDO
CREATE TABLE pedido (
    id_pedido SERIAL PRIMARY KEY,
    id_usuario INTEGER NOT NULL,
    id_direccion_envio INTEGER NOT NULL,
    numero_pedido VARCHAR(50) NOT NULL UNIQUE,
    estado_pedido estado_pedido_enum DEFAULT 'pendiente',
    fecha_pedido TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    subtotal NUMERIC(10,2) NOT NULL,
    impuestos NUMERIC(10,2) DEFAULT 0.00,
    costo_envio NUMERIC(10,2) DEFAULT 0.00,
    descuento NUMERIC(10,2) DEFAULT 0.00,
    total NUMERIC(10,2) NOT NULL,
    notas TEXT,
    numero_seguimiento VARCHAR(100),
    
    FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario) ON DELETE RESTRICT,
    FOREIGN KEY (id_direccion_envio) REFERENCES direccion(id_direccion) ON DELETE RESTRICT,
    CONSTRAINT chk_subtotal_positivo CHECK (subtotal >= 0),
    CONSTRAINT chk_impuestos_positivo CHECK (impuestos >= 0),
    CONSTRAINT chk_costo_envio_positivo CHECK (costo_envio >= 0),
    CONSTRAINT chk_descuento_positivo CHECK (descuento >= 0),
    CONSTRAINT chk_total_positivo CHECK (total >= 0)
);

COMMENT ON TABLE pedido IS 'Pedidos realizados por los usuarios';

-- Tabla: DETALLE_PEDIDO (1FN - resuelve atributos multivaluados)
CREATE TABLE detalle_pedido (
    id_detalle SERIAL PRIMARY KEY,
    id_pedido INTEGER NOT NULL,
    id_producto INTEGER NOT NULL,
    nombre_producto VARCHAR(255) NOT NULL,
    cantidad INTEGER NOT NULL,
    precio_unitario NUMERIC(10,2) NOT NULL,
    subtotal NUMERIC(10,2) NOT NULL,
    
    UNIQUE (id_pedido, id_producto),
    FOREIGN KEY (id_pedido) REFERENCES pedido(id_pedido) ON DELETE CASCADE,
    FOREIGN KEY (id_producto) REFERENCES producto(id_producto) ON DELETE RESTRICT,
    CONSTRAINT chk_cantidad_positiva CHECK (cantidad > 0),
    CONSTRAINT chk_precio_unit_positivo CHECK (precio_unitario >= 0),
    CONSTRAINT chk_subtotal_positivo CHECK (subtotal >= 0)
);

COMMENT ON TABLE detalle_pedido IS 'Items individuales de cada pedido (1FN - sin atributos multivaluados)';

-- ============================================================
-- MÓDULO: PAGOS
-- ============================================================

-- Tabla: PAGO (3FN - separa información de pago)
CREATE TABLE pago (
    id_pago SERIAL PRIMARY KEY,
    id_pedido INTEGER NOT NULL UNIQUE,
    metodo_pago metodo_pago_enum NOT NULL,
    monto NUMERIC(10,2) NOT NULL,
    estado_pago estado_pago_enum DEFAULT 'pendiente',
    fecha_pago TIMESTAMP NULL,
    referencia_transaccion VARCHAR(255),
    ultimos_4_digitos VARCHAR(4),
    nombre_titular VARCHAR(150),
    
    FOREIGN KEY (id_pedido) REFERENCES pedido(id_pedido) ON DELETE CASCADE,
    CONSTRAINT chk_monto_positivo CHECK (monto >= 0)
);

COMMENT ON TABLE pago IS 'Información de pagos de los pedidos (3FN - separada del pedido)';

-- ============================================================
-- MÓDULO: CALIFICACIONES Y RESEÑAS
-- ============================================================

-- Tabla: CALIFICACION
CREATE TABLE calificacion (
    id_calificacion SERIAL PRIMARY KEY,
    id_producto INTEGER NOT NULL,
    id_usuario INTEGER NOT NULL,
    id_pedido INTEGER NOT NULL,
    calificacion_numerica INTEGER NOT NULL,
    comentario TEXT,
    fecha_calificacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    util_count INTEGER DEFAULT 0,
    verificada BOOLEAN DEFAULT FALSE,
    
    UNIQUE (id_usuario, id_producto, id_pedido),
    FOREIGN KEY (id_producto) REFERENCES producto(id_producto) ON DELETE CASCADE,
    FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario) ON DELETE CASCADE,
    FOREIGN KEY (id_pedido) REFERENCES pedido(id_pedido) ON DELETE CASCADE,
    CONSTRAINT chk_calificacion_rango CHECK (calificacion_numerica BETWEEN 1 AND 5)
);

COMMENT ON TABLE calificacion IS 'Calificaciones y reseñas de productos por usuarios';

-- ============================================================
-- MÓDULO: CARRITO DE COMPRAS
-- ============================================================

-- Tabla: CARRITO
CREATE TABLE carrito (
    id_carrito SERIAL PRIMARY KEY,
    id_usuario INTEGER NOT NULL UNIQUE,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario) ON DELETE CASCADE
);

COMMENT ON TABLE carrito IS 'Carrito de compras temporal de cada usuario';

-- Tabla: DETALLE_CARRITO
CREATE TABLE detalle_carrito (
    id_detalle_carrito SERIAL PRIMARY KEY,
    id_carrito INTEGER NOT NULL,
    id_producto INTEGER NOT NULL,
    cantidad INTEGER NOT NULL,
    fecha_agregado TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    UNIQUE (id_carrito, id_producto),
    FOREIGN KEY (id_carrito) REFERENCES carrito(id_carrito) ON DELETE CASCADE,
    FOREIGN KEY (id_producto) REFERENCES producto(id_producto) ON DELETE CASCADE,
    CONSTRAINT chk_cantidad_carrito_positiva CHECK (cantidad > 0)
);

COMMENT ON TABLE detalle_carrito IS 'Items en el carrito de cada usuario';

-- ============================================================
-- ÍNDICES PARA OPTIMIZACIÓN DE CONSULTAS
-- ============================================================

-- Índices en USUARIO
CREATE INDEX idx_usuario_email ON usuario(email);
CREATE INDEX idx_usuario_activo ON usuario(activo);

-- Índices en PRODUCTO
CREATE INDEX idx_producto_vendedor ON producto(id_vendedor);
CREATE INDEX idx_producto_activo ON producto(activo);
CREATE INDEX idx_producto_nombre ON producto(nombre);
CREATE INDEX idx_producto_precio ON producto(precio);

-- Índices en PEDIDO
CREATE INDEX idx_pedido_usuario ON pedido(id_usuario);
CREATE INDEX idx_pedido_estado ON pedido(estado_pedido);
CREATE INDEX idx_pedido_fecha ON pedido(fecha_pedido);
CREATE INDEX idx_pedido_numero ON pedido(numero_pedido);

-- Índices en DETALLE_PEDIDO
CREATE INDEX idx_detalle_pedido ON detalle_pedido(id_pedido);
CREATE INDEX idx_detalle_producto ON detalle_pedido(id_producto);

-- Índices en CALIFICACION
CREATE INDEX idx_calificacion_producto ON calificacion(id_producto);
CREATE INDEX idx_calificacion_usuario ON calificacion(id_usuario);
CREATE INDEX idx_calificacion_fecha ON calificacion(fecha_calificacion);

-- Índices en DIRECCION
CREATE INDEX idx_direccion_usuario ON direccion(id_usuario);
CREATE INDEX idx_direccion_principal ON direccion(id_usuario, es_principal);

-- ============================================================
-- MENSAJE DE CONFIRMACIÓN
-- ============================================================

DO $$
BEGIN
    RAISE NOTICE '✅ Base de datos e-Shopify creada exitosamente';
    RAISE NOTICE '📊 Total de tablas: 15';
    RAISE NOTICE '🔗 Normalización: 1FN, 2FN, 3FN, BCNF, 4FN';
END $$;
