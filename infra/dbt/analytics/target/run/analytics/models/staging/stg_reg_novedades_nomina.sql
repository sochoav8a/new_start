
  create view "analytics"."analytics"."stg_reg_novedades_nomina__dbt_tmp"
    
    
  as (
    with source as (
    select run_id, payload
    from stg.raw_reg_novedades_nomina
)

select
    run_id,
    record.c0642_rowid::int as row_id,
    record.c0642_id_periodo::int as payroll_period,
    record.c0550_id_contrato::int as contract_id,
    record.c0550_id_proyecto as project_id,
    record.f200_id as employee_id,
    record.f200_razon_social as employee_name,
    record.c0642_ind_novedad::int as novelty_type,
    record.c0642_fecha_inicial::timestamp as start_date,
    record.c0642_fecha_final::timestamp as end_date,
    record.c0642_dias::int as days_quantity,
    record.c0642_vlr_base_minima::numeric as base_value_min,
    record.c0642_vlr_base_maxima::numeric as base_value_max,
    record.c0640_id_cia::int as company_id,
    record.c0640_id_co as co_id,
    record.c0640_id_tipo_docto as document_type,
    record.c0640_consec_docto::int as document_number
from source,
     lateral jsonb_to_record(payload) as record(
         c0642_rowid int,
         c0642_id_periodo int,
         c0550_id_contrato int,
         c0550_id_proyecto text,
         f200_id text,
         f200_razon_social text,
         c0642_ind_novedad int,
         c0642_fecha_inicial timestamp,
         c0642_fecha_final timestamp,
         c0642_dias int,
         c0642_vlr_base_minima numeric,
         c0642_vlr_base_maxima numeric,
         c0640_id_cia int,
         c0640_id_co text,
         c0640_id_tipo_docto text,
         c0640_consec_docto int
     )
  );