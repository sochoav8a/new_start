
  create view "analytics"."analytics"."fact_movtos_contables__dbt_tmp"
    
    
  as (
    with source as (
    select run_id, payload
    from stg.raw_movtos_contables_general
),

parsed as (
    select
        run_id,
        (payload->>'f251_rowid')::int as row_id,
        (payload->>'f251_id_cia')::int as company_id,
        payload->>'f251_id_co' as co_id,
        payload->>'f251_id_tipo_docto' as document_type,
        (payload->>'f251_consec_docto')::int as document_number,
        (payload->>'f251_nro_registro')::int as entry_number,
        (payload->>'f251_fecha')::timestamp as document_date,
        payload->>'f253_id' as account_id,
        payload->>'f253_descripcion' as account_description,
        (payload->>'f251_valor_db')::numeric as debit_amount,
        (payload->>'f251_valor_cr')::numeric as credit_amount,
        payload->>'f200_id' as third_party_id,
        payload->>'f284_id' as cost_center_id,
        payload->>'f251_id_un' as business_unit,
        payload->>'f251_referencia' as reference_text,
        payload->>'f251_notas' as notes
    from source
),

ranked as (
    select
        *,
        row_number() over (partition by row_id order by run_id desc) as rn
    from parsed
)

select
    run_id,
    row_id,
    company_id,
    co_id,
    document_type,
    document_number,
    entry_number,
    document_date,
    account_id,
    account_description,
    debit_amount,
    credit_amount,
    debit_amount - coalesce(credit_amount, 0) as net_amount,
    third_party_id,
    cost_center_id,
    business_unit,
    reference_text,
    notes
from ranked
where rn = 1
  );