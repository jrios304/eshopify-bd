-- ============================================================
-- Script de Triggers y Funciones - e-Shopify
-- RDBMS: PostgreSQL 14+
-- Descripción: Automatización de cálculos y validaciones
-- ============================================================

-- ============================================================
-- FUNCIÓN: Actualizar fecha de modificación
-- ============================================================

CREATE OR REPLACE FUNCTION actualizar_fecha_modificacion()
RETURNS TRIGGER AS $$
BEGIN
    NEW.fecha_actualizacion = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger para PRODUCTO
CREATE TRIGGER trg_producto_fecha_actualizacion
    BEFORE UPDATE ON producto
    FOR EACH ROW
    EXECUTE FUNCTION actualizar_fecha_modificacion();

-- Trigger para CARRITO
CREATE TRIGGER trg_carrito_fecha_actualizacion
    BEFORE UPDATE ON carrito
    FOR EACH ROW
    EXECUTE FUNCTION actualizar_fecha_modificacion();

-- ============================================================
-- FUNCIÓN: Calcular subtotal en DETALLE_PEDIDO
-- ============================================================

CREATE OR REPLACE FUNCTION calcular_subtotal_detalle()
RETURNS TRIGGER AS $$
BEGIN
    NEW.subtotal = NEW.cantidad * NEW.precio_unitario;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger para DETALLE_PEDIDO
CREATE TRIGGER trg_detalle_pedido_subtotal
    BEFORE INSERT OR UPDATE ON detalle_pedido
    FOR EACH ROW
    EXECUTE FUNCTION calcular_subtotal_detalle();

-- ============================================================
-- FUNCIÓN: Actualizar total del pedido
-- ============================================================

CREATE OR REPLACE FUNCTION actualizar_total_pedido()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE pedido
    SET subtotal = (
        SELECT COALESCE(SUM(subtotal), 0)
        FROM detalle_pedido
        WHERE id_pedido = NEW.id_pedido
    ),
    total = subtotal + impuestos + costo_envio - descuento
    WHERE id_pedido = NEW.id_pedido;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger para cuando se inserta un detalle
CREATE TRIGGER trg_actualizar_total_insert
    AFTER INSERT ON detalle_pedido
    FOR EACH ROW
    EXECUTE FUNCTION actualizar_total_pedido();

-- Trigger para cuando se actualiza un detalle
CREATE TRIGGER trg_actualizar_total_update
    AFTER UPDATE ON detalle_pedido
    FOR EACH ROW
    EXECUTE FUNCTION actualizar_total_pedido();

-- Trigger para cuando se elimina un detalle
CREATE TRIGGER trg_actualizar_total_delete
    AFTER DELETE ON detalle_pedido
    FOR EACH ROW
    EXECUTE FUNCTION actualizar_total_pedido();

-- ============================================================
-- FUNCIÓN: Actualizar calificación promedio del vendedor
-- ============================================================

CREATE OR REPLACE FUNCTION actualizar_calificacion_vendedor()
RETURNS TRIGGER AS $$
DECLARE
    v_id_vendedor INTEGER;
BEGIN
    -- Obtener el vendedor del producto calificado
    SELECT id_vendedor INTO v_id_vendedor
    FROM producto
    WHERE id_producto = NEW.id_producto;
    
    -- Actualizar calificación promedio del vendedor
    UPDATE vendedor
    SET calificacion_promedio = (
        SELECT ROUND(AVG(c.calificacion_numerica)::numeric, 2)
        FROM calificacion c
        INNER JOIN producto p ON c.id_producto = p.id_producto
        WHERE p.id_vendedor = v_id_vendedor
    )
    WHERE id_vendedor = v_id_vendedor;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger para cuando se inserta una calificación
CREATE TRIGGER trg_calificacion_vendedor
    AFTER INSERT OR UPDATE ON calificacion
    FOR EACH ROW
    EXECUTE FUNCTION actualizar_calificacion_vendedor();

-- ============================================================
-- FUNCIÓN: Validar stock antes de agregar al carrito
-- ============================================================

CREATE OR REPLACE FUNCTION validar_stock_carrito()
RETURNS TRIGGER AS $$
DECLARE
    v_inventario INTEGER;
BEGIN
    -- Obtener inventario disponible
    SELECT inventario_disponible INTO v_inventario
    FROM producto
    WHERE id_producto = NEW.id_producto;
    
    -- Validar que hay stock suficiente
    IF v_inventario < NEW.cantidad THEN
        RAISE EXCEPTION 'Stock insuficiente. Disponible: %, Solicitado: %', v_inventario, NEW.cantidad;
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger para validar stock
CREATE TRIGGER trg_validar_stock_carrito
    BEFORE INSERT OR UPDATE ON detalle_carrito
    FOR EACH ROW
    EXECUTE FUNCTION validar_stock_carrito();

-- ============================================================
-- FUNCIÓN: Generar número de pedido único
-- ============================================================

CREATE OR REPLACE FUNCTION generar_numero_pedido()
RETURNS TRIGGER AS $$
BEGIN
    NEW.numero_pedido = 'PED-' || 
                       TO_CHAR(CURRENT_DATE, 'YYYYMM') || '-' ||
                       LPAD(NEW.id_pedido::TEXT, 6, '0');
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger para generar número de pedido
CREATE TRIGGER trg_generar_numero_pedido
    BEFORE INSERT ON pedido
    FOR EACH ROW
    WHEN (NEW.numero_pedido IS NULL)
    EXECUTE FUNCTION generar_numero_pedido();

-- ============================================================
-- FUNCIÓN: Validar solo una dirección principal por usuario
-- ============================================================

CREATE OR REPLACE FUNCTION validar_direccion_principal()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.es_principal = TRUE THEN
        -- Quitar marca de principal a las demás direcciones
        UPDATE direccion
        SET es_principal = FALSE
        WHERE id_usuario = NEW.id_usuario
          AND id_direccion != NEW.id_direccion;
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger para dirección principal
CREATE TRIGGER trg_direccion_principal
    BEFORE INSERT OR UPDATE ON direccion
    FOR EACH ROW
    EXECUTE FUNCTION validar_direccion_principal();

-- ============================================================
-- FUNCIÓN: Validar solo una imagen principal por producto
-- ============================================================

CREATE OR REPLACE FUNCTION validar_imagen_principal()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.es_principal = TRUE THEN
        -- Quitar marca de principal a las demás imágenes
        UPDATE imagen_producto
        SET es_principal = FALSE
        WHERE id_producto = NEW.id_producto
          AND id_imagen != NEW.id_imagen;
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger para imagen principal
CREATE TRIGGER trg_imagen_principal
    BEFORE INSERT OR UPDATE ON imagen_producto
    FOR EACH ROW
    EXECUTE FUNCTION validar_imagen_principal();

-- ============================================================
-- FUNCIÓN: Actualizar última sesión del usuario
-- ============================================================

CREATE OR REPLACE FUNCTION actualizar_ultima_sesion(p_id_usuario INTEGER)
RETURNS VOID AS $$
BEGIN
    UPDATE usuario
    SET ultima_sesion = CURRENT_TIMESTAMP
    WHERE id_usuario = p_id_usuario;
END;
$$ LANGUAGE plpgsql;

-- ============================================================
-- MENSAJE DE CONFIRMACIÓN
-- ============================================================

DO $$
BEGIN
    RAISE NOTICE '✅ Triggers y funciones creados exitosamente';
    RAISE NOTICE '📋 Total de triggers: 10';
    RAISE NOTICE '⚙️  Total de funciones: 9';
END $$;
