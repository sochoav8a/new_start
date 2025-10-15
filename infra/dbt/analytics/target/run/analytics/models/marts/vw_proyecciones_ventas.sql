
  create view "analytics"."analytics"."vw_proyecciones_ventas__dbt_tmp"
    
    
  as (
    -- Vista para proyecciones y análisis de tendencias de ventas
with ventas_mensuales as (
    select
        year_month,
        sale_month,
        sum(net_value) as ventas_mes,
        count(distinct customer_id) as clientes_unicos,
        sum(quantity) as unidades_vendidas
    from "analytics"."analytics"."vw_ventas_dashboard"
    group by year_month, sale_month
),

metricas_agregadas as (
    select
        count(*) as total_meses,
        avg(ventas_mes) as promedio_mensual,
        sum(ventas_mes) as total_acumulado,
        max(ventas_mes) as mejor_mes,
        min(ventas_mes) as peor_mes,
        stddev(ventas_mes) as desviacion_estandar
    from ventas_mensuales
),

proyecciones as (
    select
        -- Métricas actuales
        ma.promedio_mensual,
        ma.total_acumulado,
        ma.mejor_mes,
        ma.peor_mes,
        ma.total_meses,

        -- Proyecciones
        round(ma.promedio_mensual * 12, 0) as proyeccion_anual,
        round(ma.promedio_mensual * 3, 0) as proyeccion_trimestral,
        round(ma.promedio_mensual * (12 - ma.total_meses), 0) as proyeccion_resto_año,

        -- Análisis de variación
        round((ma.mejor_mes - ma.peor_mes) / nullif(ma.peor_mes, 0) * 100, 2) as variacion_max_porcentual,
        round(ma.desviacion_estandar / nullif(ma.promedio_mensual, 0) * 100, 2) as coeficiente_variacion,

        -- Velocidad
        round(ma.promedio_mensual / 30, 0) as promedio_ventas_diarias,

        -- Meta sugerida (10% sobre promedio)
        round(ma.promedio_mensual * 1.1, 0) as meta_mensual_sugerida

    from metricas_agregadas ma
),

-- Calcular crecimiento mes a mes
crecimiento_mensual as (
    select
        vm.year_month,
        vm.ventas_mes,
        lag(vm.ventas_mes) over (order by vm.sale_month) as ventas_mes_anterior,
        round(
            (vm.ventas_mes - lag(vm.ventas_mes) over (order by vm.sale_month)) /
            nullif(lag(vm.ventas_mes) over (order by vm.sale_month), 0) * 100,
            2
        ) as crecimiento_porcentual
    from ventas_mensuales vm
    order by vm.sale_month desc
    limit 1  -- Solo el mes más reciente
)

-- Combinar todo en una sola fila para KPIs
select
    p.*,
    cm.year_month as ultimo_mes,
    cm.ventas_mes as ventas_ultimo_mes,
    cm.ventas_mes_anterior,
    cm.crecimiento_porcentual as crecimiento_vs_mes_anterior
from proyecciones p
cross join crecimiento_mensual cm
  );