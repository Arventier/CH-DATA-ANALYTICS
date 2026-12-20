USE Ventas_Tech_DB;
GO

-- Requiere el script del Módulo 3 con la dimensión segmentos.
-- Los segmentos y sus asignaciones son datos de ejemplo.

-- Consulta 1: vista base de ventas (INNER JOIN)
-- Propósito: analizar ventas por cliente, producto, categoría y segmento.
SELECT
    v.fecha_venta,
    c.id_cliente,
    c.nombre AS nombre_cliente,
    s.nombre_segmento,
    p.nombre_producto,
    cat.nombre_categoria,
    v.cantidad,
    v.precio_unitario,
    v.cantidad * v.precio_unitario AS total_venta
FROM dbo.ventas AS v
INNER JOIN dbo.clientes AS c ON v.id_cliente = c.id_cliente
INNER JOIN dbo.productos AS p ON v.id_producto = p.id_producto
INNER JOIN dbo.categorias AS cat ON p.id_categoria = cat.id_categoria
INNER JOIN dbo.segmentos AS s ON c.id_segmento = s.id_segmento
ORDER BY v.fecha_venta, v.id_venta;
-- Hallazgo: Computación sumó 4.950,00 en 4 de las 10 ventas de la muestra.

-- Casos sin ventas de la consigna. Cargo solo los IDs que faltan.
INSERT INTO dbo.clientes (id_cliente, nombre, email, ciudad, fecha_registro)
SELECT ejemplo.id_cliente, ejemplo.nombre, ejemplo.email, ejemplo.ciudad, ejemplo.fecha_registro
FROM (VALUES
    (6, 'Julián Ortiz', 'julian@mail.com', 'Salta', '20240320'),
    (7, 'Sofía Paz', 'sofia@mail.com', 'Neuquén', '20240322')
) AS ejemplo (id_cliente, nombre, email, ciudad, fecha_registro)
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.clientes AS c WHERE c.id_cliente = ejemplo.id_cliente
);

INSERT INTO dbo.productos (id_producto, nombre_producto, id_categoria, precio, stock, activo)
SELECT 7, 'Webcam HD', 2, 65.00, 25, 1
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.productos WHERE id_producto = 7
);

-- Consulta 2: clientes sin compras (LEFT JOIN)
-- Propósito: identificar a quiénes puede contactar CRM para una primera compra.
SELECT
    c.nombre,
    c.email,
    c.fecha_registro
FROM dbo.clientes AS c
LEFT JOIN dbo.ventas AS v ON c.id_cliente = v.id_cliente
WHERE v.id_venta IS NULL
ORDER BY c.fecha_registro, c.id_cliente;
-- Hallazgo: 2 de 7 clientes (Julián Ortiz y Sofía Paz) no registran compras.
-- CRM puede incluirlos en una acción de primera compra.

-- Consulta 3: productos sin ventas (LEFT JOIN)
-- Propósito: detectar artículos sin movimiento en el catálogo.
SELECT
    p.nombre_producto,
    cat.nombre_categoria,
    p.precio
FROM dbo.productos AS p
LEFT JOIN dbo.ventas AS v ON p.id_producto = v.id_producto
LEFT JOIN dbo.categorias AS cat ON p.id_categoria = cat.id_categoria
WHERE v.id_venta IS NULL
ORDER BY p.nombre_producto;
-- Hallazgo: 1 de 7 productos no registra ventas: Webcam HD, de Accesorios.
-- El área de producto puede revisar su visibilidad en el catálogo.

-- Consulta 4: consolidado por tramo (UNION ALL)
-- Propósito: comparar la facturación entre dos tramos de marzo de 2024.
-- canal es una etiqueta de período creada para la consulta.
SELECT
    canal,
    SUM(total) AS total_canal
FROM (
    SELECT
        fecha_venta,
        cantidad * precio_unitario AS total,
        '05 al 10 de marzo' AS canal
    FROM dbo.ventas
    WHERE fecha_venta >= '20240305' AND fecha_venta < '20240311'

    UNION ALL

    SELECT
        fecha_venta,
        cantidad * precio_unitario AS total,
        '11 al 15 de marzo' AS canal
    FROM dbo.ventas
    WHERE fecha_venta >= '20240311' AND fecha_venta < '20240316'
) AS consolidado
GROUP BY canal
ORDER BY canal;
-- Hallazgo: del 5 al 10 se facturaron 3.620,00, frente a 2.824,00 del 11 al 15.
-- El primer tramo aportó el 56,2 % de la facturación de la muestra.
