
  create view "analytics"."analytics"."fact_ventas__dbt_tmp"
    
    
  as (
    with ventas_directas as (
    select
        'FACTURA_DIRECTA' as sale_type,
        company_id,
        document_type,
        document_number,
        document_date,
        customer_id,
        customer_name,
        item_reference,
        quantity,
        unit_price,
        measure_unit,
        currency,
        payment_terms,
        quantity * unit_price as gross_amount,
        discount_value,
        (quantity * unit_price) - coalesce(discount_value, 0) as net_amount,
        tax_value,
        line_net_value as total_amount,
        project_id,
        run_id
    from "analytics"."analytics"."stg_factura_directa"
),

ventas_pedidos as (
    select
        'PEDIDO' as sale_type,
        company_id,
        document_type,
        document_number,
        cast(null as timestamp) as document_date,
        customer_id,
        customer_name,
        cast(null as text) as item_reference,
        cast(null as numeric) as quantity,
        cast(null as numeric) as unit_price,
        cast(null as text) as measure_unit,
        currency,
        cast(null as text) as payment_terms,
        gross_value as gross_amount,
        discount_value,
        net_value as net_amount,
        tax_value,
        net_value as total_amount,
        cast(null as text) as project_id,
        run_id
    from "analytics"."analytics"."stg_ventas_pedidos"
),

combined as (
    select * from ventas_directas
    union all
    select * from ventas_pedidos
),

ranked as (
    select
        *,
        row_number() over (
            partition by sale_type, document_type, document_number, coalesce(item_reference, '')
            order by run_id desc
        ) as rn
    from combined
)

select
    sale_type,
    company_id,
    document_type,
    document_number,
    document_date,
    customer_id,
    customer_name,
    item_reference,
    quantity,
    unit_price,
    measure_unit,
    currency,
    payment_terms,
    gross_amount,
    discount_value,
    net_amount,
    tax_value,
    total_amount,
    project_id,
    run_id
from ranked
where rn = 1
  );