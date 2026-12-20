USE Ventas_Tech_DB;
GO

-- Consulta 1: resumen ejecutivo mensual
SELECT
    YEAR(fecha_venta) AS anio,
    MONTH(fecha_venta) AS mes,
    SUM(cantidad * precio_unitario) AS total_facturado,
    COUNT(*) AS cantidad_pedidos,
    CAST(AVG(cantidad * precio_unitario) AS DECIMAL(10,2)) AS ticket_promedio
FROM ventas
GROUP BY YEAR(fecha_venta), MONTH(fecha_venta)
ORDER BY anio, mes;

-- Consulta 2: top 5 de productos por facturación
SELECT TOP (5)
    id_producto,
    SUM(cantidad) AS unidades_vendidas,
    SUM(cantidad * precio_unitario) AS total_facturado
FROM ventas
GROUP BY id_producto
ORDER BY total_facturado DESC, id_producto;

-- Consulta 3: clientes recurrentes
SELECT
    id_cliente,
    COUNT(*) AS cantidad_pedidos,
    SUM(cantidad * precio_unitario) AS total_gastado
FROM ventas
GROUP BY id_cliente
HAVING COUNT(*) > 1
ORDER BY cantidad_pedidos DESC, total_gastado DESC, id_cliente;

-- Consulta 4: facturación por producto frente al promedio
;WITH totales_por_producto AS (
    SELECT
        id_producto,
        SUM(cantidad * precio_unitario) AS total_facturado
    FROM ventas
    GROUP BY id_producto
)
SELECT
    id_producto,
    total_facturado,
    CASE
        WHEN total_facturado > (
            SELECT AVG(total_facturado)
            FROM totales_por_producto
        ) THEN N'Por encima'
        ELSE N'Por debajo'
    END AS comparacion_promedio
FROM totales_por_producto
ORDER BY total_facturado DESC, id_producto;

-- Hallazgos
-- 1. Marzo de 2024 registró 6.444,00 de facturación en 10 pedidos,
--    con un ticket promedio de 644,40. Es el único mes de la muestra.
-- 2. Solo los productos 1 y 3 superaron el promedio por producto (1.074,00).
--    Juntos facturaron 4.950,00, el 76,8 % de la facturación total.
-- 3. Los cinco clientes hicieron dos pedidos cada uno. Los clientes 1 y 5
--    concentraron el 73,6 % de la facturación, con 4.740,00 entre ambos.
