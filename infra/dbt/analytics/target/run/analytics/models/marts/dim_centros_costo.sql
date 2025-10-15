
  create view "analytics"."analytics"."dim_centros_costo__dbt_tmp"
    
    
  as (
    with ranked as (
    select
        *,
        row_number() over (partition by cost_center_id order by run_id desc) as rn
    from "analytics"."analytics"."stg_centros_costos"
)

select
    cost_center_id,
    company_id,
    cost_center_name,
    co_id,
    parent_cost_center,
    cost_center_group,
    business_unit,
    responsible,
    status_flag,
    updated_ts
from ranked
where rn = 1
  );