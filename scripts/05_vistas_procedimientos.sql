-- ============================================================
-- Script de Vistas y Procedimientos Almacenados - e-Shopify
-- RDBMS: PostgreSQL 14+
-- Descripción: Vistas y stored procedures útiles
-- ============================================================

-- ============================================================
-- VISTAS (VIEWS)
-- ============================================================

-- Vista: Productos con información completa
CREATE OR REPLACE VIEW v_productos_completo AS
SELECT 
    p.id_producto,
    p.nombre AS nombre_producto,
    p.descripcion,
    p.precio,
    p.inventario_disponible,
    p.sku,
    p.activo,
    v.id_vendedor,
    v.nombre_tienda,
    v.calificacion_promedio AS calificacion_vendedor,
    c.nombre_categoria AS categoria_principal,
    (SELECT url_imagen 
     FROM imagen_producto 
     WHERE id_producto = p.id_producto AND es_principal = TRUE 
     LIMIT 1) AS imagen_principal,
    (SELECT ROUND(AVG(ca.calificacion_numerica)::numeric, 2)
     FROM calificacion ca
     WHERE ca.id_producto = p.id_producto) AS calificacion_producto,
    (SELECT COUNT(*)
     FROM calificacion ca
     WHERE ca.id_producto = p.id_producto) AS numero_resenas
FROM producto p
INNER JOIN vendedor v ON p.id_vendedor = v.id_vendedor
LEFT JOIN producto_categoria pc ON p.id_producto = pc.id_producto AND pc.es_principal = TRUE
LEFT JOIN categoria c ON pc.id_categoria = c.id_categoria
WHERE p.activo = TRUE;

COMMENT ON VIEW v_productos_completo IS 'Vista consolidada de productos con toda su información';

-- Vista: Resumen de pedidos
CREATE OR REPLACE VIEW v_resumen_pedidos AS
SELECT 
    pe.id_pedido,
    pe.numero_pedido,
    pe.estado_pedido,
    pe.fecha_pedido,
    u.id_usuario,
    u.nombre AS nombre_cliente,
    u.email AS email_cliente,
    d.ciudad,
    d.pais,
    COUNT(DISTINCT dp.id_producto) AS cantidad_productos,
    SUM(dp.cantidad) AS total_unidades,
    pe.subtotal,
    pe.impuestos,
    pe.costo_envio,
    pe.descuento,
    pe.total,
    pa.metodo_pago,
    pa.estado_pago,
    pa.fecha_pago
FROM pedido pe
INNER JOIN usuario u ON pe.id_usuario = u.id_usuario
INNER JOIN direccion d ON pe.id_direccion_envio = d.id_direccion
LEFT JOIN detalle_pedido dp ON pe.id_pedido = dp.id_pedido
LEFT JOIN pago pa ON pe.id_pedido = pa.id_pedido
GROUP BY pe.id_pedido, pe.numero_pedido, pe.estado_pedido, pe.fecha_pedido,
         u.id_usuario, u.nombre, u.email, d.ciudad, d.pais,
         pe.subtotal, pe.impuestos, pe.costo_envio, pe.descuento, pe.total,
         pa.metodo_pago, pa.estado_pago, pa.fecha_pago;

COMMENT ON VIEW v_resumen_pedidos IS 'Resumen completo de pedidos con información del cliente y pago';

-- Vista: Productos más vendidos
CREATE OR REPLACE VIEW v_productos_mas_vendidos AS
SELECT 
    p.id_producto,
    p.nombre AS producto,
    v.nombre_tienda AS vendedor,
    COUNT(DISTINCT dp.id_pedido) AS numero_pedidos,
    SUM(dp.cantidad) AS unidades_vendidas,
    SUM(dp.subtotal) AS ingresos_totales,
    ROUND(AVG(dp.precio_unitario)::numeric, 2) AS precio_promedio_venta,
    p.inventario_disponible AS stock_actual
FROM producto p
INNER JOIN vendedor v ON p.id_vendedor = v.id_vendedor
INNER JOIN detalle_pedido dp ON p.id_producto = dp.id_producto
GROUP BY p.id_producto, p.nombre, v.nombre_tienda, p.inventario_disponible
ORDER BY unidades_vendidas DESC;

