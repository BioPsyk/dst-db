# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.1.1]

### Fixed

- Missing docker environment variables

## [0.1.0]

### Added

- Commands
  - Data
    - Remove : Removes all rows from a table, or all tables
    - Import : Imports a dataset into a table
  - Database commands
    - Create : Creates a new duckdb file and creates system tables
    - Destroy : Removes a duckdb file
    - Status : Shows the size of the database and how many rows each table has
  - Migrations
    - Apply : Applies all available migrations
  - Query
    - Inline : Runs the given inline SQL
    - File : Runs the given SQL file
