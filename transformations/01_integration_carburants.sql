MERGE INTO carburants cible
USING (
    WITH extraction AS (
        SELECT
            TO_NUMBER(r.external_id) AS station_id,
            p.carburant_id,
            UPPER(TRIM(p.carburant_nom)) AS carburant_nom,

            TO_NUMBER(
                REPLACE(TRIM(p.prix_brut), ',', '.'),
                '99999D999',
                'NLS_NUMERIC_CHARACTERS=''.,'''
            ) AS prix,

            TO_TIMESTAMP(
                p.date_maj_brute,
                'YYYY-MM-DD HH24:MI:SS'
            ) AS date_maj,

            JSON_VALUE(r.payload, '$.cp') AS code_postal,

            UPPER(TRIM(
                JSON_VALUE(r.payload, '$.ville')
            )) AS ville,

            TRIM(
                JSON_VALUE(r.payload, '$.adresse')
            ) AS adresse,

            r.ingested_at,
            r.id AS raw_id

        FROM staging.carburants_raw r,
            JSON_TABLE(
                JSON_VALUE(
                    r.payload,
                    '$.prix' RETURNING VARCHAR2(4000)
                ),
                '$[*]'
                COLUMNS (
                    carburant_id NUMBER PATH '$."@id"',
                    carburant_nom VARCHAR2(30) PATH '$."@nom"',
                    prix_brut VARCHAR2(30) PATH '$."@valeur"',
                    date_maj_brute VARCHAR2(30) PATH '$."@maj"'
                )
            ) p
    ),

    classement AS (
        SELECT
            e.*,
            ROW_NUMBER() OVER (
                PARTITION BY station_id, carburant_id
                ORDER BY date_maj DESC,
                         ingested_at DESC,
                         raw_id DESC
            ) AS rn
        FROM extraction e
    )

    SELECT *
    FROM classement
    WHERE rn = 1

) source

ON (
    cible.station_id = source.station_id
    AND cible.carburant_id = source.carburant_id
)

WHEN MATCHED THEN
    UPDATE SET
        cible.carburant_nom = source.carburant_nom,
        cible.prix = source.prix,
        cible.date_maj = source.date_maj,
        cible.code_postal = source.code_postal,
        cible.ville = source.ville,
        cible.adresse = source.adresse

    WHERE
        source.date_maj >= cible.date_maj
        AND (
            cible.prix <> source.prix
            OR cible.date_maj <> source.date_maj
            OR cible.carburant_nom <> source.carburant_nom
            OR cible.code_postal <> source.code_postal
            OR DECODE(cible.ville, source.ville, 0, 1) = 1
            OR DECODE(cible.adresse, source.adresse, 0, 1) = 1
        )

WHEN NOT MATCHED THEN
    INSERT (
        station_id,
        carburant_id,
        carburant_nom,
        prix,
        date_maj,
        code_postal,
        ville,
        adresse
    )
    VALUES (
        source.station_id,
        source.carburant_id,
        source.carburant_nom,
        source.prix,
        source.date_maj,
        source.code_postal,
        source.ville,
        source.adresse
    );

COMMIT;