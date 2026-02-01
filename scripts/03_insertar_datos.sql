-- ============================================================
-- Script de Datos de Prueba - e-Shopify
-- RDBMS: PostgreSQL 14+
-- Descripción: Datos realistas para pruebas
-- ============================================================

-- ============================================================
-- PASO 5: INSERTAR DATOS DE PRUEBA
-- ============================================================

-- Limpiar datos existentes (en orden inverso por FK)
TRUNCATE TABLE detalle_carrito, carrito, calificacion, pago, detalle_pedido, pedido,
               imagen_producto, producto_categoria, producto, categoria, vendedor,
               direccion, usuario_rol, rol, usuario RESTART IDENTITY CASCADE;

-- ============================================================
-- MÓDULO: USUARIO Y AUTENTICACIÓN
-- ============================================================

-- Insertar ROLES
INSERT INTO rol (nombre_rol, descripcion) VALUES
('administrador', 'Administrador del sistema con acceso completo'),
('vendedor', 'Usuario que puede vender productos en la plataforma'),
('comprador', 'Usuario que puede comprar productos'),
('moderador', 'Usuario que puede moderar contenido y reseñas');

-- Insertar USUARIOS
INSERT INTO usuario (nombre, email, telefono, password_hash, tipo_autenticacion, activo) VALUES
('Juan Pérez', 'juan.perez@email.com', '+57 300 123 4567', '$2a$10$N9qo8uLOickgx2ZMRZoMy.LzKDCJg3J3cvJhLZQK1Q9z8hZ8Kj9yK', 'email', TRUE),
('María García', 'maria.garcia@email.com', '+57 301 234 5678', '$2a$10$N9qo8uLOickgx2ZMRZoMy.LzKDCJg3J3cvJhLZQK1Q9z8hZ8Kj9yK', 'email', TRUE),
('Carlos Rodríguez', 'carlos.rodriguez@email.com', '+57 302 345 6789', '$2a$10$N9qo8uLOickgx2ZMRZoMy.LzKDCJg3J3cvJhLZQK1Q9z8hZ8Kj9yK', 'google', TRUE),
('Ana Martínez', 'ana.martinez@email.com', '+57 303 456 7890', '$2a$10$N9qo8uLOickgx2ZMRZoMy.LzKDCJg3J3cvJhLZQK1Q9z8hZ8Kj9yK', 'email', TRUE),
('Luis Hernández', 'luis.hernandez@email.com', '+57 304 567 8901', '$2a$10$N9qo8uLOickgx2ZMRZoMy.LzKDCJg3J3cvJhLZQK1Q9z8hZ8Kj9yK', 'facebook', TRUE),
('Laura González', 'laura.gonzalez@email.com', '+57 305 678 9012', '$2a$10$N9qo8uLOickgx2ZMRZoMy.LzKDCJg3J3cvJhLZQK1Q9z8hZ8Kj9yK', 'email', TRUE),
('Pedro Sánchez', 'pedro.sanchez@email.com', '+57 306 789 0123', '$2a$10$N9qo8uLOickgx2ZMRZoMy.LzKDCJg3J3cvJhLZQK1Q9z8hZ8Kj9yK', 'email', TRUE),
('Sofia López', 'sofia.lopez@email.com', '+57 307 890 1234', '$2a$10$N9qo8uLOickgx2ZMRZoMy.LzKDCJg3J3cvJhLZQK1Q9z8hZ8Kj9yK', 'email', TRUE),
('Diego Ramírez', 'diego.ramirez@email.com', '+57 308 901 2345', '$2a$10$N9qo8uLOickgx2ZMRZoMy.LzKDCJg3J3cvJhLZQK1Q9z8hZ8Kj9yK', 'email', TRUE),
('Valentina Torres', 'valentina.torres@email.com', '+57 309 012 3456', '$2a$10$N9qo8uLOickgx2ZMRZoMy.LzKDCJg3J3cvJhLZQK1Q9z8hZ8Kj9yK', 'google', TRUE);

-- Asignar ROLES a usuarios
INSERT INTO usuario_rol (id_usuario, id_rol) VALUES
(1, 3), -- Juan es comprador
(2, 2), -- María es vendedora
(2, 3), -- María también es compradora
(3, 2), -- Carlos es vendedor
(3, 3), -- Carlos también es comprador
(4, 3), -- Ana es compradora
(5, 2), -- Luis es vendedor
(5, 3), -- Luis también es comprador
(6, 3), -- Laura es compradora
(7, 3), -- Pedro es comprador
(8, 3), -- Sofia es compradora
(9, 3), -- Diego es comprador
(10, 1), -- Valentina es administradora
(10, 3); -- Valentina también es compradora

