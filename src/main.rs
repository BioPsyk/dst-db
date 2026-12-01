mod commands;
mod helpers;

use anyhow::Result;
use clap::{Parser, Subcommand};
use clap_verbosity_flag::{InfoLevel, Verbosity};
use std::path::PathBuf;
use std::process::ExitCode;

//=================================================================================
// Types

#[derive(Parser, Debug)]
#[command(
  version,
  about = "A data processing tool for Statistics Denmark register datasets."
)]
struct Args {
  /// Path to the .duckdb file to manipulate.
  #[arg(long, env = "DSTDB_PATH")]
  db_path: PathBuf,

  /// Path to project directory of dst-db.
  #[arg(long, env = "DSTDB_PROJECT_DIR")]
  project_dir: PathBuf,

  /// Path to sks codes file.
  #[arg(long, env = "DSTDB_SKS_CODES_PATH")]
  sks_codes_path: PathBuf,

  #[command(flatten)]
  verbosity: Verbosity<InfoLevel>,

  #[command(subcommand)]
  command: Commands,
}

#[derive(Subcommand, Debug)]
enum Commands {
  /// Commands for handling data in the database.
  Data {
    #[command(subcommand)]
    action: DataCommands,
  },
  /// Commands for creating and destroying a database.
  Database {
    #[command(subcommand)]
    action: DatabaseCommands,
  },
  /// Commands for handling migrations.
  Migrations {
    #[command(subcommand)]
    action: MigrationCommands,
  },
  /// Commands for executing raw SQL.
  Query {
    #[command(subcommand)]
    action: QueryCommands,
  },
}

#[derive(Subcommand, Debug)]
enum DatabaseCommands {
  /// Create and initialize a new database at the given db_path.
  Create {},

  /// Destroys the database at given db_path.
  Destroy {},

  /// Shows the status of the database at given db_path.
  Status {},
}

#[derive(Subcommand, Debug)]
enum DataCommands {
  /// Removes data from the given table name, or all tables when table name is *
  Remove {
    /// Name of the table to remove all data in.
    table_name: String,
  },
  /// Imports the given dataset into the given table name.
  Import {
    /// Path to the dataset file to import.
    dataset_path: PathBuf,
    /// Name of the table to import into.
    table_name: String,
  },
}

#[derive(Subcommand, Debug)]
enum MigrationCommands {
  /// Applies all migrations.
  Apply {},
}

#[derive(Subcommand, Debug)]
enum QueryCommands {
  /// Executes the given inline query.
  Inline {
    /// Query to to execute.
    query: String,
  },
  /// Executes given SQL file.  
  File {
    /// File to execute.
    sql_file_path: PathBuf,
  },
}

//=================================================================================
// Main

fn run(args: Args) -> Result<()> {
  let db_path = std::path::absolute(&args.db_path)?;
  let project_dir = std::path::absolute(&args.project_dir)?;
  let conn = duckdb::Connection::open(&db_path)?;

  match args.command {
    Commands::Data { action } => match action {
      DataCommands::Remove { table_name } => {
        commands::data::remove(&conn, table_name)?;
      }
      DataCommands::Import {
        dataset_path,
        table_name,
      } => {
        commands::data::import(&conn, &project_dir, &dataset_path, table_name)?;
      }
    },
    Commands::Database { action } => match action {
      DatabaseCommands::Create {} => {
        commands::database::create(&conn, &project_dir)?;
      }
      DatabaseCommands::Destroy {} => {
        conn.close().map_err(|(_, e)| e)?;

        commands::database::destroy(&db_path)?;
      }
      DatabaseCommands::Status {} => {
        commands::database::status(&conn, &db_path)?;
      }
    },
    Commands::Migrations { action } => match action {
      MigrationCommands::Apply {} => {
        commands::migrations::apply(&conn, &project_dir, &args.sks_codes_path)?;
      }
    },
    Commands::Query { action } => match action {
      QueryCommands::Inline { query } => {
        commands::query::inline(&conn, &query)?;
      }
      QueryCommands::File { sql_file_path } => {
        commands::query::file(&conn, &sql_file_path)?;
      }
    },
  }

  Ok(())
}

fn main() -> ExitCode {
  let args = Args::parse();

  env_logger::Builder::new()
    .filter_level(args.verbosity.log_level_filter())
    .init();

  if let Err(err) = run(args) {
    log::error!("{:#}", err);
    return ExitCode::FAILURE;
  }

  ExitCode::SUCCESS
}
