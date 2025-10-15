
  create view "analytics"."analytics"."fact_inventarios__dbt_tmp"
    
    
  as (
    with ranked as (
    select
        *,
        row_number() over (
            partition by f120_id_cia, f120_id, f150_id, coalesce(f400_id_lote, '')
            order by run_id desc
        ) as rn
    from "analytics"."analytics"."stg_inventarios_inv_fecha"
)

select
    run_id,
    f120_id_cia::int as company_id,
    f120_id as item_id,
    f120_referencia as item_reference,
    f150_id as warehouse_id,
    f400_id_lote as lot_id,
    f400_id_ubicacion_aux as location_id,
    f120_id_unidad_inventario as inventory_unit,
    f400_cant_existencia_1::numeric as quantity_on_hand,
    f400_cant_comprometida_1::numeric as quantity_committed,
    f400_cant_pos_1::numeric as quantity_pos,
    f400_cant_salida_sin_conf_1::numeric as quantity_pending_output,
    (f400_cant_existencia_1::numeric - coalesce(f400_cant_comprometida_1::numeric, 0)) as quantity_available,
    f400_costo_prom_uni::numeric as avg_unit_cost,
    f400_costo_prom_tot::numeric as avg_total_cost,
    (f400_cant_existencia_1::numeric * f400_costo_prom_uni::numeric) as inventory_value
from ranked
where rn = 1
  );