-- Insertar DIRECCIONES
INSERT INTO direccion (id_usuario, alias, direccion_linea1, direccion_linea2, ciudad, estado_provincia, codigo_postal, pais, es_principal) VALUES
(1, 'Casa', 'Calle 45 #23-15', 'Apto 301', 'Bogotá', 'Cundinamarca', '110111', 'Colombia', TRUE),
(1, 'Oficina', 'Carrera 7 #71-21', 'Torre B Piso 10', 'Bogotá', 'Cundinamarca', '110231', 'Colombia', FALSE),
(2, 'Casa', 'Avenida El Poblado #14-32', NULL, 'Medellín', 'Antioquia', '050021', 'Colombia', TRUE),
(3, 'Residencia', 'Calle 5 Norte #23-50', NULL, 'Cali', 'Valle del Cauca', '760001', 'Colombia', TRUE),
(4, 'Casa', 'Carrera 15 #85-40', NULL, 'Bogotá', 'Cundinamarca', '110221', 'Colombia', TRUE),
(5, 'Casa', 'Calle 100 #18-30', 'Casa 5', 'Barranquilla', 'Atlántico', '080001', 'Colombia', TRUE),
(6, 'Casa', 'Transversal 23 #45-67', NULL, 'Cartagena', 'Bolívar', '130001', 'Colombia', TRUE),
(7, 'Domicilio', 'Diagonal 15 #28-35', NULL, 'Bucaramanga', 'Santander', '680001', 'Colombia', TRUE),
(8, 'Casa', 'Calle 72 #10-34', 'Apto 502', 'Bogotá', 'Cundinamarca', '110221', 'Colombia', TRUE),
(9, 'Casa', 'Carrera 43A #1-50', NULL, 'Medellín', 'Antioquia', '050001', 'Colombia', TRUE),
(10, 'Casa', 'Calle 85 #48-21', NULL, 'Bogotá', 'Cundinamarca', '110221', 'Colombia', TRUE);

-- Insertar VENDEDORES
INSERT INTO vendedor (id_usuario, nombre_tienda, email_contacto, telefono_contacto, descripcion_tienda, verificado, fecha_verificacion) VALUES
(2, 'TechStore Colombia', 'ventas@techstore.co', '+57 301 234 5678', 'Especialistas en tecnología y electrónica de última generación', TRUE, '2024-01-15 10:00:00'),
(3, 'Moda Urbana', 'info@modaurbana.co', '+57 302 345 6789', 'Ropa y accesorios de moda para todas las edades', TRUE, '2024-02-01 14:30:00'),
(5, 'Hogar & Estilo', 'contacto@hogaryestilo.co', '+57 304 567 8901', 'Todo para decorar y equipar tu hogar con estilo', TRUE, '2024-01-20 09:00:00');

-- ============================================================
-- MÓDULO: CATEGORÍAS Y PRODUCTOS
-- ============================================================

-- Insertar CATEGORÍAS principales
INSERT INTO categoria (nombre_categoria, descripcion, id_categoria_padre) VALUES
('Electrónicos', 'Productos electrónicos y tecnología', NULL),
('Ropa y Accesorios', 'Vestimenta y complementos de moda', NULL),
('Hogar y Decoración', 'Artículos para el hogar', NULL),
('Deportes y Fitness', 'Equipamiento deportivo', NULL),
('Libros y Medios', 'Libros físicos, ebooks y contenido digital', NULL);

-- Insertar SUBCATEGORÍAS
INSERT INTO categoria (nombre_categoria, descripcion, id_categoria_padre) VALUES
('Smartphones', 'Teléfonos inteligentes y celulares', 1),
('Laptops', 'Computadoras portátiles', 1),
('Tablets', 'Tabletas y iPads', 1),
('Audífonos', 'Auriculares y audífonos', 1),
('Accesorios Tech', 'Accesorios para dispositivos electrónicos', 1),
('Ropa Hombre', 'Vestimenta masculina', 2),
('Ropa Mujer', 'Vestimenta femenina', 2),
('Calzado', 'Zapatos y sandalias', 2),
('Joyería', 'Joyas y bisutería', 2),
('Muebles', 'Muebles para el hogar', 3),
('Decoración', 'Artículos decorativos', 3),
('Cocina', 'Utensilios y electrodomésticos de cocina', 3);

