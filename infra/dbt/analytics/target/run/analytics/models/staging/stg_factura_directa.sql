
  create view "analytics"."analytics"."stg_factura_directa__dbt_tmp"
    
    
  as (
    with source as (
    select run_id, payload
    from stg.raw_factura_directa
)

select
    run_id,
    record.f350_id_cia_factura::int as company_id,
    record.f350_id_co_factura as co_factura,
    record.f350_id_tipo_docto_factura as document_type,
    record.f350_consec_docto_factura::int as document_number,
    record.f350_fecha_factura::timestamp as document_date,
    record.f200_id_fact as customer_id,
    record.f200_razon_social_fact as customer_name,
    record.f461_id_cond_pago as payment_terms,
    record.f461_id_moneda_docto as currency,
    record.f461_vlr_bruto::numeric as gross_value,
    record.f461_vlr_dscto::numeric as discount_value,
    record.f461_vlr_imp::numeric as tax_value,
    record.f461_vlr_neto::numeric as net_value,
    record.f120_referencia as item_reference,
    record.f120_descripcion as item_description,
    record.f470_cant_1::numeric as quantity,
    record.f470_precio_uni::numeric as unit_price,
    record.f470_vlr_neto::numeric as line_net_value,
    record.f470_id_unidad_medida as measure_unit,
    record.f470_id_proyecto as project_id
from source,
     lateral jsonb_to_record(payload) as record(
         f350_id_cia_factura int,
         f350_id_co_factura text,
         f350_id_tipo_docto_factura text,
         f350_consec_docto_factura int,
         f350_fecha_factura timestamp,
         f200_id_fact text,
         f200_razon_social_fact text,
         f461_id_cond_pago text,
         f461_id_moneda_docto text,
         f461_vlr_bruto numeric,
         f461_vlr_dscto numeric,
         f461_vlr_imp numeric,
         f461_vlr_neto numeric,
         f120_referencia text,
         f120_descripcion text,
         f470_cant_1 numeric,
         f470_precio_uni numeric,
         f470_vlr_neto numeric,
         f470_id_unidad_medida text,
         f470_id_proyecto text
     )
  );