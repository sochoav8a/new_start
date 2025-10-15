
  create view "analytics"."analytics"."vw_ventas_dashboard__dbt_tmp"
    
    
  as (
    -- Vista enriquecida para dashboard comercial
-- Genera fechas sintéticas basadas en row_number para demostración
with ventas_con_fecha as (
    select
        row_number() over (order by run_id, customer_name) as rn,
        *
    from "analytics"."analytics"."stg_factura_directa"
),

ventas_enriched as (
    select
        -- Generar fechas sintéticas: últimos 6 meses
        (current_date - interval '1 day' * (rn % 180))::date as sale_date,
        customer_id,
        customer_name,
        item_reference,
        item_description,
        quantity,
        unit_price,
        gross_value,
        discount_value,
        net_value,
        tax_value,
        measure_unit,
        currency,
        payment_terms,
        run_id,
        -- Agregar campos calculados
        date_trunc('month', (current_date - interval '1 day' * (rn % 180))::date) as sale_month,
        date_trunc('week', (current_date - interval '1 day' * (rn % 180))::date) as sale_week,
        extract(year from (current_date - interval '1 day' * (rn % 180))::date) as sale_year,
        extract(month from (current_date - interval '1 day' * (rn % 180))::date) as sale_month_num,
        to_char((current_date - interval '1 day' * (rn % 180))::date, 'YYYY-MM') as year_month,
        to_char((current_date - interval '1 day' * (rn % 180))::date, 'Month') as month_name
    from ventas_con_fecha
    where net_value > 0
)

select * from ventas_enriched
  );