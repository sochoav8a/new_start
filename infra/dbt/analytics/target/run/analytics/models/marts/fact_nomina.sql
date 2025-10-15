
  create view "analytics"."analytics"."fact_nomina__dbt_tmp"
    
    
  as (
    with nomina_salarios as (
    select
        company_id,
        employee_id,
        employee_name,
        contract_id,
        concept_id,
        concept_description,
        start_date,
        end_date,
        days_quantity,
        cast(null as numeric) as amount,
        'SALARIO' as payroll_type,
        run_id
    from "analytics"."analytics"."stg_salarios_nomina"
),

nomina_documentos as (
    select
        company_id,
        employee_id,
        employee_name,
        contract_id,
        concept_id,
        concept_description,
        start_date,
        end_date,
        days_quantity,
        cast(null as numeric) as amount,
        'DOCUMENTO' as payroll_type,
        run_id
    from "analytics"."analytics"."stg_documentos_nomina"
),

combined as (
    select * from nomina_salarios
    union all
    select * from nomina_documentos
),

ranked as (
    select
        *,
        row_number() over (
            partition by company_id, employee_id, concept_id, payroll_type, coalesce(start_date::text, '')
            order by run_id desc
        ) as rn
    from combined
)

select
    company_id,
    employee_id,
    employee_name,
    contract_id,
    concept_id,
    concept_description,
    start_date,
    end_date,
    days_quantity,
    amount,
    payroll_type,
    run_id
from ranked
where rn = 1
  );