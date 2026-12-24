{{
    config(
        materialized='incremental',
        unique_key='order_id',
        on_schema_change='fail'
    )
}}

with source_orders as (
    select
        order_id,
        customer_id,
        order_date,
        order_status,
        total_paid_amount,
        payment_methods,
        case
            when order_status = 'completed' then total_paid_amount
            else 0.0
        end as net_revenue
    from {{ ref('int_orders_enriched') }}
)

select *
from source_orders

{% if is_incremental() %}
    where order_date >= (
        select coalesce(max(order_date), date '1900-01-01')
        from {{ this }}
    )
{% endif %}