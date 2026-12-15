MERGE INTO prix_carburants_departement cible
USING (
    WITH preparation AS (
        SELECT
            CASE
                WHEN SUBSTR(code_postal, 1, 2) IN ('97', '98')
                    THEN SUBSTR(code_postal, 1, 3)
                ELSE SUBSTR(code_postal, 1, 2)
            END AS departement,

            carburant_id,
            carburant_nom,
            prix

        FROM integration.carburants
    )

    SELECT
        departement,
        carburant_id,
        MAX(carburant_nom) AS carburant_nom,
        ROUND(AVG(prix), 3) AS prix_moyen,
        MIN(prix) AS prix_min,
        MAX(prix) AS prix_max,
        COUNT(*) AS nombre_stations

    FROM preparation
    GROUP BY departement, carburant_id

) source

ON (
    cible.departement = source.departement
    AND cible.carburant_id = source.carburant_id
)

WHEN MATCHED THEN
    UPDATE SET
        cible.carburant_nom = source.carburant_nom,
        cible.prix_moyen = source.prix_moyen,
        cible.prix_min = source.prix_min,
        cible.prix_max = source.prix_max,
        cible.nombre_stations = source.nombre_stations

    WHERE
        cible.carburant_nom <> source.carburant_nom
        OR cible.prix_moyen <> source.prix_moyen
        OR cible.prix_min <> source.prix_min
        OR cible.prix_max <> source.prix_max
        OR cible.nombre_stations <> source.nombre_stations

WHEN NOT MATCHED THEN
    INSERT (
        departement,
        carburant_id,
        carburant_nom,
        prix_moyen,
        prix_min,
        prix_max,
        nombre_stations
    )
    VALUES (
        source.departement,
        source.carburant_id,
        source.carburant_nom,
        source.prix_moyen,
        source.prix_min,
        source.prix_max,
        source.nombre_stations
    );

COMMIT;