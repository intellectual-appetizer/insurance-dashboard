import os
import sys
import psycopg2
from psycopg2 import sql
import hashlib
from datetime import datetime

# Config — change as needed
DB_HOST = os.getenv('DB_HOST', 'localhost')
DB_PORT = int(os.getenv('DB_PORT', '5432'))
DB_NAME = os.getenv('DB_NAME', 'insurance_poc')
DB_USER = os.getenv('DB_USER', 'postgres')
DB_PASS = os.getenv('DB_PASS', 'postgres')

BASE_DIR = os.path.dirname(os.path.dirname(__file__))
SQL_DIR = os.path.join(BASE_DIR, 'sql')
SOURCE_DIR = os.path.join(os.path.expanduser('~'), 'Desktop', 'etl_sources')

def run_query(conn, query, params=None):
    with conn.cursor() as cur:
        cur.execute(query, params)

def ensure_database():
    # connect to default postgres to create DB if missing
    conn = psycopg2.connect(host=DB_HOST, port=DB_PORT, dbname='postgres', user=DB_USER, password=DB_PASS)
    conn.autocommit = True
    with conn.cursor() as cur:
        cur.execute("SELECT 1 FROM pg_database WHERE datname=%s", (DB_NAME,))
        exists = cur.fetchone()
        if not exists:
            print(f"Database {DB_NAME} not found — creating...")
            cur.execute(sql.SQL('CREATE DATABASE {}').format(sql.Identifier(DB_NAME)))
        else:
            print(f"Database {DB_NAME} exists.")
    conn.close()

def apply_sql_file(conn, path):
    print('Applying SQL:', path)
    with open(path, 'r', encoding='utf-8') as f:
        sql_text = f.read()
    with conn.cursor() as cur:
        cur.execute(sql_text)
    conn.commit()

def copy_csv_to_table(conn, csv_path, table_name):
    print(f"Copying {csv_path} -> {table_name}")
    with open(csv_path, 'r', encoding='utf-8') as f:
        cur = conn.cursor()
        # Build a simple COPY command string. Table names are internal and controlled in this script.
        copy_sql = f"COPY {table_name} FROM STDIN WITH CSV HEADER"
        cur.copy_expert(copy_sql, f)
        conn.commit()

def file_checksum(path):
    h = hashlib.sha256()
    with open(path, 'rb') as f:
        for chunk in iter(lambda: f.read(8192), b''):
            h.update(chunk)
    return h.hexdigest()

def get_processed_checksum(conn, filename):
    with conn.cursor() as cur:
        cur.execute("SELECT checksum FROM etl.processed_files WHERE filename = %s", (filename,))
        r = cur.fetchone()
        return r[0] if r else None

def upsert_processed_file(conn, filename, checksum):
    with conn.cursor() as cur:
        cur.execute("INSERT INTO etl.processed_files (filename, processed_at, checksum) VALUES (%s, now(), %s) ON CONFLICT (filename) DO UPDATE SET processed_at = now(), checksum = EXCLUDED.checksum", (filename, checksum))
    conn.commit()

def main():
    if not os.path.exists(SOURCE_DIR):
        print('Source folder not found:', SOURCE_DIR)
        sys.exit(1)

    ensure_database()

    conn = psycopg2.connect(host=DB_HOST, port=DB_PORT, dbname=DB_NAME, user=DB_USER, password=DB_PASS)

    # Apply schema
    apply_sql_file(conn, os.path.join(SQL_DIR, 'schema_staging.sql'))

    # Mapping of CSV filenames to staging tables
    files = {
        'policy_holders.csv': 'staging.policy_holder',
        'policies.csv': 'staging.policy',
        'drivers.csv': 'staging.driver',
        'claims.csv': 'staging.claim'
    }

    any_changes = False
    processed = []

    for fname, table in files.items():
        path = os.path.join(SOURCE_DIR, fname)
        if not os.path.exists(path):
            print('Warning: file not found:', path)
            continue

        checksum = file_checksum(path)
        prev = get_processed_checksum(conn, fname)
        if prev == checksum:
            print(f"Skipping unchanged file: {fname}")
            continue

        # Truncate staging table before loading (we treat each CSV as full snapshot for that entity)
        print(f"Reloading staging for {table} (file changed)")
        with conn.cursor() as cur:
            cur.execute(sql.SQL("TRUNCATE {} CASCADE").format(sql.Identifier(*table.split('.')) if '.' in table else sql.Identifier(table)))
            conn.commit()

        copy_csv_to_table(conn, path, table)
        any_changes = True
        processed.append((fname, checksum))

    # Run transforms only if any source changed
    if any_changes:
        apply_sql_file(conn, os.path.join(SQL_DIR, 'transform.sql'))
        # update processed_files entries
        for fname, checksum in processed:
            upsert_processed_file(conn, fname, checksum)
    else:
        print('No changes detected; skipping transforms.')

    conn.close()
    print('ETL completed.')

if __name__ == '__main__':
    try:
        main()
    except Exception as e:
        print('Error:', e)
        sys.exit(1)
