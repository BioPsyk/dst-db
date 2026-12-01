BEGIN TRANSACTION;

INSERT INTO prescriptions
     (
       SELECT pop.person_id
            , pre.atc_id AS atc_code
            , pre.ibnr_id
            , pre.dispensed_at
            , pre.volume
            , pre.volume_type_code
            , pre.pack_size
            , pre.strength
            , pre.strength_unit
            , pre.dosage_form
         FROM read_csv('{{ dataset_path }}', delim  = ',', header = true) AS pre
              INNER JOIN population AS pop
                      ON pre.person_id = pop.source_person_id
        ORDER BY dispensed_at ASC
     )
    ON CONFLICT (person_id, atc_code, dispensed_at)
    DO NOTHING;

COMMIT;
