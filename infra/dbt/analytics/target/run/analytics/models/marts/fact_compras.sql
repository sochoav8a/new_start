
  create view "analytics"."analytics"."fact_compras__dbt_tmp"
    
    
  as (
    with ranked as (
    select
        *,
        row_number() over (
            partition by f420_rowid, coalesce(f421_rowid, '')
            order by run_id desc
        ) as rn
    from "analytics"."analytics"."stg_compras_ordenes"
)

select
    run_id,
    f420_id_cia as company_id,
    f420_id_tipo_docto as document_type,
    f420_consec_docto::int as document_number,
    f420_fecha::timestamp as document_date,
    f420_id_co as co_id,
    f200_id_prov as supplier_id,
    f200_razon_social_prov as supplier_name,
    f120_id as item_id,
    f120_referencia as item_reference,
    f120_descripcion as item_description,
    f150_id as warehouse_id,
    f421_cant_pedida::numeric as quantity_ordered,
    f421_cant_entrada::numeric as quantity_received,
    f421_id_unidad_medida as measure_unit,
    f421_precio_unitario::numeric as unit_price,
    f420_id_moneda_docto as currency,
    f420_id_cond_pago as payment_terms,
    f421_vlr_bruto::numeric as gross_amount,
    f421_vlr_dscto_linea::numeric as line_discount,
    f421_vlr_dscto_global::numeric as global_discount,
    (f421_vlr_bruto::numeric - coalesce(f421_vlr_dscto_linea::numeric, 0) - coalesce(f421_vlr_dscto_global::numeric, 0)) as net_amount,
    f421_vlr_imp::numeric as tax_amount,
    f421_vlr_neto::numeric as total_amount,
    f421_id_ccosto as cost_center_id,
    f421_fecha_entrega::date as delivery_date,
    f420_ind_estado as status
from ranked
where rn = 1
  );