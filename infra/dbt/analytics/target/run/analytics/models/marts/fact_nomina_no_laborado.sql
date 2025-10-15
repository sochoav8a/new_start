
  create view "analytics"."analytics"."fact_nomina_no_laborado__dbt_tmp"
    
    
  as (
    with base as (
    select * from "analytics"."analytics"."stg_documentos_nomina"
),
terceros as (
    select third_party_id, third_party_name
    from "analytics"."analytics"."dim_terceros"
)

select
    b.run_id,
    b.company_id,
    b.employee_id,
    t.third_party_name as employee_name,
    b.concept_id,
    b.concept_description,
    b.state_description,
    b.start_date,
    b.end_date,
    b.days_quantity,
    b.extension_flag
from base b
left join terceros t on b.employee_id = t.third_party_id
  );