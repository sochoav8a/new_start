
  create view "analytics"."analytics"."stg_cxc_general__dbt_tmp"
    
    
  as (
    with source as (
    select run_id, payload
    from stg.raw_cxc_general
)

select
    run_id,
    record.f353_rowid::int as row_id,
    record.f353_id_cia::int as company_id,
    record.f353_id_co_cruce as co_cruce,
    record.f353_id_tipo_docto_cruce as document_type,
    record.f353_consec_docto_cruce::int as document_number,
    record.f350_id_periodo as accounting_period,
    record.f353_nro_cuota_cruce::int as installment_number,
    record.f353_fecha::timestamp as document_date,
    record.f353_fecha_cancelacion::timestamp as cancellation_date,
    record.f353_fecha_vcto::timestamp as due_date,
    record.f353_fecha_dscto_pp::timestamp as early_payment_date,
    record.f200_id as third_party_id,
    record.f201_id_sucursal as branch_id,
    record.f253_id as auxiliary_account_id,
    record.f353_total_cr::numeric as total_credit,
    record.f353_total_db::numeric as total_debit,
    record.f353_notas as notes,
    record.f353_id_un_cruce as business_unit
from source,
     lateral jsonb_to_record(payload) as record(
         f353_rowid int,
         f353_id_cia int,
         f353_id_co_cruce text,
         f353_id_tipo_docto_cruce text,
         f353_consec_docto_cruce int,
         f350_id_periodo text,
         f353_nro_cuota_cruce int,
         f353_fecha timestamp,
         f353_fecha_cancelacion timestamp,
         f353_fecha_vcto timestamp,
         f353_fecha_dscto_pp timestamp,
         f200_id text,
         f201_id_sucursal text,
         f253_id text,
         f353_total_cr numeric,
         f353_total_db numeric,
         f353_notas text,
         f353_id_un_cruce text
     )
  );