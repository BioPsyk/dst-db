use crate::helpers;

use anyhow::{Context, Result};
use comfy_table::{ContentArrangement, Table, presets::UTF8_FULL};
use std::path::PathBuf;

//=================================================================================
// Public functions

pub fn inline(conn: &duckdb::Connection, query: &str) -> Result<()> {
  log::info!("Executing inline query");

  let mut stmt = conn.prepare(query)?;
  let mut rows = stmt.query([])?;

  let (col_count, col_names) = rows
    .as_ref()
    .map(|s| (s.column_count(), s.column_names()))
    .unwrap_or((0, Vec::new()));

  let mut table = Table::new();
  table
    .load_style(UTF8_FULL)
    .set_content_arrangement(ContentArrangement::Dynamic)
    .set_header(col_names);

  while let Some(row) = rows.next()? {
    let mut cells: Vec<String> = Vec::with_capacity(col_count);

    for i in 0..col_count {
      let val = row.get(i)?;
      cells.push(helpers::duckdb_value_to_string(&val));
    }

    table.add_row(cells);
  }

  println!("{}", table.to_string());

  log::info!("Inline query executed");

  Ok(())
}

pub fn file(conn: &duckdb::Connection, sql_file_path: &PathBuf) -> Result<()> {
  log::info!("Executing SQL file {}", sql_file_path.to_string_lossy());

  let query = std::fs::read_to_string(sql_file_path)
    .with_context(|| format!("Failed to SQL file: {:?}", &sql_file_path))?;

  conn.execute_batch(&query)?;

  log::info!("SQL file executed");

  Ok(())
}
