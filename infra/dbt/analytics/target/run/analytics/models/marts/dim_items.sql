
  create view "analytics"."analytics"."dim_items__dbt_tmp"
    
    
  as (
    with ranked as (
    select
        *,
        row_number() over (partition by item_id order by run_id desc) as rn
    from "analytics"."analytics"."stg_items_v2"
)

select
    item_id,
    company_id,
    reference,
    description,
    short_description,
    tax_group,
    item_type,
    purchase_flag,
    sales_flag,
    manufacturing_flag,
    inventory_unit,
    updated_by,
    updated_at
from ranked
where rn = 1
  );