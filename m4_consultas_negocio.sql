-- RetailPro | Pre-entrega 4 | Consultas SQL de negocio
-- Motor: Microsoft SQL Server (SSMS).
USE Ventas_Tech_DB;
GO

-- 1. Resumen ejecutivo mensual. Cada fila de ventas representa un pedido.
SELECT
    YEAR(fecha_venta) AS anio,
    MONTH(fecha_venta) AS mes,
    SUM(cantidad * precio_unitario) AS total_facturado,
    COUNT(*) AS cantidad_pedidos,
    CAST(AVG(cantidad * precio_unitario) AS DECIMAL(19, 2)) AS ticket_promedio
FROM dbo.ventas
GROUP BY YEAR(fecha_venta), MONTH(fecha_venta)
ORDER BY anio, mes;

-- 2. Cinco productos con mayor facturación.
SELECT TOP 5
    id_producto,
    SUM(cantidad) AS unidades_vendidas,
    SUM(cantidad * precio_unitario) AS total_facturado
FROM dbo.ventas
WHERE id_producto IS NOT NULL
GROUP BY id_producto
ORDER BY total_facturado DESC, id_producto;

-- 3. Clientes que realizaron más de un pedido.
SELECT
    id_cliente,
    COUNT(*) AS cantidad_pedidos,
    SUM(cantidad * precio_unitario) AS total_gastado
FROM dbo.ventas
WHERE id_cliente IS NOT NULL
GROUP BY id_cliente
HAVING COUNT(*) > 1
ORDER BY cantidad_pedidos DESC, total_gastado DESC, id_cliente;

-- 4. Facturación por producto comparada con el promedio de los totales.
-- La etiqueta «Por debajo» incluye los empates para conservar las dos categorías.
WITH facturacion_por_producto AS (
    SELECT
        id_producto,
        SUM(cantidad * precio_unitario) AS total_facturado
    FROM dbo.ventas
    WHERE id_producto IS NOT NULL
    GROUP BY id_producto
)
SELECT
    id_producto,
    total_facturado,
    CASE
        WHEN total_facturado > (SELECT AVG(total_facturado) FROM facturacion_por_producto)
            THEN 'Por encima'
        ELSE 'Por debajo'
    END AS posicion_frente_al_promedio
FROM facturacion_por_producto
ORDER BY total_facturado DESC, id_producto;

-- Hallazgos con los datos del Módulo 3
-- 1. En marzo de 2024 se facturaron 6.444,00 en 10 pedidos, con un ticket promedio de 644,40.
-- 2. El producto 1 lideró con 3.600,00 (55,87 % del total); solo los productos 1 y 3
--    superaron el promedio de facturación por producto, que fue de 1.074,00.
-- 3. Los cinco clientes hicieron dos pedidos cada uno. El cliente 1 fue el que más
--    gastó, con 2.640,00.
