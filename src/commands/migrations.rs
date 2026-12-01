use anyhow::{Context, Result};
use chrono::{Local, NaiveDateTime};
use sha1::{Digest, Sha1};
use std::path::PathBuf;

//=================================================================================
// Types

#[allow(dead_code)]
#[derive(Debug)]
pub struct Migration {
  pub name: String,
  pub hash: String,
  pub applied_at: NaiveDateTime,
}

//=================================================================================
// Private functions

fn apply_migration(
  conn: &duckdb::Connection,
  project_dir: &PathBuf,
  migration_name: &str,
) -> Result<()> {
  let sql_path = project_dir
    .join("sql")
    .join("migrations")
    .join(migration_name);

  let query = std::fs::read_to_string(&sql_path)
    .with_context(|| format!("Failed to read SQL file: {:?}", &sql_path))?;

  conn
    .execute_batch(&query)
    .with_context(|| format!("Failed to execute SQL file: {:?}", sql_path))?;

  let mut hasher = Sha1::new();
  hasher.update(query.as_bytes());
  let hash: String = hasher
    .finalize()
    .iter()
    .map(|b| format!("{:02x}", b))
    .collect();
  let applied_at = Local::now().naive_local();

  conn.execute(
    "INSERT INTO migrations (name, hash, applied_at) VALUES (?, ?, ?)",
    duckdb::params![migration_name, hash, applied_at],
  )?;

  Ok(())
}

fn get_applied_migrations(conn: &duckdb::Connection) -> Result<Vec<Migration>> {
  let mut stmt = conn.prepare("SELECT * FROM migrations")?;
  let migrations = stmt
    .query_map([], |row| {
      Ok(Migration {
        name: row.get(0)?,
        hash: row.get(1)?,
        applied_at: row.get(2)?,
      })
    })?
    .collect::<duckdb::Result<Vec<Migration>>>()?;

  Ok(migrations)
}

fn list_available_migrations(sql_dir: &PathBuf) -> Result<Vec<String>> {
  let mut results = Vec::new();

  for entry in std::fs::read_dir(sql_dir)
    .with_context(|| format!("Failed to read directory: {:?}", sql_dir))?
  {
    let path = entry?.path();

    if path.is_file() && path.extension().and_then(|ext| ext.to_str()) == Some("sql") {
      let owned_name: String = path
        .file_name()
        .and_then(|n| n.to_str())
        .map(|s| s.to_string())
        .context("Path does not have a valid UTF-8 file name")?;

      results.push(owned_name);
    }
  }

  Ok(results)
}

//=================================================================================
// Public functions

pub fn apply(
  conn: &duckdb::Connection,
  project_dir: &PathBuf,
  sks_codes_path: &PathBuf,
) -> Result<()> {
  log::info!("Applying migrations");

  conn.execute(
    "SET VARIABLE sks_codes_path = ?",
    duckdb::params![sks_codes_path.to_string_lossy()],
  )?;

  let migrations_dir = project_dir.join("sql").join("migrations");

  let applied_migrations = get_applied_migrations(&conn)?;
  let available_migrations = list_available_migrations(&migrations_dir)?;

  for available_name in available_migrations {
    let mut is_applied = false;

    for applied_migration in &applied_migrations {
      if *available_name == applied_migration.name {
        is_applied = true;
        break;
      }
    }

    if is_applied {
      continue;
    }

    apply_migration(&conn, &project_dir, &available_name)?;
  }

  log::info!("Migrations applied");

  Ok(())
}
