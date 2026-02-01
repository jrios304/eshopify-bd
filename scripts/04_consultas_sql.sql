-- ============================================================
-- Script de Consultas SQL - e-Shopify
-- RDBMS: PostgreSQL 14+
-- Descripción: Consultas para validar la BD y demostrar funcionalidad
-- ============================================================

-- ============================================================
-- PASO 6: CONSULTAS SQL DE PRUEBA
-- ============================================================

\echo ''
\echo '========================================='
\echo 'CONSULTAS SQL - e-Shopify'
\echo '========================================='
\echo ''

-- ============================================================
-- CONSULTA 1: Obtener todos los productos de una categoría específica
-- ============================================================
\echo '1. PRODUCTOS DE LA CATEGORÍA "SMARTPHONES"'
\echo '-------------------------------------------'

SELECT 
    p.id_producto,
    p.nombre AS producto,
    p.precio,
    p.inventario_disponible AS stock,
    v.nombre_tienda AS vendedor,
    c.nombre_categoria AS categoria
FROM producto p
INNER JOIN producto_categoria pc ON p.id_producto = pc.id_producto
INNER JOIN categoria c ON pc.id_categoria = c.id_categoria
INNER JOIN vendedor v ON p.id_vendedor = v.id_vendedor
WHERE c.nombre_categoria = 'Smartphones'
  AND p.activo = TRUE
ORDER BY p.precio DESC;

\echo ''

-- ============================================================
-- CONSULTA 2: Obtener detalles de un pedido y productos asociados
-- ============================================================
\echo '2. DETALLE COMPLETO DEL PEDIDO #1'
\echo '-------------------------------------------'

SELECT 
    pe.numero_pedido,
    pe.estado_pedido,
    pe.fecha_pedido,
    u.nombre AS cliente,
    u.email,
    d.direccion_linea1 || ', ' || d.ciudad AS direccion_envio,
    dp.nombre_producto,
    dp.cantidad,
    dp.precio_unitario,
    dp.subtotal,
    pe.total AS total_pedido,
    pa.metodo_pago,
    pa.estado_pago
FROM pedido pe
INNER JOIN usuario u ON pe.id_usuario = u.id_usuario
INNER JOIN direccion d ON pe.id_direccion_envio = d.id_direccion
INNER JOIN detalle_pedido dp ON pe.id_pedido = dp.id_pedido
LEFT JOIN pago pa ON pe.id_pedido = pa.id_pedido
WHERE pe.id_pedido = 1
ORDER BY dp.id_detalle;

\echo ''

-- ============================================================
-- CONSULTA 3: Encontrar el producto más caro
-- ============================================================
\echo '3. PRODUCTO MÁS CARO DE LA TIENDA'
\echo '-------------------------------------------'

SELECT 
    p.id_producto,
    p.nombre AS producto,
    p.precio,
    v.nombre_tienda AS vendedor,
    c.nombre_categoria AS categoria,
    p.descripcion
FROM producto p
INNER JOIN vendedor v ON p.id_vendedor = v.id_vendedor
INNER JOIN producto_categoria pc ON p.id_producto = pc.id_producto AND pc.es_principal = TRUE
INNER JOIN categoria c ON pc.id_categoria = c.id_categoria
WHERE p.activo = TRUE
ORDER BY p.precio DESC
LIMIT 1;

\echo ''

-- ============================================================
-- CONSULTA 4: Cantidad total de productos en el carrito de un usuario
-- ============================================================
\echo '4. CONTENIDO DEL CARRITO DEL USUARIO "JUAN PÉREZ"'
\echo '-------------------------------------------'

SELECT 
    u.nombre AS usuario,
    p.nombre AS producto,
    p.precio AS precio_unitario,
    dc.cantidad,
    (p.precio * dc.cantidad) AS subtotal
FROM carrito c
INNER JOIN usuario u ON c.id_usuario = u.id_usuario
INNER JOIN detalle_carrito dc ON c.id_carrito = dc.id_carrito
INNER JOIN producto p ON dc.id_producto = p.id_producto
WHERE u.nombre = 'Juan Pérez';

\echo ''
\echo 'RESUMEN DEL CARRITO:'

SELECT 
    u.nombre AS usuario,
    COUNT(dc.id_producto) AS cantidad_items,
    SUM(dc.cantidad) AS total_unidades,
    SUM(p.precio * dc.cantidad) AS total_carrito
