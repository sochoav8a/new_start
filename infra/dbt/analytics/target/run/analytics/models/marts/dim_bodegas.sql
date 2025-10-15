
  create view "analytics"."analytics"."dim_bodegas__dbt_tmp"
    
    
  as (
    with ranked as (
    select
        *,
        row_number() over (partition by warehouse_id order by run_id desc) as rn
    from "analytics"."analytics"."stg_bodegas"
)

select
    warehouse_id,
    warehouse_rowid,
    company_id,
    warehouse_name,
    warehouse_name_short,
    company_center,
    facility_id,
    status_flag,
    inventory_control_flag,
    multi_location_flag,
    lots_flag,
    updated_ts
from ranked
where rn = 1
  );