COMMENT ON VIEW v_productos_mas_vendidos IS 'Ranking de productos más vendidos';

-- Vista: Carritos con valor
CREATE OR REPLACE VIEW v_carritos_activos AS
SELECT 
    c.id_carrito,
    u.id_usuario,
    u.nombre AS usuario,
    u.email,
    c.fecha_creacion,
    c.fecha_actualizacion,
    COUNT(dc.id_producto) AS items_en_carrito,
    SUM(dc.cantidad) AS total_unidades,
    SUM(p.precio * dc.cantidad) AS valor_total_carrito,
    EXTRACT(DAY FROM (CURRENT_TIMESTAMP - c.fecha_actualizacion)) AS dias_inactivo
FROM carrito c
INNER JOIN usuario u ON c.id_usuario = u.id_usuario
LEFT JOIN detalle_carrito dc ON c.id_carrito = dc.id_carrito
LEFT JOIN producto p ON dc.id_producto = p.id_producto
GROUP BY c.id_carrito, u.id_usuario, u.nombre, u.email, 
         c.fecha_creacion, c.fecha_actualizacion;

COMMENT ON VIEW v_carritos_activos IS 'Información de carritos con valor calculado';

-- Vista: Calificaciones con detalles
CREATE OR REPLACE VIEW v_calificaciones_detalle AS
SELECT 
    ca.id_calificacion,
    p.nombre AS producto,
    p.precio AS precio_producto,
    v.nombre_tienda AS vendedor,
    u.nombre AS usuario,
    ca.calificacion_numerica,
    ca.comentario,
    ca.fecha_calificacion,
    ca.verificada,
    ca.util_count,
    pe.numero_pedido
FROM calificacion ca
INNER JOIN producto p ON ca.id_producto = p.id_producto
INNER JOIN vendedor v ON p.id_vendedor = v.id_vendedor
INNER JOIN usuario u ON ca.id_usuario = u.id_usuario
INNER JOIN pedido pe ON ca.id_pedido = pe.id_pedido
ORDER BY ca.fecha_calificacion DESC;

COMMENT ON VIEW v_calificaciones_detalle IS 'Calificaciones con información completa del producto y usuario';

-- Vista: Rendimiento de vendedores
CREATE OR REPLACE VIEW v_rendimiento_vendedores AS
SELECT 
    v.id_vendedor,
    v.nombre_tienda,
    v.verificado,
    v.calificacion_promedio,
    v.fecha_registro,
    COUNT(DISTINCT p.id_producto) AS productos_activos,
    COALESCE(SUM(p.inventario_disponible), 0) AS inventario_total,
    COUNT(DISTINCT dp.id_pedido) AS pedidos_recibidos,
    COALESCE(SUM(dp.cantidad), 0) AS unidades_vendidas,
    COALESCE(SUM(dp.subtotal), 0) AS ingresos_totales,
    COUNT(DISTINCT ca.id_calificacion) AS total_resenas,
    ROUND(AVG(ca.calificacion_numerica)::numeric, 2) AS calificacion_productos
FROM vendedor v
LEFT JOIN producto p ON v.id_vendedor = p.id_vendedor AND p.activo = TRUE
LEFT JOIN detalle_pedido dp ON p.id_producto = dp.id_producto
LEFT JOIN calificacion ca ON p.id_producto = ca.id_producto
GROUP BY v.id_vendedor, v.nombre_tienda, v.verificado, 
         v.calificacion_promedio, v.fecha_registro
ORDER BY ingresos_totales DESC;

COMMENT ON VIEW v_rendimiento_vendedores IS 'Métricas de rendimiento por vendedor';

-- ============================================================
-- PROCEDIMIENTOS ALMACENADOS (STORED PROCEDURES)
-- ============================================================

