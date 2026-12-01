BEGIN TRANSACTION;

-----------------------------------------------------------------------------------
-- Types
-----------------------------------------------------------------------------------

CREATE TYPE relative_kind AS ENUM
     ( 'parent'
     , 'offspring'
     , 'sibling'
     , 'cousin'
     , 'pibling'
     , 'nibling'
     );

CREATE TYPE sex AS ENUM
     ( 'female'
     , 'male'
     );

-----------------------------------------------------------------------------------
-- Metadata
-----------------------------------------------------------------------------------

CREATE TABLE sks_codes (
  code        text PRIMARY KEY,
  category    text NOT NULL,
  description text NOT NULL,
  started_at  date NOT NULL,
  changed_at  date NOT NULL,
  ended_at    date NOT NULL
);

CREATE INDEX code_idx ON sks_codes (code);

INSERT INTO sks_codes
     (
       SELECT code
            , category
            , description
            , strptime(started_at::text, '%Y%m%d')
            , strptime(changed_at::text, '%Y%m%d')
            , strptime(ended_at::text, '%Y%m%d')
         FROM read_csv(getvariable('sks_codes_path'), delim  = ',', header = true)
        ORDER BY code ASC
     )
    ON CONFLICT (code)
    DO NOTHING;

-----------------------------------------------------------------------------------
-- Population
-----------------------------------------------------------------------------------

CREATE TABLE population (
  person_id        uinteger  PRIMARY KEY,
  mother_id        uinteger,
  father_id        uinteger,
  sex              sex       NOT NULL,
  born_at          date      NOT NULL,
  birthplace_id    text,
  source_person_id text      NOT NULL
);

CREATE INDEX mother_id_idx ON population (mother_id);
CREATE INDEX father_id_idx ON population (father_id);

-----------------------------------------------------------------------------------
-- Medical
-----------------------------------------------------------------------------------

CREATE TABLE deaths (
  person_id      uinteger  PRIMARY KEY REFERENCES population (person_id),
  deceased_at    date      NOT NULL,
  mode           text,
  icd_code1      text      NOT NULL,
  icd_code2      text,
  icd_code3      text,
  icd_code4      text
);

CREATE INDEX deceased_at_idx ON deaths (deceased_at);
CREATE INDEX icd_code1_idx ON deaths (icd_code1);

CREATE TABLE diagnoses (
  person_id      uinteger REFERENCES population (person_id),
  record_id      text     NOT NULL,
  patient_kind   text     NOT NULL,
  starts_at      date     NOT NULL,
  ends_at        date,
  sks_code       text     REFERENCES sks_codes (code),
  diagnosis_kind text     NOT NULL,
  extra_sks_code text     REFERENCES sks_codes (code),

  PRIMARY KEY(person_id, record_id, sks_code, diagnosis_kind)
);

CREATE INDEX sks_code_idx ON diagnoses (sks_code);
CREATE INDEX extra_sks_code_idx ON diagnoses (extra_sks_code);

CREATE TABLE prescriptions (
  person_id        uinteger REFERENCES population (person_id),
  atc_code         text     NOT NULL,
  ibnr_id          text     NOT NULL,
  dispensed_at     date     NOT NULL,
  volume           uinteger,
  volume_type_code text,
  pack_size        uinteger,
  strength         uinteger,
  strength_unit    text,
  dosage_form      text,

  PRIMARY KEY(person_id, atc_code, dispensed_at)
);

CREATE INDEX atc_code_idx ON prescriptions (atc_code);

COMMIT;
