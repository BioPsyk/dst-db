BEGIN TRANSACTION;

CREATE TEMPORARY TABLE source_ids (
  person_id uinteger PRIMARY KEY,
  source_id text     NOT NULL
);

INSERT INTO source_ids
     (
       SELECT row_number() OVER () AS person_id
            , person_id            AS source_id
         FROM read_csv('{{ dataset_path }}', delim  = ',', header = true)
        ORDER BY person_id ASC
     )
    ON CONFLICT (person_id)
    DO NOTHING;

INSERT INTO population
     (
       SELECT per.person_id AS person_id
            , mot.person_id AS mother_id
            , fat.person_id AS father_id
            , CASE WHEN sex = 'f'
                THEN 'female'
                ELSE 'male'
              END AS sex
            , born_at
            , birthplace_id
            , pop.person_id AS source_person_id
         FROM read_csv('{{ dataset_path }}', delim  = ',', header = true) AS pop
              INNER JOIN source_ids AS per
                      ON pop.person_id = per.source_id
               LEFT JOIN source_ids AS mot
                      ON pop.mother_id = mot.source_id
               LEFT JOIN source_ids AS fat
                      ON pop.father_id = fat.source_id
        ORDER BY person_id ASC
     )
    ON CONFLICT (person_id)
    DO NOTHING;

COMMIT;