FROM carrito c
INNER JOIN usuario u ON c.id_usuario = u.id_usuario
INNER JOIN detalle_carrito dc ON c.id_carrito = dc.id_carrito
INNER JOIN producto p ON dc.id_producto = p.id_producto
WHERE u.nombre = 'Juan Pérez'
GROUP BY u.id_usuario, u.nombre;

\echo ''

-- ============================================================
-- CONSULTA 5: Productos con calificaciones superiores a 4.5
-- ============================================================
\echo '5. PRODUCTOS CON CALIFICACIÓN SUPERIOR A 4.5'
\echo '-------------------------------------------'

SELECT 
    p.id_producto,
    p.nombre AS producto,
    v.nombre_tienda AS vendedor,
    ROUND(AVG(ca.calificacion_numerica)::numeric, 2) AS calificacion_promedio,
    COUNT(ca.id_calificacion) AS numero_resenas,
    p.precio
FROM producto p
INNER JOIN vendedor v ON p.id_vendedor = v.id_vendedor
INNER JOIN calificacion ca ON p.id_producto = ca.id_producto
WHERE p.activo = TRUE
GROUP BY p.id_producto, p.nombre, v.nombre_tienda, p.precio
HAVING AVG(ca.calificacion_numerica) > 4.5
ORDER BY calificacion_promedio DESC, numero_resenas DESC;

\echo ''

-- ============================================================
-- CONSULTA 6: Vendedores con más productos en venta
-- ============================================================
\echo '6. TOP 5 VENDEDORES CON MÁS PRODUCTOS'
\echo '-------------------------------------------'

SELECT 
    v.id_vendedor,
    v.nombre_tienda,
    v.calificacion_promedio,
    COUNT(p.id_producto) AS total_productos,
    SUM(p.inventario_disponible) AS inventario_total,
    ROUND(AVG(p.precio)::numeric, 2) AS precio_promedio
FROM vendedor v
INNER JOIN producto p ON v.id_vendedor = p.id_vendedor
WHERE p.activo = TRUE
  AND v.verificado = TRUE
GROUP BY v.id_vendedor, v.nombre_tienda, v.calificacion_promedio
ORDER BY total_productos DESC, inventario_total DESC
LIMIT 5;

\echo ''

-- ============================================================
-- CONSULTAS ADICIONALES
-- ============================================================

-- CONSULTA 7: Usuarios más activos (más pedidos)
\echo '7. TOP 5 USUARIOS CON MÁS PEDIDOS'
\echo '-------------------------------------------'

SELECT 
    u.id_usuario,
    u.nombre,
    u.email,
    COUNT(pe.id_pedido) AS total_pedidos,
    SUM(pe.total) AS gasto_total,
    ROUND(AVG(pe.total)::numeric, 2) AS ticket_promedio,
    MAX(pe.fecha_pedido) AS ultima_compra
FROM usuario u
INNER JOIN pedido pe ON u.id_usuario = pe.id_usuario
GROUP BY u.id_usuario, u.nombre, u.email
ORDER BY total_pedidos DESC, gasto_total DESC
LIMIT 5;

\echo ''

-- CONSULTA 8: Productos más vendidos
\echo '8. TOP 10 PRODUCTOS MÁS VENDIDOS'
\echo '-------------------------------------------'

SELECT 
    p.id_producto,
    p.nombre AS producto,
    v.nombre_tienda AS vendedor,
    COUNT(DISTINCT dp.id_pedido) AS numero_pedidos,
    SUM(dp.cantidad) AS unidades_vendidas,
    SUM(dp.subtotal) AS ingresos_totales,
    ROUND(AVG(dp.precio_unitario)::numeric, 2) AS precio_promedio_venta
FROM producto p
INNER JOIN vendedor v ON p.id_vendedor = v.id_vendedor
INNER JOIN detalle_pedido dp ON p.id_producto = dp.id_producto
GROUP BY p.id_producto, p.nombre, v.nombre_tienda
ORDER BY unidades_vendidas DESC, ingresos_totales DESC
LIMIT 10;

\echo ''

-- CONSULTA 9: Estado de los pedidos
\echo '9. RESUMEN DE PEDIDOS POR ESTADO'
\echo '-------------------------------------------'

