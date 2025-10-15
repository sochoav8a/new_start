
  
    

  create  table "analytics"."analytics"."agg_inventario_actual__dbt_tmp"
  
  
    as
  
  (
    

with latest_run as (
    select max(run_id) as run_id
    from "analytics"."analytics"."fact_inventarios"
)

select
    i.company_id,
    i.warehouse_id,
    w.warehouse_name,
    i.item_id,
    i.item_reference,
    it.description as item_description,
    i.lot_id,
    i.location_id,
    i.inventory_unit,
    i.quantity_on_hand,
    i.quantity_committed,
    i.quantity_available,
    i.quantity_pending_output,
    i.avg_unit_cost,
    i.inventory_value,
    case
        when i.quantity_available <= 0 then 'SIN_STOCK'
        when i.quantity_available < 10 then 'BAJO_STOCK'
        when i.quantity_available < 50 then 'STOCK_MEDIO'
        else 'STOCK_ALTO'
    end as stock_status
from "analytics"."analytics"."fact_inventarios" i
inner join latest_run lr on i.run_id = lr.run_id
left join "analytics"."analytics"."dim_bodegas" w on i.warehouse_id = w.warehouse_id
left join "analytics"."analytics"."dim_items" it on i.item_id::int = it.item_id
where i.quantity_on_hand > 0 or i.quantity_committed > 0
  );
  