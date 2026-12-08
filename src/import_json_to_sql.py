#!/usr/bin/env python3
"""Load the relational JSON appended to data/raw/movie_list.txt into SQL Server.

Install: python -m pip install pyodbc
Set MOVIEDB_CONNECTION_STRING to a SQL Server ODBC connection string.
Run --dry-run first to validate and preview row counts.
"""
from __future__ import annotations
import argparse
import json
import os
import sys
from pathlib import Path

MARKER = "-- MOVIEMANAGEMENT SQL IMPORT JSON --"
PROJECT_ROOT = Path(__file__).resolve().parents[1]
DEFAULT_DATA = PROJECT_ROOT / "data" / "raw" / "movie_list.txt"


def load_dotenv_file() -> None:
    """Load simple KEY=VALUE entries from .env beside this script.

    Values already present in the process environment take precedence.
    """
    env_path = PROJECT_ROOT / ".env"
    if not env_path.is_file():
        return
    for line in env_path.read_text(encoding="utf-8-sig").splitlines():
        line = line.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        key, value = line.split("=", 1)
        key = key.strip()
        value = value.strip()
        if len(value) >= 2 and value[0] == value[-1] and value[0] in {"'", '"'}:
            value = value[1:-1]
        if key:
            os.environ.setdefault(key, value)

# SQL table, insertable columns, primary key columns. Order respects foreign keys.
TABLES = (
    ("AgeRating", ("AgeRatingID", "Code", "Description"), ("AgeRatingID",)),
    ("Users", ("UserID", "Email", "Password", "Age", "SubscriptionType", "CreatedAt"), ("UserID",)),
    ("Actor", ("ActorID", "ActorName", "BirthDate", "Nationality"), ("ActorID",)),
    ("Director", ("DirectorID", "DirectorName", "BirthDate", "Nationality"), ("DirectorID",)),
    ("Genre", ("GenreID", "GenreName"), ("GenreID",)),
    ("Tag", ("TagID", "TagName"), ("TagID",)),
    ("Award", ("AwardID", "AwardName", "Organization"), ("AwardID",)),
    ("Movie", ("MovieID", "Title", "Description", "ReleaseYear", "Duration", "PosterURL", "TrailerURL", "AgeRatingID"), ("MovieID",)),
    ("MovieActor", ("MovieID", "ActorID", "RoleName"), ("MovieID", "ActorID")),
    ("MovieDirector", ("MovieID", "DirectorID"), ("MovieID", "DirectorID")),
    ("MovieGenre", ("MovieID", "GenreID"), ("MovieID", "GenreID")),
    ("MovieTag", ("MovieID", "TagID"), ("MovieID", "TagID")),
    ("UserRating", ("UserID", "MovieID", "Score", "RatingTime"), ("UserID", "MovieID")),
    ("UserWatch", ("UserID", "MovieID", "WatchDuration", "Progress", "IsCompleted"), ("UserID", "MovieID")),
    ("UserFavourite", ("UserID", "MovieID", "AddedAt"), ("UserID", "MovieID")),
    ("ActorAward", ("ActorID", "AwardID", "AwardYear"), ("ActorID", "AwardID")),
    ("DirectorAward", ("DirectorID", "AwardID", "AwardYear"), ("DirectorID", "AwardID")),
    ("MovieAward", ("MovieID", "AwardID", "AwardYear"), ("MovieID", "AwardID")),
)


def none_to_null(value):
    if value is None or (isinstance(value, str) and value.strip().casefold() in {"none", "null", ""}):
        return None
    return value


def read_json(data_path: Path):
    text = data_path.read_text(encoding="utf-8-sig")
    marker_pos = text.rfind(MARKER)
    if marker_pos < 0:
        raise ValueError(f"Không thấy marker JSON: {MARKER}")
    payload = json.loads(text[marker_pos + len(MARKER):].strip())
    if not isinstance(payload.get("Tables"), dict):
        raise ValueError("JSON không có object Tables.")
    return payload


def rows_for_import(payload):
    result = []
    for table, columns, keys in TABLES:
        rows = payload["Tables"].get(table, [])
        if not isinstance(rows, list):
            raise ValueError(f"Tables.{table} phải là danh sách.")
        normalized = []
        for row_no, row in enumerate(rows, 1):
            if not isinstance(row, dict):
                raise ValueError(f"Tables.{table}[{row_no}] không phải object.")
            missing = [key for key in keys if key not in row or none_to_null(row[key]) is None]
            if missing:
                raise ValueError(f"Tables.{table}[{row_no}] thiếu khóa: {', '.join(missing)}")
            normalized.append({col: none_to_null(row.get(col)) for col in columns})
        result.append((table, columns, keys, normalized))
    return result


def insert_rows(connection_string, prepared):
    try:
        import pyodbc
    except ImportError as exc:
        raise RuntimeError("Thiếu pyodbc. Cài bằng: python -m pip install pyodbc") from exc

    conn = pyodbc.connect(connection_string, timeout=10)
    results = {}
    try:
        cur = conn.cursor()
        for table, columns, keys, rows in prepared:
            cols_sql = ", ".join(f"[{c}]" for c in columns)
            key_where = " AND ".join(f"[{k}] = ?" for k in keys)
            placeholders = ", ".join("?" for _ in columns)
            sql = (f"IF NOT EXISTS (SELECT 1 FROM [dbo].[{table}] WHERE {key_where}) "
                   f"INSERT INTO [dbo].[{table}] ({cols_sql}) VALUES ({placeholders})")
            inserted = skipped = 0
            for row in rows:
                params = tuple(row[k] for k in keys) + tuple(row[c] for c in columns)
                cur.execute(sql, params)
                if cur.rowcount == 1:
                    inserted += 1
                else:
                    skipped += 1
            results[table] = (inserted, skipped)
        conn.commit()
        return results
    except Exception:
        conn.rollback()
        raise
    finally:
        conn.close()


def main():
    parser = argparse.ArgumentParser(description="Nạp JSON MovieManagement vào SQL Server")
    parser.add_argument("--data", type=Path, default=DEFAULT_DATA, help="Đường dẫn tới data/raw/movie_list.txt")
    parser.add_argument("--dry-run", action="store_true", help="Đọc JSON và đếm dòng, không kết nối database")
    args = parser.parse_args()
    try:
        load_dotenv_file()
        payload = read_json(args.data)
        prepared = rows_for_import(payload)
        if args.dry_run:
            print(f"JSON hợp lệ: {args.data}")
            for table, _, _, rows in prepared:
                if rows:
                    print(f"{table}: {len(rows)} dòng")
            print("Dry run: chưa ghi vào database.")
            return 0
        connection_string = os.environ.get("MOVIEDB_CONNECTION_STRING", "").strip()
        if not connection_string:
            raise RuntimeError("Đặt biến môi trường MOVIEDB_CONNECTION_STRING trước khi chạy.")
        results = insert_rows(connection_string, prepared)
        for table, (inserted, skipped) in results.items():
            if inserted or skipped:
                print(f"{table}: thêm {inserted}, bỏ qua đã tồn tại {skipped}")
        return 0
    except Exception as exc:
        print(f"Lỗi: {exc}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
