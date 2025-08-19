{{ config(
    materialized='incremental',
    on_schema_change='fail'
) }}

WITH src_reviews AS (
    SELECT *
    FROM {{ ref('src_reviews') }}
)
SELECT
    {{ dbt_utils.generate_surrogate_key(['listing_id', 'review_date', 'review_text', 'reviewer_name']) }} AS review_id,
    *
FROM src_reviews
WHERE review_text IS NOT NULL

{% if is_incremental() %}
  {% if var('start_date', none) and var('end_date', none) %}
    {{ log('Loading ' ~ this ~ ' incrementally; start_date=' ~ var('start_date') ~ ', end_date=' ~ var('end_date'), info=True) }}
    AND review_date >= '{{ var("start_date") }}'
    AND review_date <  '{{ var("end_date") }}'
  {% else %}
    {{ log('Loading ' ~ this ~ ' incrementally (all dates missing)', info=True) }}
    AND review_date > (select max(review_date) from {{ this }})
  {% endif %}
{% endif %}
