BEGIN TRANSACTION;

INSERT INTO deaths
     (
       SELECT pop.person_id
            , dea.deceased_at
            , dea.mode
            , dea.cause_1_icd_id AS icd_code1
            , dea.cause_2_icd_id AS icd_code2
            , dea.cause_3_icd_id AS icd_code3
            , dea.cause_4_icd_id AS icd_code4
         FROM read_csv('{{ dataset_path }}', delim  = ',', header = true) AS dea
              INNER JOIN population AS pop
                      ON dea.person_id = pop.source_person_id
        ORDER BY dea.deceased_at ASC
     )
    ON CONFLICT (person_id)
    DO NOTHING;

COMMIT;