-- Insertar PRODUCTOS
INSERT INTO producto (id_vendedor, nombre, descripcion, precio, inventario_disponible, sku, peso, activo) VALUES
-- Productos de TechStore (vendedor 1)
(1, 'iPhone 15 Pro 256GB', 'Último modelo de Apple con chip A17 Pro, cámara de 48MP y pantalla Super Retina XDR', 4599000.00, 15, 'TECH-IP15P-256', 0.187, TRUE),
(1, 'Samsung Galaxy S24 Ultra', 'Smartphone premium con S Pen, cámara de 200MP y pantalla Dynamic AMOLED 2X', 4899000.00, 12, 'TECH-SGS24U', 0.232, TRUE),
(1, 'MacBook Air M3 13"', 'Laptop ultraligera con chip M3, 16GB RAM, 512GB SSD', 5499000.00, 8, 'TECH-MBA-M3-13', 1.24, TRUE),
(1, 'iPad Pro 11" M2', 'Tablet profesional con chip M2, pantalla Liquid Retina', 3799000.00, 10, 'TECH-IPP11-M2', 0.466, TRUE),
(1, 'AirPods Pro 2', 'Audífonos inalámbricos con cancelación de ruido activa', 899000.00, 25, 'TECH-APP2', 0.056, TRUE),
(1, 'Dell XPS 15', 'Laptop premium con Intel i7, 32GB RAM, RTX 4050', 6299000.00, 5, 'TECH-DXPS15', 1.92, TRUE),
(1, 'Samsung Galaxy Tab S9', 'Tablet Android premium con S Pen incluido', 2899000.00, 15, 'TECH-SGTS9', 0.498, TRUE),
(1, 'Sony WH-1000XM5', 'Audífonos premium con la mejor cancelación de ruido', 1299000.00, 20, 'TECH-SXIM5', 0.250, TRUE),
(1, 'Apple Watch Series 9', 'Smartwatch con GPS, monitor de salud avanzado', 1899000.00, 18, 'TECH-AWS9', 0.032, TRUE),
(1, 'Logitech MX Master 3S', 'Mouse ergonómico inalámbrico para productividad', 349000.00, 30, 'TECH-LMXM3S', 0.141, TRUE),

-- Productos de Moda Urbana (vendedor 2)
(2, 'Chaqueta Cuero Hombre', 'Chaqueta de cuero genuino, estilo motociclista', 450000.00, 20, 'MODA-CCH-01', 1.2, TRUE),
(2, 'Vestido Casual Mujer', 'Vestido elegante perfecto para cualquier ocasión', 189000.00, 35, 'MODA-VCM-01', 0.3, TRUE),
(2, 'Jeans Premium Hombre', 'Jeans de mezclilla premium, corte slim fit', 169000.00, 50, 'MODA-JPH-01', 0.6, TRUE),
(2, 'Blusa Seda Mujer', 'Blusa de seda 100% natural, varios colores', 145000.00, 28, 'MODA-BSM-01', 0.15, TRUE),
(2, 'Zapatillas Deportivas', 'Zapatillas running con tecnología de amortiguación', 299000.00, 40, 'MODA-ZD-01', 0.8, TRUE),
(2, 'Bolso Cuero Mujer', 'Bolso de mano en cuero legítimo', 279000.00, 15, 'MODA-BCM-01', 0.5, TRUE),
(2, 'Reloj Elegante Hombre', 'Reloj análogo con correa de cuero', 389000.00, 12, 'MODA-REH-01', 0.15, TRUE),
(2, 'Bufanda Lana', 'Bufanda de lana merino, perfecta para invierno', 89000.00, 45, 'MODA-BL-01', 0.2, TRUE),

