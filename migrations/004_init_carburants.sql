CREATE TABLE carburants_raw (
    id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    source VARCHAR2(100) NOT NULL,
    endpoint VARCHAR2(500) NOT NULL,
    external_id VARCHAR2(200) NOT NULL,
    ingested_at TIMESTAMP WITH TIME ZONE
        DEFAULT SYSTIMESTAMP NOT NULL,
    run_id VARCHAR2(100) NOT NULL,
    payload JSON NOT NULL,
    payload_hash VARCHAR2(64) NOT NULL,

    CONSTRAINT uq_carburants_raw
        UNIQUE (source, external_id, payload_hash)
);


CREATE TABLE carburants_rejets (
    id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    source VARCHAR2(100) NOT NULL,
    external_id VARCHAR2(200),
    rejected_at TIMESTAMP WITH TIME ZONE
        DEFAULT SYSTIMESTAMP NOT NULL,
    run_id VARCHAR2(100) NOT NULL,
    payload JSON NOT NULL,
    raison VARCHAR2(1000) NOT NULL
);