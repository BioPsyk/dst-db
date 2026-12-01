use crate::helpers;
use anyhow::Result;
use std::path::PathBuf;

//=================================================================================
// Public functions

pub fn create(conn: &duckdb::Connection, project_dir: &PathBuf) -> Result<()> {
  log::info!("Creating database");

  let query = helpers::read_project_sql_file(project_dir, "create.sql")?;

  conn.execute_batch(&query)?;

  log::info!("Database created");

  Ok(())
}

pub fn destroy(db_path: &PathBuf) -> Result<()> {
  log::info!("Destroying database");

  match std::fs::remove_file(&db_path) {
    Ok(()) => {}
    Err(e) if e.kind() == std::io::ErrorKind::NotFound => {}
    Err(e) => return Err(e.into()),
  }

  log::info!("Database destroyed");
  Ok(())
}

pub fn status(conn: &duckdb::Connection, db_path: &PathBuf) -> Result<()> {
  let db_bytes: u64 = std::fs::metadata(&db_path)?.len();

  println!("- Database size: {:?} bytes", db_bytes);

  let mut stmt = conn.prepare("SHOW TABLES")?;
  let table_names = stmt
    .query_map([], |row| Ok(row.get(0)?))?
    .collect::<duckdb::Result<Vec<String>>>()?;

  println!("- Tables:");

  let mut table = comfy_table::Table::new();
  table
    .load_style(comfy_table::presets::UTF8_FULL)
    .set_header(vec!["Table", "Rows"]);

  for table_name in table_names {
    let query = format!("SELECT COUNT(*) FROM {table_name}");
    let rows: i64 = conn.query_row(&query, [], |row| row.get(0))?;

    table.add_row(vec![table_name, format!("{}", rows)]);
  }

  println!("{table}");

  Ok(())
}