SELECT 
    estado_pedido,
    COUNT(*) AS cantidad_pedidos,
    SUM(total) AS monto_total,
    ROUND(AVG(total)::numeric, 2) AS ticket_promedio,
    MIN(fecha_pedido) AS pedido_mas_antiguo,
    MAX(fecha_pedido) AS pedido_mas_reciente
FROM pedido
GROUP BY estado_pedido
ORDER BY cantidad_pedidos DESC;

\echo ''

-- CONSULTA 10: Análisis de ventas por categoría
\echo '10. VENTAS POR CATEGORÍA'
\echo '-------------------------------------------'

SELECT 
    c.nombre_categoria AS categoria,
    COUNT(DISTINCT p.id_producto) AS productos_en_categoria,
    COUNT(DISTINCT dp.id_pedido) AS pedidos,
    SUM(dp.cantidad) AS unidades_vendidas,
    SUM(dp.subtotal) AS ingresos_totales,
    ROUND(AVG(dp.precio_unitario)::numeric, 2) AS precio_promedio
FROM categoria c
INNER JOIN producto_categoria pc ON c.id_categoria = pc.id_categoria
INNER JOIN producto p ON pc.id_producto = p.id_producto
LEFT JOIN detalle_pedido dp ON p.id_producto = dp.id_producto
WHERE pc.es_principal = TRUE
GROUP BY c.id_categoria, c.nombre_categoria
HAVING COUNT(DISTINCT dp.id_pedido) > 0
ORDER BY ingresos_totales DESC NULLS LAST;

\echo ''

-- CONSULTA 11: Reseñas y calificaciones recientes
\echo '11. ÚLTIMAS 5 CALIFICACIONES'
\echo '-------------------------------------------'

SELECT 
    ca.fecha_calificacion,
    p.nombre AS producto,
    u.nombre AS usuario,
    ca.calificacion_numerica AS estrellas,
    ca.comentario,
    ca.verificada
FROM calificacion ca
INNER JOIN producto p ON ca.id_producto = p.id_producto
INNER JOIN usuario u ON ca.id_usuario = u.id_usuario
ORDER BY ca.fecha_calificacion DESC
LIMIT 5;

\echo ''

-- CONSULTA 12: Inventario bajo (productos con menos de 10 unidades)
\echo '12. PRODUCTOS CON INVENTARIO BAJO (<10 unidades)'
\echo '-------------------------------------------'

SELECT 
    p.id_producto,
    p.nombre AS producto,
    p.sku,
    p.inventario_disponible AS stock,
    v.nombre_tienda AS vendedor,
    p.precio,
    c.nombre_categoria AS categoria
FROM producto p
INNER JOIN vendedor v ON p.id_vendedor = v.id_vendedor
INNER JOIN producto_categoria pc ON p.id_producto = pc.id_producto AND pc.es_principal = TRUE
INNER JOIN categoria c ON pc.id_categoria = c.id_categoria
WHERE p.inventario_disponible < 10
  AND p.activo = TRUE
ORDER BY p.inventario_disponible ASC;

\echo ''

-- CONSULTA 13: Usuarios con carritos abandonados
\echo '13. CARRITOS ACTIVOS (NO CONVERTIDOS EN PEDIDOS)'
\echo '-------------------------------------------'

SELECT 
    u.nombre AS usuario,
    u.email,
    c.fecha_actualizacion AS ultima_actualizacion,
    COUNT(dc.id_producto) AS items_en_carrito,
    SUM(p.precio * dc.cantidad) AS valor_carrito,
    EXTRACT(DAY FROM (CURRENT_TIMESTAMP - c.fecha_actualizacion)) AS dias_sin_actividad
FROM carrito c
INNER JOIN usuario u ON c.id_usuario = u.id_usuario
INNER JOIN detalle_carrito dc ON c.id_carrito = dc.id_carrito
INNER JOIN producto p ON dc.id_producto = p.id_producto
GROUP BY c.id_carrito, u.nombre, u.email, c.fecha_actualizacion
ORDER BY valor_carrito DESC;

\echo ''

-- CONSULTA 14: Rendimiento de vendedores
\echo '14. ANÁLISIS DE RENDIMIENTO DE VENDEDORES'
\echo '-------------------------------------------'

