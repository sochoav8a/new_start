-- ============================================
-- DASHBOARD COMERCIAL BÁSICO - QUERIES SQL
-- ============================================
-- Vista base: analytics.vw_ventas_dashboard
-- ============================================

-- ============================================
-- 1. KPI: VENTAS MES ACTUAL VS MES ANTERIOR
-- ============================================
-- Esta query compara las ventas del mes actual con el mes anterior
-- Muestra el valor absoluto y el % de crecimiento

WITH mes_actual AS (
    SELECT
        DATE_TRUNC('month', CURRENT_DATE) as mes,
        SUM(net_value) as ventas_mes_actual
    FROM analytics.vw_ventas_dashboard
    WHERE sale_date >= DATE_TRUNC('month', CURRENT_DATE)
        AND sale_date < DATE_TRUNC('month', CURRENT_DATE) + INTERVAL '1 month'
    GROUP BY 1
),
mes_anterior AS (
    SELECT
        DATE_TRUNC('month', CURRENT_DATE) - INTERVAL '1 month' as mes,
        SUM(net_value) as ventas_mes_anterior
    FROM analytics.vw_ventas_dashboard
    WHERE sale_date >= DATE_TRUNC('month', CURRENT_DATE) - INTERVAL '1 month'
        AND sale_date < DATE_TRUNC('month', CURRENT_DATE)
    GROUP BY 1
)
SELECT
    COALESCE(ma.ventas_mes_actual, 0) as ventas_mes_actual,
    COALESCE(mp.ventas_mes_anterior, 0) as ventas_mes_anterior,
    COALESCE(ma.ventas_mes_actual, 0) - COALESCE(mp.ventas_mes_anterior, 0) as diferencia,
    CASE
        WHEN COALESCE(mp.ventas_mes_anterior, 0) > 0
        THEN ROUND(((COALESCE(ma.ventas_mes_actual, 0) - COALESCE(mp.ventas_mes_anterior, 0)) / mp.ventas_mes_anterior * 100), 2)
        ELSE 0
    END as porcentaje_cambio
FROM mes_actual ma
FULL OUTER JOIN mes_anterior mp ON 1=1;


-- ============================================
-- 2. TOP 10 CLIENTES POR VENTAS
-- ============================================
-- Muestra los 10 clientes con mayor facturación en los últimos 30 días

SELECT
    customer_name as cliente,
    COUNT(*) as num_transacciones,
    SUM(quantity) as unidades_vendidas,
    SUM(net_value) as ventas_totales,
    ROUND(AVG(net_value), 2) as ticket_promedio,
    MAX(sale_date) as ultima_compra
FROM analytics.vw_ventas_dashboard
WHERE sale_date >= CURRENT_DATE - INTERVAL '30 days'
GROUP BY customer_name
ORDER BY ventas_totales DESC
LIMIT 10;


-- ============================================
-- 3. TOP 10 PRODUCTOS POR VENTAS
-- ============================================
-- Muestra los 10 productos más vendidos por volumen y valor

SELECT
    COALESCE(item_reference, 'SIN REFERENCIA') as producto,
    COUNT(*) as num_ventas,
    SUM(quantity) as unidades_vendidas,
    SUM(net_value) as valor_total,
    ROUND(AVG(unit_price), 2) as precio_promedio,
    COUNT(DISTINCT customer_name) as clientes_unicos
FROM analytics.vw_ventas_dashboard
WHERE sale_date >= CURRENT_DATE - INTERVAL '90 days'
GROUP BY item_reference
ORDER BY valor_total DESC
LIMIT 10;


-- ============================================
-- 4. TENDENCIA MENSUAL - ÚLTIMOS 6 MESES
-- ============================================
-- Evolución de ventas, transacciones y clientes por mes

SELECT
    year_month,
    TO_DATE(year_month || '-01', 'YYYY-MM-DD') as fecha_mes,
    COUNT(*) as num_transacciones,
    COUNT(DISTINCT customer_name) as clientes_unicos,
    SUM(net_value) as ventas_totales,
    ROUND(AVG(net_value), 2) as ticket_promedio,
    SUM(quantity) as unidades_vendidas
FROM analytics.vw_ventas_dashboard
WHERE sale_date >= CURRENT_DATE - INTERVAL '6 months'
GROUP BY year_month
ORDER BY year_month ASC;


-- ============================================
-- 5. KPIs GENERALES DEL MES
-- ============================================
-- Tarjetas de métricas clave para el mes actual

SELECT
    SUM(net_value) as ventas_totales_mes,
    COUNT(*) as transacciones_mes,
    COUNT(DISTINCT customer_name) as clientes_activos_mes,
    COUNT(DISTINCT item_reference) as productos_vendidos_mes,
    ROUND(AVG(net_value), 2) as ticket_promedio_mes,
    ROUND(SUM(net_value) / COUNT(DISTINCT customer_name), 2) as valor_promedio_por_cliente
