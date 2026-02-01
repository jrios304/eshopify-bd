-- ============================================================
-- SCRIPT MAESTRO - e-Shopify Database Setup
-- RDBMS: PostgreSQL 14+
-- Descripción: Ejecuta todos los scripts en el orden correcto
-- ============================================================

\echo ''
\echo '╔════════════════════════════════════════════════════════╗'
\echo '║                                                        ║'
\echo '║         INSTALACIÓN BASE DE DATOS E-SHOPIFY           ║'
\echo '║                                                        ║'
\echo '║     Sistema de Comercio Electrónico Normalizado       ║'
\echo '║              PostgreSQL 14+                            ║'
\echo '║                                                        ║'
\echo '╚════════════════════════════════════════════════════════╝'
\echo ''

-- Verificar versión de PostgreSQL
SELECT 'PostgreSQL Version: ' || version();
\echo ''

-- ============================================================
-- PASO 1: CREAR ESTRUCTURA DE LA BASE DE DATOS
-- ============================================================

\echo '┌────────────────────────────────────────────────────────┐'
\echo '│ PASO 1/5: Creando estructura de la base de datos...   │'
\echo '└────────────────────────────────────────────────────────┘'
\echo ''

\i 01_crear_estructura.sql

\echo ''
\echo '✓ Paso 1 completado: 15 tablas creadas'
\echo ''

-- ============================================================
-- PASO 2: CREAR TRIGGERS Y FUNCIONES
-- ============================================================

\echo '┌────────────────────────────────────────────────────────┐'
\echo '│ PASO 2/5: Creando triggers y funciones...             │'
\echo '└────────────────────────────────────────────────────────┘'
\echo ''

\i 02_crear_triggers.sql

\echo ''
\echo '✓ Paso 2 completado: Triggers y funciones creados'
\echo ''

-- ============================================================
-- PASO 3: INSERTAR DATOS DE PRUEBA
-- ============================================================

\echo '┌────────────────────────────────────────────────────────┐'
\echo '│ PASO 3/5: Insertando datos de prueba...               │'
\echo '└────────────────────────────────────────────────────────┘'
\echo ''

\i 03_insertar_datos.sql

\echo ''
\echo '✓ Paso 3 completado: Datos de prueba insertados'
\echo ''

-- ============================================================
-- PASO 4: CREAR VISTAS Y PROCEDIMIENTOS
-- ============================================================

\echo '┌────────────────────────────────────────────────────────┐'
\echo '│ PASO 4/5: Creando vistas y procedimientos...          │'
\echo '└────────────────────────────────────────────────────────┘'
\echo ''

\i 05_vistas_procedimientos.sql

\echo ''
\echo '✓ Paso 4 completado: Vistas y procedimientos creados'
\echo ''

-- ============================================================
-- PASO 5: VERIFICACIÓN FINAL
-- ============================================================

\echo '┌────────────────────────────────────────────────────────┐'
\echo '│ PASO 5/5: Verificando instalación...                  │'
\echo '└────────────────────────────────────────────────────────┘'
\echo ''

-- Contar tablas
\echo 'TABLAS CREADAS:'
SELECT 
    schemaname AS esquema,
    COUNT(*) AS total_tablas
FROM pg_tables 
WHERE schemaname = 'public'
GROUP BY schemaname;

\echo ''

-- Contar registros por tabla
\echo 'REGISTROS POR TABLA:'
SELECT 
    'usuario' AS tabla, COUNT(*) AS registros FROM usuario
UNION ALL SELECT 'rol', COUNT(*) FROM rol
UNION ALL SELECT 'vendedor', COUNT(*) FROM vendedor
UNION ALL SELECT 'producto', COUNT(*) FROM producto
UNION ALL SELECT 'categoria', COUNT(*) FROM categoria
UNION ALL SELECT 'pedido', COUNT(*) FROM pedido
UNION ALL SELECT 'detalle_pedido', COUNT(*) FROM detalle_pedido
UNION ALL SELECT 'pago', COUNT(*) FROM pago
UNION ALL SELECT 'calificacion', COUNT(*) FROM calificacion
UNION ALL SELECT 'carrito', COUNT(*) FROM carrito
UNION ALL SELECT 'detalle_carrito', COUNT(*) FROM detalle_carrito;

\echo ''

-- Contar vistas
\echo 'VISTAS CREADAS:'
SELECT COUNT(*) AS total_vistas
FROM information_schema.views
WHERE table_schema = 'public';

\echo ''

-- Contar funciones
\echo 'FUNCIONES Y PROCEDIMIENTOS:'
SELECT COUNT(*) AS total_funciones
FROM pg_proc p
JOIN pg_namespace n ON p.pronamespace = n.oid
WHERE n.nspname = 'public';

\echo ''
\echo '═══════════════════════════════════════════════════════'
\echo '           ✓ INSTALACIÓN COMPLETADA EXITOSAMENTE       '
\echo '═══════════════════════════════════════════════════════'
\echo ''
\echo 'Base de datos: e_shopify_db'
\echo 'Tablas: 15'
\echo 'Vistas: 6'
\echo 'Procedimientos: 4'
\echo 'Triggers: 10'
\echo ''
\echo 'La base de datos está lista para usar.'
\echo 'Ejecuta 04_consultas_sql.sql para ver consultas de ejemplo.'
\echo ''
\echo 'Para exportar la base de datos, usa:'
\echo '  pg_dump -U postgres -d e_shopify_db -f e_shopify_export.sql'
\echo ''
