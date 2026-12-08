# Movie Management System

A SQL Server database project for managing movie and TV-series catalogs, related metadata, user activity, ratings, and awards.

## Project structure

```text
data/
  processed/        Cleaned movie dataset
  raw/              Source data and JSON import payload
docs/               ERD and SQL schema report
sql/                Database schemas and starter SQL
src/                Python import utility
```

## Database scripts

- `sql/movie_tv_management_schema.sql` contains the expanded movie and TV-series schema.
- `sql/initial_movie_schema.sql` contains the original movie-only schema and query examples.

Run the schema you intend to use in SQL Server Management Studio. The Python import utility has its own table and column mapping, so verify that the target database matches that mapping before importing.

## Import JSON into SQL Server

The importer reads the JSON payload appended to `data/raw/movie_list.txt`. Install the Python dependency:

```powershell
python -m pip install -r requirements.txt
```

Set `MOVIEDB_CONNECTION_STRING` in your environment or create a local `.env` file in the project root. Keep credentials out of version control; `.env` is ignored by Git.

Validate the payload without connecting to a database:

```powershell
python src/import_json_to_sql.py --dry-run
```

After confirming the target schema and connection string, run the import:

```powershell
python src/import_json_to_sql.py
```

You can provide a different payload with `--data <path>`.

## Data and document assets

The datasets, ERD, and report are kept as provided. Check their attribution and redistribution terms before publishing or reusing them; this repository does not grant separate rights to those assets.