-- Productos de Hogar & Estilo (vendedor 3)
(3, 'Sofá Seccional 3 Piezas', 'Sofá moderno en tela premium, color gris', 2890000.00, 6, 'HOGAR-SS3P-GR', 85.0, TRUE),
(3, 'Comedor 6 Puestos', 'Mesa de comedor en madera con 6 sillas tapizadas', 1799000.00, 8, 'HOGAR-COM6P', 65.0, TRUE),
(3, 'Lámpara de Pie Moderna', 'Lámpara decorativa de diseño minimalista', 349000.00, 20, 'HOGAR-LPM-01', 3.5, TRUE),
(3, 'Juego de Sábanas Queen', 'Sábanas 100% algodón egipcio, 400 hilos', 189000.00, 30, 'HOGAR-JSQ-01', 1.2, TRUE),
(3, 'Espejo Decorativo Grande', 'Espejo con marco dorado, estilo vintage', 429000.00, 12, 'HOGAR-EDG-01', 8.5, TRUE),
(3, 'Set Ollas Acero Inoxidable', 'Juego de 12 piezas en acero quirúrgico', 499000.00, 18, 'HOGAR-SOAI-12', 6.8, TRUE),
(3, 'Cojines Decorativos Set 4', 'Set de 4 cojines en diferentes texturas', 129000.00, 35, 'HOGAR-CD4-01', 1.5, TRUE),
(3, 'Tapete Sala Grande', 'Tapete moderno 200x300cm, varios diseños', 589000.00, 15, 'HOGAR-TSG-01', 12.0, TRUE);

-- Relacionar productos con categorías
INSERT INTO producto_categoria (id_producto, id_categoria, es_principal) VALUES
-- Electrónicos
(1, 6, TRUE),  -- iPhone - Smartphones
(2, 6, TRUE),  -- Samsung - Smartphones
(3, 7, TRUE),  -- MacBook - Laptops
(4, 8, TRUE),  -- iPad - Tablets
(5, 9, TRUE),  -- AirPods - Audífonos
(6, 7, TRUE),  -- Dell - Laptops
(7, 8, TRUE),  -- Galaxy Tab - Tablets
(8, 9, TRUE),  -- Sony - Audífonos
(9, 10, TRUE), -- Apple Watch - Accesorios
(10, 10, TRUE), -- Logitech - Accesorios

-- Ropa y Accesorios
(11, 11, TRUE), -- Chaqueta - Ropa Hombre
(12, 12, TRUE), -- Vestido - Ropa Mujer
(13, 11, TRUE), -- Jeans - Ropa Hombre
(14, 12, TRUE), -- Blusa - Ropa Mujer
(15, 13, TRUE), -- Zapatillas - Calzado
(16, 14, TRUE), -- Bolso - Joyería
(17, 14, TRUE), -- Reloj - Joyería
(18, 2, TRUE),  -- Bufanda - Ropa y Accesorios

-- Hogar
(19, 15, TRUE), -- Sofá - Muebles
(20, 15, TRUE), -- Comedor - Muebles
(21, 16, TRUE), -- Lámpara - Decoración
(22, 16, TRUE), -- Sábanas - Decoración
(23, 16, TRUE), -- Espejo - Decoración
(24, 17, TRUE), -- Ollas - Cocina
(25, 16, TRUE), -- Cojines - Decoración
(26, 16, TRUE); -- Tapete - Decoración

-- Insertar IMÁGENES de productos
INSERT INTO imagen_producto (id_producto, url_imagen, es_principal, orden, alt_text) VALUES
-- iPhone 15 Pro
(1, 'https://images.eshopify.com/iphone15pro-front.jpg', TRUE, 1, 'iPhone 15 Pro vista frontal'),
(1, 'https://images.eshopify.com/iphone15pro-back.jpg', FALSE, 2, 'iPhone 15 Pro vista trasera'),
(1, 'https://images.eshopify.com/iphone15pro-side.jpg', FALSE, 3, 'iPhone 15 Pro vista lateral'),

-- Samsung Galaxy S24
(2, 'https://images.eshopify.com/galaxys24-main.jpg', TRUE, 1, 'Samsung Galaxy S24 Ultra'),
(2, 'https://images.eshopify.com/galaxys24-camera.jpg', FALSE, 2, 'Sistema de cámaras'),

-- MacBook Air M3
(3, 'https://images.eshopify.com/macbookair-m3.jpg', TRUE, 1, 'MacBook Air M3'),
(3, 'https://images.eshopify.com/macbookair-open.jpg', FALSE, 2, 'MacBook Air abierto'),

