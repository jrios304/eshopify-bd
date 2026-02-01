# 🛍️ e-Shopify - Base de Datos de Comercio Electrónico

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-14+-blue.svg)
![Normalización](https://img.shields.io/badge/Normalización-4FN-green.svg)
![Licencia](https://img.shields.io/badge/Licencia-MIT-yellow.svg)

## 📋 Descripción del Proyecto

e-Shopify es una base de datos completa y normalizada (hasta 4FN) para un sistema de comercio electrónico. Diseñada con PostgreSQL, incluye funcionalidades para gestión de usuarios, productos, pedidos, pagos, carritos de compra y calificaciones.

**Características principales:**
- ✅ Normalizada hasta Cuarta Forma Normal (4FN)
- ✅ 15 tablas relacionales con integridad referencial
- ✅ 10 triggers automáticos
- ✅ 6 vistas optimizadas
- ✅ 4 procedimientos almacenados
- ✅ Datos de prueba realistas incluidos

---

## 🗂️ Estructura del Proyecto

```
e-shopify-database/
│
├── 00_ejecutar_todo.sql          # Script maestro (ejecuta todo en orden)
├── 01_crear_estructura.sql       # Crea todas las tablas
├── 02_crear_triggers.sql         # Triggers y funciones automáticas
├── 03_insertar_datos.sql         # Datos de prueba (10 usuarios, 26 productos)
├── 04_consultas_sql.sql          # 17 consultas de ejemplo y validación
├── 05_vistas_procedimientos.sql  # Vistas y stored procedures
├── GUIA_INSTALACION.md           # Guía detallada paso a paso
├── README.md                     # Este archivo
│
├── diagramas/
│   ├── ERD_Inicial_Simple.png
│   ├── ERD_Normalizado_Simple.png
│   └── Comparacion_Simple.png
│
└── documentacion/
    └── normalizacion_e-shopify.md  # Documento completo de normalización
```

---

## 🚀 Inicio Rápido

### Prerrequisitos

- PostgreSQL 14 o superior
- pgAdmin 4 o DBeaver (recomendado)
- ~500 MB de espacio en disco

### Instalación en 3 Pasos

#### 1️⃣ Crear la base de datos

```bash
# Conectarse a PostgreSQL
psql -U postgres

# Crear la base de datos
CREATE DATABASE e_shopify_db WITH ENCODING 'UTF8';
\q
```

#### 2️⃣ Ejecutar el script maestro

**Opción A: Script automático (recomendado)**
```bash
psql -U postgres -d e_shopify_db -f 00_ejecutar_todo.sql
```

**Opción B: Scripts individuales**
```bash
psql -U postgres -d e_shopify_db -f 01_crear_estructura.sql
psql -U postgres -d e_shopify_db -f 02_crear_triggers.sql
psql -U postgres -d e_shopify_db -f 03_insertar_datos.sql
psql -U postgres -d e_shopify_db -f 05_vistas_procedimientos.sql
```

#### 3️⃣ Verificar la instalación

```bash
psql -U postgres -d e_shopify_db -f 04_consultas_sql.sql
```

---

## 📊 Modelo de Datos

### Entidades Principales

| Módulo | Tablas | Descripción |
|--------|--------|-------------|
| **Usuario** | usuario, rol, usuario_rol, direccion, vendedor | Gestión de usuarios y autenticación |
| **Producto** | producto, categoria, producto_categoria, imagen_producto, calificacion | Catálogo de productos |
| **Pedido** | pedido, detalle_pedido, pago | Procesamiento de órdenes |
| **Carrito** | carrito, detalle_carrito | Carrito temporal de compras |

### Diagrama ERD

![ERD Normalizado](diagramas/ERD_Normalizado_Simple.png)

*Modelo normalizado hasta 4FN con 15 tablas*

---

## 🔧 Funcionalidades

### Triggers Automáticos

1. **Cálculo de subtotales** - Calcula automáticamente subtotales en pedidos
2. **Actualización de totales** - Mantiene el total del pedido actualizado
3. **Calificación de vendedores** - Actualiza calificación promedio
4. **Validación de stock** - Verifica disponibilidad antes de agregar al carrito
5. **Número de pedido único** - Genera números de pedido automáticamente
6. **Dirección principal** - Solo una dirección principal por usuario
7. **Imagen principal** - Solo una imagen principal por producto
8. **Fechas de actualización** - Registra automáticamente cambios

### Vistas Útiles

| Vista | Descripción |
|-------|-------------|
| `v_productos_completo` | Información completa de productos con calificaciones |
| `v_resumen_pedidos` | Resumen de pedidos con datos de cliente y pago |
| `v_productos_mas_vendidos` | Ranking de productos por ventas |
| `v_carritos_activos` | Carritos con valor calculado |
| `v_calificaciones_detalle` | Reseñas con información completa |
| `v_rendimiento_vendedores` | Métricas de performance por vendedor |

### Procedimientos Almacenados

```sql
-- Crear pedido desde carrito
SELECT sp_crear_pedido_desde_carrito(
    1,                    -- id_usuario
    1,                    -- id_direccion
    'tarjeta_credito'     -- metodo_pago
);

-- Agregar producto al carrito
SELECT sp_agregar_al_carrito(1, 5, 2);

-- Actualizar estado de pedido
SELECT sp_actualizar_estado_pedido(1, 'enviado', 'TRACK123');

-- Estadísticas del vendedor
SELECT * FROM sp_estadisticas_vendedor(1);
```

---

## 📖 Consultas de Ejemplo

### Productos por categoría

```sql
SELECT p.nombre, p.precio, c.nombre_categoria
FROM producto p
INNER JOIN producto_categoria pc ON p.id_producto = pc.id_producto
INNER JOIN categoria c ON pc.id_categoria = c.id_categoria
WHERE c.nombre_categoria = 'Smartphones';
```

### Productos más vendidos

```sql
SELECT * FROM v_productos_mas_vendidos LIMIT 10;
```

### Pedidos de un usuario

```sql
SELECT * FROM v_resumen_pedidos 
WHERE nombre_cliente = 'Juan Pérez';
```

### Análisis de ventas por categoría

```sql
SELECT 
    c.nombre_categoria,
    COUNT(DISTINCT p.id_producto) AS productos,
    SUM(dp.subtotal) AS ingresos
FROM categoria c
INNER JOIN producto_categoria pc ON c.id_categoria = pc.id_categoria
INNER JOIN producto p ON pc.id_producto = p.id_producto
LEFT JOIN detalle_pedido dp ON p.id_producto = dp.id_producto
GROUP BY c.nombre_categoria
ORDER BY ingresos DESC;
```

*Ver `04_consultas_sql.sql` para 17 consultas adicionales*

---

## 📦 Datos de Prueba Incluidos

- **10 usuarios** con roles variados
- **3 vendedores** verificados
- **26 productos** en múltiples categorías
- **5 pedidos** completados con diferentes estados
- **4 calificaciones** verificadas
- **5 carritos** activos con productos
- **17 categorías** organizadas jerárquicamente

---

## 🔐 Normalización

Esta base de datos cumple con todas las formas normales:

### ✅ Primera Forma Normal (1FN)
- Todos los atributos son atómicos
- No hay grupos repetitivos
- Atributos multivaluados resueltos con `detalle_pedido` e `imagen_producto`

### ✅ Segunda Forma Normal (2FN)
- Cumple 1FN
- Todos los atributos no clave dependen completamente de la clave primaria
- Sin dependencias parciales

### ✅ Tercera Forma Normal (3FN)
- Cumple 2FN
- Sin dependencias transitivas
- Información de `direccion` y `pago` separadas

### ✅ Forma Normal de Boyce-Codd (BCNF)
- Cumple 3FN
- Todos los determinantes son superclaves
- Email como clave candidata en `usuario`

### ✅ Cuarta Forma Normal (4FN)
- Cumple BCNF
- Sin dependencias multivaluadas no triviales
- `usuario_rol` y `producto_categoria` como tablas asociativas

---

## 📈 Optimización

### Índices Creados

- **Usuario**: email, activo
- **Producto**: vendedor, nombre, precio, activo
- **Pedido**: usuario, estado, fecha
- **Detalle Pedido**: pedido, producto
- **Calificación**: producto, usuario, fecha
- **Dirección**: usuario, principal

### Constraints de Integridad

- **Primary Keys** en todas las tablas
- **Foreign Keys** con CASCADE/RESTRICT apropiados
- **UNIQUE** en campos críticos (email, sku, numero_pedido)
- **CHECK** para validar rangos (precios > 0, calificaciones 1-5)

---

## 🧪 Testing y Validación

Ejecuta las consultas de verificación:

```bash
psql -U postgres -d e_shopify_db -f 04_consultas_sql.sql
```

### Verificaciones incluidas:

- ✅ Integridad referencial
- ✅ Constraints de validación
- ✅ Triggers funcionando
- ✅ Vistas accesibles
- ✅ Procedimientos ejecutables
- ✅ Datos consistentes

---

## 💾 Exportación y Respaldo

### Exportar toda la base de datos

```bash
# Formato SQL (legible)
pg_dump -U postgres -d e_shopify_db -f e_shopify_backup.sql

# Formato comprimido (más pequeño)
pg_dump -U postgres -d e_shopify_db -F c -f e_shopify_backup.dump
```

### Restaurar desde backup

```bash
# Desde SQL
psql -U postgres -d nueva_db -f e_shopify_backup.sql

# Desde dump
pg_restore -U postgres -d nueva_db e_shopify_backup.dump
```

---

## 📚 Documentación Completa

- **[GUIA_INSTALACION.md](GUIA_INSTALACION.md)** - Guía paso a paso de instalación
- **[normalizacion_e-shopify.md](documentacion/normalizacion_e-shopify.md)** - Proceso completo de normalización
- **Diagramas ERD** - Visualización del modelo de datos

---

## 🐛 Solución de Problemas

### Error: "database already exists"

```sql
DROP DATABASE IF EXISTS e_shopify_db;
CREATE DATABASE e_shopify_db WITH ENCODING 'UTF8';
```

### Error: "role does not exist"

```sql
CREATE USER postgres WITH SUPERUSER PASSWORD 'tu_contraseña';
```

### Ver logs de errores

```bash
# PostgreSQL logs location
# Linux: /var/log/postgresql/
# Windows: C:\Program Files\PostgreSQL\14\data\log\
# macOS: /usr/local/var/postgres/
```

---

## 📊 Estadísticas del Proyecto

| Métrica | Valor |
|---------|-------|
| Tablas | 15 |
| Vistas | 6 |
| Triggers | 10 |
| Funciones | 9 |
| Procedimientos | 4 |
| Líneas de código SQL | ~2,500 |
| Formas normales | 4FN |

---

## 👥 Autor

**[Tu Nombre]**  
Curso: Diseño de Bases de Datos  
Universidad: [Tu Universidad]  
Fecha: Enero 2026

---

## 📄 Licencia

Este proyecto es de código abierto y está disponible bajo la Licencia MIT.

---

## 🙏 Agradecimientos

- PostgreSQL Documentation
- pgAdmin Development Team
- Comunidad de Stack Overflow

---

## 📞 Soporte

Si encuentras algún problema o tienes preguntas:

1. Revisa la [Guía de Instalación](GUIA_INSTALACION.md)
2. Consulta la sección de [Solución de Problemas](#-solución-de-problemas)
3. Contacta al autor

---

**¡Disfruta usando e-Shopify Database! 🚀**
