
  create view "analytics"."analytics"."stg_companias__dbt_tmp"
    
    
  as (
    with source as (
    select run_id, payload
    from stg.raw_companias
),

parsed as (
    select
        run_id,
        record.f010_id::int as company_id,
        record.f010_razon_social as company_name,
        record.f010_nit as nit,
        record.f010_ind_estado::int as status_flag
    from source,
         lateral jsonb_to_record(payload) as record(
             f010_id int,
             f010_razon_social text,
             f010_nit text,
             f010_ind_estado int
         )
),

ranked as (
    select
        *,
        row_number() over (partition by company_id order by run_id desc) as rn
    from parsed
)

select
    run_id,
    company_id,
    company_name,
    nit,
    status_flag
from ranked
where rn = 1
  );