SELECT 
    v.nombre_tienda AS vendedor,
    v.verificado,
    v.calificacion_promedio,
    COUNT(DISTINCT p.id_producto) AS productos_activos,
    COUNT(DISTINCT dp.id_pedido) AS pedidos_recibidos,
    COALESCE(SUM(dp.cantidad), 0) AS unidades_vendidas,
    COALESCE(SUM(dp.subtotal), 0) AS ingresos_totales,
    COUNT(DISTINCT ca.id_calificacion) AS total_resenas
FROM vendedor v
LEFT JOIN producto p ON v.id_vendedor = p.id_vendedor AND p.activo = TRUE
LEFT JOIN detalle_pedido dp ON p.id_producto = dp.id_producto
LEFT JOIN calificacion ca ON p.id_producto = ca.id_producto
GROUP BY v.id_vendedor, v.nombre_tienda, v.verificado, v.calificacion_promedio
ORDER BY ingresos_totales DESC;

\echo ''

-- CONSULTA 15: Métodos de pago más utilizados
\echo '15. ESTADÍSTICAS DE MÉTODOS DE PAGO'
\echo '-------------------------------------------'

SELECT 
    metodo_pago,
    COUNT(*) AS cantidad_transacciones,
    SUM(monto) AS monto_total,
    ROUND(AVG(monto)::numeric, 2) AS monto_promedio,
    ROUND((COUNT(*)::numeric / (SELECT COUNT(*) FROM pago) * 100), 2) AS porcentaje_uso
FROM pago
GROUP BY metodo_pago
ORDER BY cantidad_transacciones DESC;

\echo ''

-- ============================================================
-- CONSULTAS DE INTEGRIDAD Y VALIDACIÓN
-- ============================================================

-- CONSULTA 16: Validar integridad referencial
\echo '16. VALIDACIÓN DE INTEGRIDAD REFERENCIAL'
\echo '-------------------------------------------'

-- Verificar que todos los productos tienen vendedor
SELECT 'Productos sin vendedor' AS verificacion,
       COUNT(*) AS cantidad
FROM producto p
LEFT JOIN vendedor v ON p.id_vendedor = v.id_vendedor
WHERE v.id_vendedor IS NULL;

-- Verificar que todos los pedidos tienen pago
SELECT 'Pedidos sin pago' AS verificacion,
       COUNT(*) AS cantidad
FROM pedido pe
LEFT JOIN pago pa ON pe.id_pedido = pa.id_pedido
WHERE pa.id_pago IS NULL;

-- Verificar que todos los usuarios tienen al menos un rol
SELECT 'Usuarios sin rol' AS verificacion,
       COUNT(*) AS cantidad
FROM usuario u
LEFT JOIN usuario_rol ur ON u.id_usuario = ur.id_usuario
WHERE ur.id_usuario IS NULL;

\echo ''

-- CONSULTA 17: Estadísticas generales de la base de datos
\echo '17. ESTADÍSTICAS GENERALES DE LA BASE DE DATOS'
\echo '-------------------------------------------'

SELECT 
    'Usuarios registrados' AS metrica,
    COUNT(*)::text AS valor
FROM usuario
WHERE activo = TRUE

UNION ALL

SELECT 
    'Vendedores verificados',
    COUNT(*)::text
FROM vendedor
WHERE verificado = TRUE

UNION ALL

SELECT 
    'Productos activos',
    COUNT(*)::text
FROM producto
WHERE activo = TRUE

UNION ALL

SELECT 
    'Categorías',
    COUNT(*)::text
FROM categoria
WHERE activa = TRUE

UNION ALL

SELECT 
    'Pedidos totales',
    COUNT(*)::text
FROM pedido

UNION ALL

SELECT 
    'Pedidos entregados',
    COUNT(*)::text
FROM pedido
WHERE estado_pedido = 'entregado'

UNION ALL

SELECT 
    'Calificaciones',
    COUNT(*)::text
FROM calificacion

UNION ALL

SELECT 
    'Valor total vendido',
    TO_CHAR(SUM(total), 'FM$999,999,999.00')
FROM pedido
WHERE estado_pedido IN ('entregado', 'enviado', 'procesando');

\echo ''
\echo '========================================='
\echo 'CONSULTAS COMPLETADAS EXITOSAMENTE'
\echo '========================================='
