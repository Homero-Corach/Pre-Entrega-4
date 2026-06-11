-- =====================================================
-- M4 - CONSULTAS DE NEGOCIO
-- Proyecto: RetailPro
-- Base de datos: Ventas_Tech_DB
-- =====================================================

-- -----------------------------------------------------
-- CONSULTA 1 - RESUMEN EJECUTIVO MENSUAL
-- Total de ventas, cantidad de pedidos y ticket promedio
-- agrupados por mes y región.
-- -----------------------------------------------------

SELECT
    DATE_FORMAT(fecha_venta, '%Y-%m') AS mes,
    region AS region,
    SUM(total_venta) AS total_ventas,
    COUNT(id_venta) AS cantidad_pedidos,
    AVG(total_venta) AS ticket_promedio
FROM ventas
GROUP BY DATE_FORMAT(fecha_venta, '%Y-%m'), region
ORDER BY mes, region;

-- INTERPRETACIÓN CONSULTA 1:
-- Esta consulta desglosa el desempeño de ventas por mes y región, permitiendo
-- identificar tendencias estacionales y diferencias regionales. El ticket promedio
-- indica el monto promedio por transacción, útil para estrategias de upselling.
-- Si una región muestra ticket bajo pero cantidad de pedidos alta, sugiere volumen
-- de bajo valor; si es lo inverso, indica concentración en ventas de mayor envergadura.


-- -----------------------------------------------------
-- CONSULTA 2 - RANKING DE PRODUCTOS
-- Top 5 productos por total de ventas.
-- -----------------------------------------------------

SELECT
    p.nombre_producto AS producto,
    p.categoria AS categoria,
    SUM(vd.cantidad) AS unidades_vendidas,
    SUM(vd.cantidad * vd.precio_unitario) AS total_generado
FROM ventas_detalle vd
INNER JOIN productos p
    ON vd.id_producto = p.id_producto
GROUP BY p.nombre_producto, p.categoria
ORDER BY total_generado DESC
LIMIT 5;

-- INTERPRETACIÓN CONSULTA 2:
-- Los 5 productos con mayor generación de ingresos son los pilares de rentabilidad.
-- Estos productos merecen atención especial en inventario, marketing y experiencia
-- del cliente. La combinación de unidades vendidas vs. total generado muestra si el
-- éxito es por volumen o por margen unitario. Concentrar esfuerzos en estos top 5
-- maximiza ROI y asegura continuidad en la cadena de suministro.


-- -----------------------------------------------------
-- CONSULTA 3 - CLIENTES ACTIVOS
-- Clientes con más de una compra.
-- -----------------------------------------------------

SELECT
    c.nombre_cliente AS cliente,
    COUNT(v.id_venta) AS cantidad_pedidos,
    SUM(v.total_venta) AS total_gastado
FROM ventas v
INNER JOIN clientes c
    ON v.id_cliente = c.id_cliente
GROUP BY c.nombre_cliente
HAVING COUNT(v.id_venta) > 1
ORDER BY total_gastado DESC;

-- INTERPRETACIÓN CONSULTA 3:
-- Los clientes recurrentes (con más de una compra) son el segmento más valioso
-- para RetailPro, ya que evidencian fidelización y satisfacción. Estos clientes
-- generan ingresos predecibles y tienen mayor lifetime value. Ordenarlos por
-- total gastado permite identificar top accounts para programas de lealtad,
-- acceso preferente a nuevos productos, o descuentos selectivos.


-- -----------------------------------------------------
-- CONSULTA 4 - PERFORMANCE REGIONAL
-- Comparación de ventas por región contra el promedio
-- general utilizando CASE WHEN.
-- -----------------------------------------------------

SELECT
    region,
    SUM(total_venta) AS total_ventas_region,
    (
        SELECT AVG(total_region)
        FROM (
            SELECT SUM(total_venta) AS total_region
            FROM ventas
            GROUP BY region
        ) promedio_regiones
    ) AS promedio_general,
    CASE
        WHEN SUM(total_venta) >
        (
            SELECT AVG(total_region)
            FROM (
                SELECT SUM(total_venta) AS total_region
                FROM ventas
                GROUP BY region
            ) promedio_regiones
        )
        THEN 'Por encima'
        ELSE 'Por debajo'
    END AS rendimiento
FROM ventas
GROUP BY region
ORDER BY total_ventas_region DESC;

-- INTERPRETACIÓN CONSULTA 4:
-- Este análisis comparativo identifica qué regiones generan ingresos arriba del
-- promedio ("Por encima") y cuáles están rezagadas ("Por debajo"). Las regiones
-- por encima merecen análisis de mejores prácticas: ¿tienen mejor equipo de ventas?
-- ¿Estrategias de marketing más efectivas? Las regiones por debajo requieren
-- intervención: capacitación, ajustes en mix de productos, o inversión en promoción.
-- Este desglose permite asignación más eficiente de recursos corporativos.


-- =====================================================
-- HALLAZGOS DEL ANÁLISIS
-- =====================================================

-- 1. Las regiones con mayor facturación (según Consulta 4) concentran
--    la mayor parte del ingreso mensual y demuestran liderazgo en
--    desempeño. Estas regiones exceden el promedio general y son
--    modelo de replicación para otras zonas geográficas.

-- 2. Los productos en el top 5 (Consulta 2) lideran tanto en volumen
--    de unidades vendidas como en ingresos generados, indicando que
--    existe demanda probada y rentabilidad sostenida. Son candidatos
--    prioritarios para expansión de stock y campañas promocionales.

-- 3. Los clientes recurrentes (Consulta 3) representan el segmento más
--    estratégico, demostrando que la fidelización es viable en nuestro
--    modelo de negocio. Enfocarse en retención y satisfacción de este
--    grupo genera ingresos más predecibles y reduce costos de adquisición.
