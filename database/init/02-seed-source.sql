\connect lion_source

INSERT INTO retail_transactions (
    id,
    customer_id,
    last_status,
    pos_origin,
    pos_destination,
    created_at,
    updated_at,
    deleted_at
)
SELECT
    'LP' || LPAD(n::TEXT, 6, '0'),
    'CUS' || LPAD(((n - 1) % 30 + 1)::TEXT, 4, '0'),

    CASE
        WHEN n % 20 = 0 THEN 'DELIVERED'
        ELSE (ARRAY[
            'PICKED_UP',
            'IN_TRANSIT',
            'ARRIVED_AT_SORTING',
            'OUT_FOR_DELIVERY',
            'DELIVERED'
        ])[((n - 1) % 5) + 1]
    END,

    (ARRAY[
        'JAKARTA',
        'BEKASI',
        'BANDUNG',
        'SURABAYA',
        'MEDAN'
    ])[((n - 1) % 5) + 1],

    (ARRAY[
        'BANDUNG',
        'YOGYAKARTA',
        'SEMARANG',
        'JAKARTA',
        'MAKASSAR'
    ])[((n - 1) % 5) + 1],

    timestamps.created_at,
    timestamps.updated_at,

    CASE
        WHEN n % 20 = 0 THEN timestamps.updated_at
        ELSE NULL
    END

FROM generate_series(1, 100) AS n

CROSS JOIN LATERAL (
    SELECT
        created_at,
        created_at + random() * (NOW() - created_at) AS updated_at
    FROM (
        SELECT NOW() - random() * INTERVAL '30 days' AS created_at
    ) AS c
) AS timestamps

ON CONFLICT (id) DO NOTHING;
