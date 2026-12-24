{% snapshot snap_customers %}

{{
    config(
        target_schema='snapshots',
        unique_key='customer_id',
        strategy='check',
        check_cols=['email', 'city', 'first_name', 'last_name']
    )
}}

select
    customer_id,
    first_name,
    last_name,
    email,
    city,
    customer_created_at
from {{ ref('stg_customers') }}

{% endsnapshot %}