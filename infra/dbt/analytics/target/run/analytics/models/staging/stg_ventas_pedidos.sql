
  create view "analytics"."analytics"."stg_ventas_pedidos__dbt_tmp"
    
    
  as (
    with source as (
    select run_id, payload
    from stg.raw_ventas_pedidos
)

select
    run_id,
    record.f430_id_cia::int as company_id,
    record.f430_id_co as co_id,
    record.f430_id_tipo_docto as document_type,
    record.f430_consec_docto::int as document_number,
    record.f430_fecha_entrega::timestamp as delivery_date,
    record.f430_id_fecha as order_date_id,
    record.f430_id_concepto as concept_id,
    record.f430_ind_estado::int as status_flag,
    record.f430_ind_facturado::int as invoiced_flag,
    record.f200_id_pedido_fact as customer_id,
    record.f200_razon_social_pedido_fact as customer_name,
    record.f430_id_tipo_cli_fact as customer_type,
    record.f430_id_co_fact as co_facturacion,
    record.f430_num_docto_referencia as reference_doc,
    record.f430_referencia as reference_text,
    record.f430_id_moneda_docto as currency,
    record.f430_vlr_bruto::numeric as gross_value,
    record.f430_vlr_dscto::numeric as discount_value,
    record.f430_vlr_imp::numeric as tax_value,
    record.f430_vlr_neto::numeric as net_value,
    record.f430_vlr_bruto_alt::numeric as gross_value_alt,
    record.f430_vlr_neto_alt::numeric as net_value_alt
from source,
     lateral jsonb_to_record(payload) as record(
         f430_id_cia int,
         f430_id_co text,
         f430_id_tipo_docto text,
         f430_consec_docto int,
         f430_fecha_entrega timestamp,
         f430_id_fecha text,
         f430_id_concepto text,
         f430_ind_estado int,
         f430_ind_facturado int,
         f200_id_pedido_fact text,
         f200_razon_social_pedido_fact text,
         f430_id_tipo_cli_fact text,
         f430_id_co_fact text,
         f430_num_docto_referencia text,
         f430_referencia text,
         f430_id_moneda_docto text,
         f430_vlr_bruto numeric,
         f430_vlr_dscto numeric,
         f430_vlr_imp numeric,
         f430_vlr_neto numeric,
         f430_vlr_bruto_alt numeric,
         f430_vlr_neto_alt numeric
     )
  );