with source as (
    select * from {{ source('raw_ecommerce', 'raw_payments') }}
)

select
    cast(payment_id as integer) as payment_id,
    cast(order_id as integer) as order_id,
    lower(trim(payment_method)) as payment_method,
    cast(amount_cents as bigint) as amount_cents,
    round(cast(amount_cents as double) / 100.0, 2) as amount_currency
from source