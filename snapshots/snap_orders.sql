{% snapshot snap_orders %}

{{
    config(
        target_schema='snapshots',
        unique_key='order_id',
        strategy='check',
        check_cols=['order_status', 'total_paid_amount', 'payment_methods']
    )
}}

select
    order_id,
    customer_id,
    order_date,
    order_status,
    total_paid_amount,
    payment_methods
from {{ ref('int_orders_enriched') }}

{% endsnapshot %}