
  create view "analytics"."analytics"."stg_salarios_nomina__dbt_tmp"
    
    
  as (
    with source as (
    select run_id, payload
    from stg.raw_salarios_nomina
)

select
    run_id,
    record.c0610_id_cia::int as company_id,
    record.f200_id as employee_id,
    record.f200_razon_social as employee_name,
    record.c0550_ind_estado::int as contract_status,
    record.c0550_id::int as contract_id,
    record.c0610_consec_tnl::int as non_working_consecutive,
    record.c0610_ind_estado as state_description,
    record.c0501_id as concept_id,
    record.c0501_descripcion as concept_description,
    case when record.c0610_fecha_inicial ~ '^\d{2}/\d{2}/\d{4}$'
         then to_timestamp(record.c0610_fecha_inicial, 'DD/MM/YYYY')
    end as start_date,
    case when record.c0610_fecha_final ~ '^\d{2}/\d{2}/\d{4}$'
         then to_timestamp(record.c0610_fecha_final, 'DD/MM/YYYY')
    end as end_date,
    record.c0610_dias::int as days_quantity,
    record.c0610_ind_prorroga as extension_flag
from source,
     lateral jsonb_to_record(payload) as record(
         c0610_id_cia int,
         f200_id text,
         f200_razon_social text,
         c0550_ind_estado int,
         c0550_id int,
         c0610_consec_tnl int,
         c0610_ind_estado text,
         c0501_id text,
         c0501_descripcion text,
         c0610_fecha_inicial text,
         c0610_fecha_final text,
         c0610_dias int,
         c0610_ind_prorroga text
     )
  );