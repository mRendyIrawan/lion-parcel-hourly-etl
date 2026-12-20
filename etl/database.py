import os
import psycopg2


def get_connection(database):
    return psycopg2.connect(
        host="postgres",
        port=5432,
        dbname=database,
        user=os.environ["DB_USER"],
        password=os.environ["DB_PASSWORD"]
    )


def get_source_connection():
    return get_connection(os.environ["SOURCE_DB"])


def get_dwh_connection():
    return get_connection(os.environ["DWH_DB"])