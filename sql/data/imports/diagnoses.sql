BEGIN TRANSACTION;

INSERT INTO diagnoses
     (
       SELECT pop.person_id
            , dia.record_id
            , dia.patient_kind
            , dia.starts_at
            , dia.ends_at
            , dia.diagnosis_id   AS sks_code
            , dia.diagnosis_kind
            , NULL               AS extra_sks_code
         FROM read_csv('{{ dataset_path }}', delim  = ',', header = true) AS dia
              INNER JOIN population AS pop
                      ON dia.person_id = pop.source_person_id
        ORDER BY dia.starts_at ASC
     )
    ON CONFLICT (person_id, record_id, sks_code, diagnosis_kind)
    DO NOTHING;

COMMIT;
