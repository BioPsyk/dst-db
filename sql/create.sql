BEGIN TRANSACTION;

CREATE TABLE migrations (
  name       text      PRIMARY KEY,
  hash       text      NOT NULL,
  applied_at timestamp NOT NULL
);

COMMIT;