-- Otros productos (principal)
(4, 'https://images.eshopify.com/ipadpro-11.jpg', TRUE, 1, 'iPad Pro 11'),
(5, 'https://images.eshopify.com/airpodspro2.jpg', TRUE, 1, 'AirPods Pro 2'),
(6, 'https://images.eshopify.com/dell-xps15.jpg', TRUE, 1, 'Dell XPS 15'),
(7, 'https://images.eshopify.com/galaxy-tabs9.jpg', TRUE, 1, 'Galaxy Tab S9'),
(8, 'https://images.eshopify.com/sony-wh1000xm5.jpg', TRUE, 1, 'Sony WH-1000XM5'),
(9, 'https://images.eshopify.com/applewatch-s9.jpg', TRUE, 1, 'Apple Watch Series 9'),
(10, 'https://images.eshopify.com/logitech-mx3s.jpg', TRUE, 1, 'Logitech MX Master 3S'),

-- Ropa
(11, 'https://images.eshopify.com/chaqueta-cuero.jpg', TRUE, 1, 'Chaqueta de cuero'),
(12, 'https://images.eshopify.com/vestido-casual.jpg', TRUE, 1, 'Vestido casual'),
(13, 'https://images.eshopify.com/jeans-premium.jpg', TRUE, 1, 'Jeans premium'),
(14, 'https://images.eshopify.com/blusa-seda.jpg', TRUE, 1, 'Blusa de seda'),
(15, 'https://images.eshopify.com/zapatillas-running.jpg', TRUE, 1, 'Zapatillas deportivas'),
(16, 'https://images.eshopify.com/bolso-cuero.jpg', TRUE, 1, 'Bolso de cuero'),
(17, 'https://images.eshopify.com/reloj-elegante.jpg', TRUE, 1, 'Reloj elegante'),
(18, 'https://images.eshopify.com/bufanda-lana.jpg', TRUE, 1, 'Bufanda de lana'),

-- Hogar
(19, 'https://images.eshopify.com/sofa-seccional.jpg', TRUE, 1, 'Sofá seccional'),
(20, 'https://images.eshopify.com/comedor-6p.jpg', TRUE, 1, 'Comedor 6 puestos'),
(21, 'https://images.eshopify.com/lampara-pie.jpg', TRUE, 1, 'Lámpara de pie'),
(22, 'https://images.eshopify.com/sabanas-queen.jpg', TRUE, 1, 'Juego de sábanas'),
(23, 'https://images.eshopify.com/espejo-decorativo.jpg', TRUE, 1, 'Espejo decorativo'),
(24, 'https://images.eshopify.com/set-ollas.jpg', TRUE, 1, 'Set de ollas'),
(25, 'https://images.eshopify.com/cojines-decorativos.jpg', TRUE, 1, 'Cojines decorativos'),
(26, 'https://images.eshopify.com/tapete-sala.jpg', TRUE, 1, 'Tapete para sala');

-- ============================================================
-- MÓDULO: CARRITOS Y PEDIDOS
-- ============================================================

-- Crear carritos para algunos usuarios
INSERT INTO carrito (id_usuario) VALUES (1), (4), (6), (7), (8);

-- Agregar productos a los carritos
INSERT INTO detalle_carrito (id_carrito, id_producto, cantidad) VALUES
-- Carrito de Juan (id_carrito 1)
(1, 1, 1),  -- iPhone 15 Pro
(1, 5, 2),  -- AirPods Pro (2 unidades)
(1, 9, 1),  -- Apple Watch

-- Carrito de Ana (id_carrito 2)
(2, 12, 2), -- Vestido (2 unidades)
(2, 14, 1), -- Blusa
(2, 16, 1), -- Bolso

-- Carrito de Laura (id_carrito 3)
(3, 19, 1), -- Sofá
(3, 21, 2), -- Lámpara (2 unidades)

-- Carrito de Pedro (id_carrito 4)
(4, 3, 1),  -- MacBook Air
(4, 10, 1), -- Mouse Logitech

-- Carrito de Sofia (id_carrito 5)
(5, 22, 1), -- Sábanas
(5, 25, 2); -- Cojines (2 sets)

