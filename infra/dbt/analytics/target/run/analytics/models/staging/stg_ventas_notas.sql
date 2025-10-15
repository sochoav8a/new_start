
  create view "analytics"."analytics"."stg_ventas_notas__dbt_tmp"
    
    
  as (
    with source as (
    select run_id, payload
    from stg.raw_ventas_notas
)

select
    run_id,
    record.f350_id_cia_nota::int as company_id,
    record.f350_id_tipo_docto_nota as note_type,
    record.f350_consec_docto_nota::int as note_number,
    record.f350_fecha_nota::timestamp as note_date,
    record.f350_ind_estado_nota::int as note_status,
    record.f350_notas as note_text,
    record.f200_id_fact as customer_id,
    record.f200_razon_social_fact as customer_name,
    record.f461_vlr_bruto::numeric as gross_value,
    record.f461_vlr_dscto::numeric as discount_value,
    record.f461_vlr_imp::numeric as tax_value,
    record.f461_vlr_neto::numeric as net_value,
    record.f470_referencia as item_reference,
    record.f470_cant_1::numeric as quantity,
    record.f470_precio_uni::numeric as unit_price
from source,
     lateral jsonb_to_record(payload) as record(
         f350_id_cia_nota int,
         f350_id_tipo_docto_nota text,
         f350_consec_docto_nota int,
         f350_fecha_nota timestamp,
         f350_ind_estado_nota int,
         f350_notas text,
         f200_id_fact text,
         f200_razon_social_fact text,
         f461_vlr_bruto numeric,
         f461_vlr_dscto numeric,
         f461_vlr_imp numeric,
         f461_vlr_neto numeric,
         f470_referencia text,
         f470_cant_1 numeric,
         f470_precio_uni numeric
     )
  );