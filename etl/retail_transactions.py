from etl.database import get_source_connection, get_dwh_connection


def load_retail_transactions():
    source_conn = get_source_connection()
    dwh_conn = get_dwh_connection()

    try:
        with source_conn.cursor() as source_cursor:
            source_cursor.execute("""
                SELECT
                    id,
                    customer_id,
                    last_status,
                    pos_origin,
                    pos_destination,
                    created_at,
                    updated_at,
                    deleted_at
                FROM retail_transactions
            """)

            records = source_cursor.fetchall()

        if not records:
            print("No source records found.")
            return

        with dwh_conn.cursor() as dwh_cursor:
            dwh_cursor.executemany("""
                INSERT INTO fact_retail_transactions (
                    id,
                    customer_id,
                    last_status,
                    pos_origin,
                    pos_destination,
                    created_at,
                    updated_at,
                    deleted_at,
                    dw_loaded_at
                )
                VALUES (%s, %s, %s, %s, %s, %s, %s, %s, NOW())
                ON CONFLICT (id)
                DO UPDATE SET
                    customer_id = EXCLUDED.customer_id,
                    last_status = EXCLUDED.last_status,
                    pos_origin = EXCLUDED.pos_origin,
                    pos_destination = EXCLUDED.pos_destination,
                    created_at = EXCLUDED.created_at,
                    updated_at = EXCLUDED.updated_at,
                    deleted_at = EXCLUDED.deleted_at,
                    dw_loaded_at = NOW()
            """, records)

        dwh_conn.commit()

        print(f"Successfully loaded {len(records)} records.")

    except Exception:
        dwh_conn.rollback()
        raise

    finally:
        source_conn.close()
        dwh_conn.close()