CREATE TABLE prix_carburants_departement (
    departement VARCHAR2(3) NOT NULL,
    carburant_id NUMBER NOT NULL,
    carburant_nom VARCHAR2(30) NOT NULL,
    prix_moyen NUMBER(8,3) NOT NULL,
    prix_min NUMBER(8,3) NOT NULL,
    prix_max NUMBER(8,3) NOT NULL,
    nombre_stations NUMBER NOT NULL,

    CONSTRAINT pk_mart_carburants
        PRIMARY KEY (departement, carburant_id)
);