"""
load_raw.py  --  Stage 1: load the cleaned parquet into SQL Server (raw layer)

    job_market_cleaned_fe.parquet  ->  raw.job_market   (job_market_db)

The data is loaded as is: same rows, same values. Only technical changes:
  1) list columns (schedule_list, skills_list) -> JSON text, e.g. ["SQL","Python"]
  2) a row_id column (1..N) is added (job_id is not unique and very long)
  3) the huge `description` column is NOT loaded by default (it made the load
     hang with NVARCHAR(MAX) + pyodbc, and dbt does not use it).
     Use --with-description if you really want it.

The load is done in chunks and prints its progress, each chunk is committed.

Usage
-----
    python scripts/load_raw.py --dry-run
    python scripts/load_raw.py
    python scripts/load_raw.py --with-description
    python scripts/load_raw.py --file path/to.parquet

Credentials come from environment variables (never write them in the code):
    server address : server_address_dbt   (or DB_SERVER)
    user name      : server_user_name_dbt (or serve_user_name_dbt, DB_USER)
    password       : server_password_dbt  (or DB_PASSWORD)
    optional       : DB_PORT (default 1433), DB_NAME (default job_market_db)
If the address contains the port ("203.0.113.10,1433") it is split automatically.

Install:  pip install pandas pyarrow sqlalchemy pyodbc
Needs "ODBC Driver 18 for SQL Server" on your machine.
"""

import argparse
import json
import os
import time
from pathlib import Path
from urllib.parse import quote_plus

import pandas as pd

DEFAULT_FILE = Path(__file__).resolve().parent.parent / "data" / "job_market_cleaned_fe.parquet"
SCHEMA = "raw"
TABLE = "job_market"
LIST_COLS = ["schedule_list", "skills_list"]
CHUNK_ROWS = 5000


# --------------------------------------------------------------------------
# Prepare
# --------------------------------------------------------------------------
def list_to_json(value) -> str:
    """['SQL', 'Python'] (list/array)  ->  '["SQL", "Python"]' (text)."""
    if value is None or (not hasattr(value, "__len__") and pd.isna(value)):
        return "[]"
    if isinstance(value, str):          # already text (e.g. parquet stored it as text)
        return value
    return json.dumps([str(v) for v in value], ensure_ascii=False)


def prepare(df: pd.DataFrame) -> pd.DataFrame:
    df = df.copy()
    for col in LIST_COLS:
        if col in df.columns:
            df[col] = df[col].map(list_to_json)
    df.insert(0, "row_id", range(1, len(df) + 1))
    return df


# --------------------------------------------------------------------------
# Database
# --------------------------------------------------------------------------
def get_setting(names, default=None):
    """Return the first environment variable that is set, from a list of names."""
    for name in names:
        value = os.environ.get(name)
        if value:
            return value
    if default is not None:
        return default
    raise KeyError(f"None of these environment variables is set: {', '.join(names)}")


def split_server(address: str):
    """'203.0.113.10,1433' -> ('203.0.113.10', '1433')."""
    address = address.strip()
    for sep in (",", ":"):
        if sep in address:
            host, port = address.rsplit(sep, 1)
            return host.strip(), port.strip()
    return address, None


def get_engine():
    from sqlalchemy import create_engine

    address = get_setting(["server_address_dbt", "DB_SERVER"])
    host, port_in_address = split_server(address)
    port = port_in_address or get_setting(["DB_PORT"], default="1433")
    user = quote_plus(get_setting(["server_user_name_dbt", "serve_user_name_dbt", "DB_USER"]))
    pwd = quote_plus(get_setting(["server_password_dbt", "DB_PASSWORD"]))
    db = get_setting(["DB_NAME"], default="job_market_db")
    url = (
        f"mssql+pyodbc://{user}:{pwd}@{host}:{port}/{db}"
        "?driver=ODBC+Driver+18+for+SQL+Server&TrustServerCertificate=yes"
    )
    return create_engine(url, fast_executemany=True)


def string_length(series: pd.Series) -> int:
    """Length for an NVARCHAR column = longest value + 20% headroom (min 20)."""
    longest = int(series.dropna().astype(str).str.len().max() or 0)
    return max(20, int(longest * 1.2) + 10)


def column_types(df: pd.DataFrame) -> dict:
    """Pick a SQL Server type for every column from the data itself.
    Text columns get NVARCHAR(n) with the real size (NVARCHAR(MAX) is very slow
    with pyodbc fast_executemany), MAX is used only above 4000 characters."""
    from sqlalchemy.types import NVARCHAR, Boolean, Float, Integer

    types = {}
    for col in df.columns:
        s = df[col]
        if pd.api.types.is_bool_dtype(s):
            types[col] = Boolean()
        elif pd.api.types.is_integer_dtype(s):
            types[col] = Integer()
        elif pd.api.types.is_float_dtype(s):
            types[col] = Float()
        else:
            n = string_length(s)
            types[col] = NVARCHAR(n) if n <= 4000 else NVARCHAR(None)
    return types


def load(df: pd.DataFrame):
    from sqlalchemy import text

    engine = get_engine()
    with engine.begin() as conn:
        conn.execute(text(f"IF SCHEMA_ID('{SCHEMA}') IS NULL EXEC('CREATE SCHEMA {SCHEMA}')"))

    types = column_types(df)
    total = len(df)
    start_time = time.time()
    print(f"loading {SCHEMA}.{TABLE}: {total:,} rows in chunks of {CHUNK_ROWS:,} ...")

    for start in range(0, total, CHUNK_ROWS):
        part = df.iloc[start:start + CHUNK_ROWS]
        part.to_sql(
            TABLE, engine, schema=SCHEMA, index=False, dtype=types,
            if_exists="replace" if start == 0 else "append",
        )
        done = min(start + CHUNK_ROWS, total)
        print(f"  {done:,} / {total:,} rows  ({time.time() - start_time:.0f}s)", flush=True)

    with engine.connect() as conn:
        n = conn.execute(text(f"SELECT COUNT(*) FROM {SCHEMA}.{TABLE}")).scalar()
    print(f"{SCHEMA}.{TABLE}: {n:,} rows in the database (file has {total:,})")


# --------------------------------------------------------------------------
def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--file", default=str(DEFAULT_FILE))
    ap.add_argument("--dry-run", action="store_true", help="read + convert only, no database")
    ap.add_argument("--with-description", action="store_true",
                    help="also load the (huge) description column")
    args = ap.parse_args()

    print(f"reading {args.file} ...")
    df = pd.read_parquet(args.file)
    print(f"rows: {len(df):,} | columns in file: {df.shape[1]}")

    if not args.with_description and "description" in df.columns:
        df = df.drop(columns=["description"])
        print("description column skipped (use --with-description to load it)")

    df = prepare(df)

    if args.dry_run:
        print("\n--- dry run: nothing loaded ---")
        print(f"columns to load: {df.shape[1]}")
        for col in df.columns:
            if not (pd.api.types.is_bool_dtype(df[col]) or pd.api.types.is_numeric_dtype(df[col])):
                print(f"  {col:20s} NVARCHAR({string_length(df[col])})")
        return

    load(df)
    print("done.")


if __name__ == "__main__":
    main()