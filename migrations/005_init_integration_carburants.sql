CREATE TABLE carburants (
    station_id NUMBER NOT NULL,
    carburant_id NUMBER NOT NULL,
    carburant_nom VARCHAR2(30) NOT NULL,
    prix NUMBER(8,3) NOT NULL,
    date_maj TIMESTAMP NOT NULL,
    code_postal VARCHAR2(5) NOT NULL,
    ville VARCHAR2(150),
    adresse VARCHAR2(500),

    CONSTRAINT uq_carburants_metier
        UNIQUE (station_id, carburant_id),

    CONSTRAINT ck_carburants_prix
        CHECK (prix > 0)
);