use anyhow::{Context, Result};
use chrono::{Duration, NaiveDate};
use duckdb::types::Value;
use std::path::PathBuf;

//=================================================================================
// Public functions

pub fn duckdb_value_to_string(val: &Value) -> String {
  match val {
    Value::Null => "".to_string(),
    Value::Boolean(b) => b.to_string(),
    Value::TinyInt(i) => i.to_string(),
    Value::SmallInt(i) => i.to_string(),
    Value::Int(i) => i.to_string(),
    Value::BigInt(i) => i.to_string(),
    Value::HugeInt(i) => i.to_string(),
    Value::UTinyInt(u) => u.to_string(),
    Value::USmallInt(u) => u.to_string(),
    Value::UInt(u) => u.to_string(),
    Value::UBigInt(u) => u.to_string(),
    Value::Float(f) => f.to_string(),
    Value::Double(f) => f.to_string(),
    Value::Text(s) => s.clone(),
    Value::Enum(s) => s.clone(),
    Value::Date32(days) => {
      let epoch = NaiveDate::from_ymd_opt(1970, 1, 1).unwrap();
      let date = epoch + Duration::days(*days as i64);
      date.format("%Y-%d-%m").to_string()
    }
    other => format!("{other:?}"),
  }
}

pub fn read_project_sql_file(project_dir: &PathBuf, file_name: &str) -> Result<String> {
  let sql_path = project_dir.join("sql").join(file_name);

  let query = std::fs::read_to_string(&sql_path)
    .with_context(|| format!("Failed to read project SQL file: {:?}", &sql_path))?;

  Ok(query)
}

pub fn render_sql_template(
  project_dir: &PathBuf,
  template_name: &str,
  ctx: minijinja::Value,
) -> Result<String> {
  let mut env = minijinja::Environment::new();

  let sql_dir = project_dir.join("sql");
  env.set_loader(minijinja::path_loader(sql_dir));

  let tmpl = env.get_template(template_name)?;

  Ok(tmpl.render(ctx)?)
}