-- Procedimiento: Crear pedido desde carrito
CREATE OR REPLACE FUNCTION sp_crear_pedido_desde_carrito(
    p_id_usuario INTEGER,
    p_id_direccion INTEGER,
    p_metodo_pago metodo_pago_enum,
    OUT p_id_pedido INTEGER,
    OUT p_numero_pedido VARCHAR,
    OUT p_total NUMERIC
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_subtotal NUMERIC(10,2);
    v_impuestos NUMERIC(10,2);
    v_costo_envio NUMERIC(10,2) := 0;
    v_id_carrito INTEGER;
BEGIN
    -- Obtener ID del carrito
    SELECT id_carrito INTO v_id_carrito
    FROM carrito
    WHERE id_usuario = p_id_usuario;
    
    IF v_id_carrito IS NULL THEN
        RAISE EXCEPTION 'El usuario no tiene un carrito activo';
    END IF;
    
    -- Calcular subtotal
    SELECT COALESCE(SUM(p.precio * dc.cantidad), 0) INTO v_subtotal
    FROM detalle_carrito dc
    INNER JOIN producto p ON dc.id_producto = p.id_producto
    WHERE dc.id_carrito = v_id_carrito;
    
    IF v_subtotal = 0 THEN
        RAISE EXCEPTION 'El carrito está vacío';
    END IF;
    
    -- Calcular impuestos (19% IVA Colombia)
    v_impuestos := v_subtotal * 0.19;
    
    -- Calcular costo de envío (gratis si > 500000)
    IF v_subtotal < 500000 THEN
        v_costo_envio := 25000;
    END IF;
    
    -- Crear pedido
    INSERT INTO pedido (id_usuario, id_direccion_envio, numero_pedido, subtotal, impuestos, costo_envio, total)
    VALUES (
        p_id_usuario, 
        p_id_direccion, 
        NULL, -- Se genera automáticamente por trigger
        v_subtotal, 
        v_impuestos, 
        v_costo_envio,
        v_subtotal + v_impuestos + v_costo_envio
    )
    RETURNING id_pedido, numero_pedido, total INTO p_id_pedido, p_numero_pedido, p_total;
    
    -- Copiar items del carrito al pedido
    INSERT INTO detalle_pedido (id_pedido, id_producto, nombre_producto, cantidad, precio_unitario)
    SELECT 
        p_id_pedido,
        dc.id_producto,
        p.nombre,
        dc.cantidad,
        p.precio
    FROM detalle_carrito dc
    INNER JOIN producto p ON dc.id_producto = p.id_producto
    WHERE dc.id_carrito = v_id_carrito;
    
    -- Crear registro de pago
    INSERT INTO pago (id_pedido, metodo_pago, monto, estado_pago)
    VALUES (p_id_pedido, p_metodo_pago, p_total, 'pendiente');
    
    -- Vaciar carrito
    DELETE FROM detalle_carrito WHERE id_carrito = v_id_carrito;
    
    RAISE NOTICE 'Pedido % creado exitosamente. Total: $%', p_numero_pedido, p_total;
END;
$$;

COMMENT ON FUNCTION sp_crear_pedido_desde_carrito IS 'Convierte el carrito del usuario en un pedido';

-- Procedimiento: Agregar producto al carrito
CREATE OR REPLACE FUNCTION sp_agregar_al_carrito(
    p_id_usuario INTEGER,
    p_id_producto INTEGER,
    p_cantidad INTEGER
)
RETURNS VOID
LANGUAGE plpgsql
AS $$
DECLARE
    v_id_carrito INTEGER;
    v_inventario INTEGER;
    v_cantidad_actual INTEGER := 0;
BEGIN
    -- Validar cantidad
    IF p_cantidad <= 0 THEN
        RAISE EXCEPTION 'La cantidad debe ser mayor a 0';
    END IF;
    
    -- Verificar inventario
    SELECT inventario_disponible INTO v_inventario
    FROM producto
    WHERE id_producto = p_id_producto AND activo = TRUE;
    
    IF v_inventario IS NULL THEN
        RAISE EXCEPTION 'Producto no encontrado o no disponible';
    END IF;
    
    -- Obtener o crear carrito
    SELECT id_carrito INTO v_id_carrito
    FROM carrito
    WHERE id_usuario = p_id_usuario;
    
    IF v_id_carrito IS NULL THEN
        INSERT INTO carrito (id_usuario)
        VALUES (p_id_usuario)
        RETURNING id_carrito INTO v_id_carrito;
    END IF;
    
    -- Verificar si el producto ya está en el carrito
    SELECT cantidad INTO v_cantidad_actual
    FROM detalle_carrito
    WHERE id_carrito = v_id_carrito AND id_producto = p_id_producto;
    
    -- Validar stock total
    IF (COALESCE(v_cantidad_actual, 0) + p_cantidad) > v_inventario THEN
        RAISE EXCEPTION 'Stock insuficiente. Disponible: %, En carrito: %, Solicitado: %', 
            v_inventario, COALESCE(v_cantidad_actual, 0), p_cantidad;
    END IF;
    
    -- Insertar o actualizar
    IF v_cantidad_actual IS NULL THEN
        INSERT INTO detalle_carrito (id_carrito, id_producto, cantidad)
        VALUES (v_id_carrito, p_id_producto, p_cantidad);
    ELSE
        UPDATE detalle_carrito
        SET cantidad = cantidad + p_cantidad,
            fecha_agregado = CURRENT_TIMESTAMP
        WHERE id_carrito = v_id_carrito AND id_producto = p_id_producto;
    END IF;
    
    RAISE NOTICE 'Producto agregado al carrito exitosamente';
END;
$$;

COMMENT ON FUNCTION sp_agregar_al_carrito IS 'Agrega un producto al carrito del usuario';

-- Procedimiento: Actualizar estado del pedido
CREATE OR REPLACE FUNCTION sp_actualizar_estado_pedido(
    p_id_pedido INTEGER,
    p_nuevo_estado estado_pedido_enum,
    p_numero_seguimiento VARCHAR DEFAULT NULL
)
RETURNS VOID
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE pedido
    SET estado_pedido = p_nuevo_estado,
        numero_seguimiento = COALESCE(p_numero_seguimiento, numero_seguimiento)
    WHERE id_pedido = p_id_pedido;
    
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Pedido no encontrado';
    END IF;
    
    RAISE NOTICE 'Estado del pedido actualizado a: %', p_nuevo_estado;
END;
$$;

COMMENT ON FUNCTION sp_actualizar_estado_pedido IS 'Actualiza el estado de un pedido';

-- Procedimiento: Obtener estadísticas del vendedor
CREATE OR REPLACE FUNCTION sp_estadisticas_vendedor(p_id_vendedor INTEGER)
RETURNS TABLE (
    metrica VARCHAR,
    valor TEXT
)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT 'Productos activos'::VARCHAR, COUNT(DISTINCT p.id_producto)::TEXT
    FROM producto p
    WHERE p.id_vendedor = p_id_vendedor AND p.activo = TRUE
    
    UNION ALL
    
    SELECT 'Total vendido', TO_CHAR(COALESCE(SUM(dp.subtotal), 0), 'FM$999,999,999.00')
    FROM producto p
    INNER JOIN detalle_pedido dp ON p.id_producto = dp.id_producto
    WHERE p.id_vendedor = p_id_vendedor
    
    UNION ALL
    
    SELECT 'Pedidos recibidos', COUNT(DISTINCT dp.id_pedido)::TEXT
    FROM producto p
    INNER JOIN detalle_pedido dp ON p.id_producto = dp.id_producto
    WHERE p.id_vendedor = p_id_vendedor
    
    UNION ALL
    
    SELECT 'Calificación promedio', COALESCE(ROUND(AVG(ca.calificacion_numerica)::numeric, 2)::TEXT, 'Sin calificaciones')
    FROM producto p
    INNER JOIN calificacion ca ON p.id_producto = ca.id_producto
    WHERE p.id_vendedor = p_id_vendedor;
END;
$$;

COMMENT ON FUNCTION sp_estadisticas_vendedor IS 'Retorna estadísticas del vendedor';

-- ============================================================
-- MENSAJE DE CONFIRMACIÓN
-- ============================================================

DO $$
BEGIN
    RAISE NOTICE '✅ Vistas y procedimientos almacenados creados exitosamente';
    RAISE NOTICE '📊 Total de vistas: 6';
    RAISE NOTICE '⚙️  Total de procedimientos: 4';
END $$;