FROM analytics.vw_ventas_dashboard
WHERE sale_date >= DATE_TRUNC('month', CURRENT_DATE)
    AND sale_date < DATE_TRUNC('month', CURRENT_DATE) + INTERVAL '1 month';


-- ============================================
-- 6. VENTAS POR DÍA DE LA SEMANA
-- ============================================
-- Análisis de comportamiento semanal

SELECT
    EXTRACT(DOW FROM sale_date) as dia_semana_num,
    CASE EXTRACT(DOW FROM sale_date)
        WHEN 0 THEN 'Domingo'
        WHEN 1 THEN 'Lunes'
        WHEN 2 THEN 'Martes'
        WHEN 3 THEN 'Miércoles'
        WHEN 4 THEN 'Jueves'
        WHEN 5 THEN 'Viernes'
        WHEN 6 THEN 'Sábado'
    END as dia_semana,
    COUNT(*) as transacciones,
    SUM(net_value) as ventas_totales,
    ROUND(AVG(net_value), 2) as ticket_promedio
FROM analytics.vw_ventas_dashboard
WHERE sale_date >= CURRENT_DATE - INTERVAL '30 days'
GROUP BY dia_semana_num
ORDER BY dia_semana_num;


-- ============================================
-- 7. ANÁLISIS DE CRECIMIENTO POR CLIENTE
-- ============================================
-- Compara ventas del mes actual vs mes anterior por cliente

WITH ventas_mes_actual AS (
    SELECT
        customer_name,
        SUM(net_value) as ventas_actuales
    FROM analytics.vw_ventas_dashboard
    WHERE sale_date >= DATE_TRUNC('month', CURRENT_DATE)
    GROUP BY customer_name
),
ventas_mes_anterior AS (
    SELECT
        customer_name,
        SUM(net_value) as ventas_anteriores
    FROM analytics.vw_ventas_dashboard
    WHERE sale_date >= DATE_TRUNC('month', CURRENT_DATE) - INTERVAL '1 month'
        AND sale_date < DATE_TRUNC('month', CURRENT_DATE)
    GROUP BY customer_name
)
SELECT
    COALESCE(va.customer_name, vp.customer_name) as cliente,
    COALESCE(va.ventas_actuales, 0) as ventas_mes_actual,
    COALESCE(vp.ventas_anteriores, 0) as ventas_mes_anterior,
    COALESCE(va.ventas_actuales, 0) - COALESCE(vp.ventas_anteriores, 0) as diferencia,
    CASE
        WHEN COALESCE(vp.ventas_anteriores, 0) > 0
        THEN ROUND(((COALESCE(va.ventas_actuales, 0) - COALESCE(vp.ventas_anteriores, 0)) / vp.ventas_anteriores * 100), 2)
        ELSE NULL
    END as porcentaje_cambio,
    CASE
        WHEN va.customer_name IS NOT NULL AND vp.customer_name IS NULL THEN 'NUEVO'
        WHEN va.customer_name IS NULL AND vp.customer_name IS NOT NULL THEN 'INACTIVO'
        WHEN COALESCE(va.ventas_actuales, 0) > COALESCE(vp.ventas_anteriores, 0) THEN 'CRECIENDO'
        WHEN COALESCE(va.ventas_actuales, 0) < COALESCE(vp.ventas_anteriores, 0) THEN 'DECRECIENDO'
        ELSE 'ESTABLE'
    END as estado
FROM ventas_mes_actual va
FULL OUTER JOIN ventas_mes_anterior vp ON va.customer_name = vp.customer_name
ORDER BY ventas_mes_actual DESC NULLS LAST
LIMIT 20;


-- ============================================
-- 8. DISTRIBUCIÓN DE VENTAS POR RANGO DE VALOR
-- ============================================
-- Análisis de ticket por rangos

SELECT
    CASE
        WHEN net_value < 50000 THEN '1. Menos de $50K'
        WHEN net_value < 200000 THEN '2. $50K - $200K'
        WHEN net_value < 500000 THEN '3. $200K - $500K'
        WHEN net_value < 1000000 THEN '4. $500K - $1M'
        ELSE '5. Más de $1M'
    END as rango_venta,
    COUNT(*) as num_transacciones,
    SUM(net_value) as valor_total,
    ROUND(AVG(net_value), 2) as ticket_promedio,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) as porcentaje_transacciones
FROM analytics.vw_ventas_dashboard
WHERE sale_date >= CURRENT_DATE - INTERVAL '30 days'
GROUP BY rango_venta
ORDER BY rango_venta;
