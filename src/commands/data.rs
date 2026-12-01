use crate::helpers;
use anyhow::Result;
use minijinja::context;
use std::path::PathBuf;

//=================================================================================
// Public functions

pub fn remove(conn: &duckdb::Connection, table_name: String) -> Result<()> {
  log::info!("Removing data from {table_name}");

  if table_name == "*" {
    conn.execute_batch(
      "
    DELETE FROM prescriptions;
    DELETE FROM diagnoses;
    DELETE FROM deaths;
    DELETE FROM population;
    ",
    )?;
  } else {
    conn.execute_batch(&format!("DELETE FROM {table_name};"))?;
  }

  log::info!("Data removed from {table_name}");

  Ok(())
}

pub fn import(
  conn: &duckdb::Connection,
  project_dir: &PathBuf,
  dataset_path: &PathBuf,
  table_name: String,
) -> Result<()> {
  log::info!("Importing {table_name}");

  let query = helpers::render_sql_template(
    &project_dir,
    &format!("data/imports/{table_name}.sql"),
    context!(dataset_path => dataset_path.to_string_lossy()),
  )?;

  conn.execute_batch(&query)?;

  log::info!("{table_name} imported");

  Ok(())
}