-- Crear PEDIDOS completados
INSERT INTO pedido (id_usuario, id_direccion_envio, numero_pedido, estado_pedido, fecha_pedido, subtotal, impuestos, costo_envio, descuento, total) VALUES
(1, 1, 'PED-202601-000001', 'entregado', '2026-01-10 14:30:00', 2500000.00, 475000.00, 0.00, 0.00, 2975000.00),
(4, 5, 'PED-202601-000002', 'entregado', '2026-01-12 10:15:00', 450000.00, 85500.00, 25000.00, 0.00, 560500.00),
(6, 7, 'PED-202601-000003', 'enviado', '2026-01-15 16:45:00', 1799000.00, 341810.00, 50000.00, 0.00, 2190810.00),
(7, 8, 'PED-202601-000004', 'procesando', '2026-01-18 09:20:00', 899000.00, 170810.00, 0.00, 0.00, 1069810.00),
(8, 9, 'PED-202601-000005', 'entregado', '2026-01-20 11:30:00', 589000.00, 111910.00, 30000.00, 50000.00, 680910.00);

-- Insertar DETALLES de los pedidos
INSERT INTO detalle_pedido (id_pedido, id_producto, nombre_producto, cantidad, precio_unitario) VALUES
-- Pedido 1 (Juan)
(1, 2, 'Samsung Galaxy S24 Ultra', 1, 4899000.00),
(1, 8, 'Sony WH-1000XM5', 1, 1299000.00),

-- Pedido 2 (Ana)
(2, 11, 'Chaqueta Cuero Hombre', 1, 450000.00),

-- Pedido 3 (Laura)
(3, 20, 'Comedor 6 Puestos', 1, 1799000.00),

-- Pedido 4 (Pedro)
(4, 5, 'AirPods Pro 2', 1, 899000.00),

-- Pedido 5 (Sofia)
(5, 26, 'Tapete Sala Grande', 1, 589000.00);

-- Insertar PAGOS
INSERT INTO pago (id_pedido, metodo_pago, monto, estado_pago, fecha_pago, referencia_transaccion, ultimos_4_digitos, nombre_titular) VALUES
(1, 'tarjeta_credito', 2975000.00, 'aprobado', '2026-01-10 14:35:00', 'TXN-2026011014350001', '4532', 'Juan Pérez'),
(2, 'tarjeta_debito', 560500.00, 'aprobado', '2026-01-12 10:20:00', 'TXN-2026011210200002', '6789', 'Ana Martínez'),
(3, 'paypal', 2190810.00, 'aprobado', '2026-01-15 16:50:00', 'PAYPAL-20260115165000', NULL, 'Laura González'),
(4, 'tarjeta_credito', 1069810.00, 'pendiente', NULL, NULL, '1234', 'Pedro Sánchez'),
(5, 'efectivo', 680910.00, 'aprobado', '2026-01-20 11:35:00', 'EFECTY-202601201135', NULL, 'Sofia López');

-- Insertar CALIFICACIONES
INSERT INTO calificacion (id_producto, id_usuario, id_pedido, calificacion_numerica, comentario, verificada) VALUES
-- Calificaciones del pedido 1
(2, 1, 1, 5, 'Excelente teléfono, la cámara es increíble y la batería dura todo el día. Muy recomendado!', TRUE),
(8, 1, 1, 5, 'Los mejores audífonos que he tenido. La cancelación de ruido es perfecta.', TRUE),

-- Calificaciones del pedido 2
(11, 4, 2, 4, 'Buena calidad de cuero, aunque la talla vino un poco ajustada. El diseño es muy bonito.', TRUE),

-- Calificación del pedido 5
(26, 8, 5, 5, 'Tapete hermoso, excelente calidad y los colores son tal cual las fotos. Llegó en perfectas condiciones.', TRUE);

-- ============================================================
-- MENSAJE DE CONFIRMACIÓN
-- ============================================================

DO $$
DECLARE
    v_usuarios INTEGER;
    v_productos INTEGER;
    v_pedidos INTEGER;
    v_calificaciones INTEGER;
BEGIN
    SELECT COUNT(*) INTO v_usuarios FROM usuario;
    SELECT COUNT(*) INTO v_productos FROM producto;
    SELECT COUNT(*) INTO v_pedidos FROM pedido;
    SELECT COUNT(*) INTO v_calificaciones FROM calificacion;
    
    RAISE NOTICE '✅ Datos de prueba insertados exitosamente';
    RAISE NOTICE '👥 Usuarios: %', v_usuarios;
    RAISE NOTICE '📦 Productos: %', v_productos;
    RAISE NOTICE '🛒 Pedidos: %', v_pedidos;
    RAISE NOTICE '⭐ Calificaciones: %', v_calificaciones;
END $$;
