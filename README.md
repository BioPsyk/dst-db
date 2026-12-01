<br>

<div align="center">
  <p align="center">
    <strong>Dst-db is a data processing tool for <a href="https://github.com/BioPsyk/dst-data-cleaner">dst-data-cleaner</a> provided datasets</strong>
  </p>

</div>

The goal of this tool is to facilitate register based research by providing:

- Fast data processing
- Common analysis queries
- Extended datasets
- Relevant metadata

## How it works ⚙️

The tool `dst-db` imports datasets provided by [dst-data-cleaner](https://github.com/BioPsyk/dst-data-cleaner)
into a [duckdb](https://duckdb.org/) database. It then provides various commands that can be run on
the database:

- `dst-db database create` : Creates a new database
- `dst-db database status` : Shows the size of the database and the amount rows in each table
- `dst-db migrations apply` : Applies all available migrations
- `dst-db data import [dataset_path] [table_name]` : Imports the given dataset into the given table
- `dst-db query inline [query]` : Runs the given query
- `dst-db query file [sql_file_path]` : Runs the query in the given SQL file

## Examples

### Show all tables

```bash
dst-db query inline "SHOW TABLES"
```

Outputs:

```
[2026-12-16T10:23:25Z INFO  dst_db::commands::query] Executing inline query
┌───────────────────────────┐
│ name                      │
╞═══════════════════════════╡
│ deaths                    │
├╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌┤
│ diagnoses                 │
├╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌┤
│ migrations                │
├╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌┤
│ pedigree_ancestors        │
├╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌┤
│ pedigree_common_ancestors │
├╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌┤
│ pedigree_relatives        │
├╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌┤
│ population                │
├╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌┤
│ prescriptions             │
├╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌┤
│ sks_codes                 │
└───────────────────────────┘
[2026-12-16T10:23:25Z INFO  dst_db::commands::query] Inline query executed
```

### Show population size

```bash
dst-db query file <(
cat <<EOF
COPY (
       SELECT sex
            , COUNT(*) AS amount
         FROM population
        GROUP BY sex
     )
  TO './tmp/pop_sex_amount.csv' (HEADER, DELIMITER ',');
EOF
)

column -t -s , ./tmp/pop_sex_amount.csv
```

Outputs:

```
[2026-12-16T10:23:25Z INFO  dst_db::commands::query] Executing SQL file /dev/fd/63
[2026-12-16T10:23:25Z INFO  dst_db::commands::query] SQL file executed
sex     amount
female  60
male    60
```

## Support 💬

If you have any questions, suggestions, or need assistance, please [open a GitHub Issue](https://github.com/BioPsyk/dst-db/issues/new).
