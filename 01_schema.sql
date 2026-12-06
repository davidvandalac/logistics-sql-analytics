-- ============================================================================
-- 01_schema.sql
-- Definirea tabelelor și a constrângerilor de integritate (DDL)
-- Domeniu: Firmă de curierat (Oracle Database)
-- ============================================================================

CREATE TABLE p_clienti (
    id_client NUMBER(6) CONSTRAINT pkey_clienti PRIMARY KEY,
    nume      VARCHAR2(20),
    adresa    VARCHAR2(20),
    telefon   VARCHAR2(20)
);

CREATE TABLE p_rute (
    id_ruta     NUMBER(6) CONSTRAINT pkey_ruta PRIMARY KEY,
    distanta_km NUMBER(5,2),
    durata_ore  NUMBER(4,2),
    origine     VARCHAR2(20),
    destinatie  VARCHAR2(20)
);

CREATE TABLE p_vehicule (
    id_vehicul    NUMBER(6) CONSTRAINT pkey_vehicul PRIMARY KEY,
    capacitate_kg NUMBER(6,2)
);

CREATE TABLE p_pachete (
    id_pachet NUMBER(6) CONSTRAINT pkey_pachete PRIMARY KEY,
    stare     VARCHAR2(20),
    greutate  NUMBER(4,1),
    id_client NUMBER(6),
    id_ruta   NUMBER(6),
    CONSTRAINT fk_pachete      FOREIGN KEY (id_client) REFERENCES p_clienti(id_client),
    CONSTRAINT fk_pachete_ruta FOREIGN KEY (id_ruta)   REFERENCES p_rute(id_ruta)
);

CREATE TABLE p_rand_rute (
    id_ruta    NUMBER(6),
    id_vehicul NUMBER(6),
    CONSTRAINT pkey_rand_rute    PRIMARY KEY (id_ruta, id_vehicul),
    CONSTRAINT fk_rand_ruta      FOREIGN KEY (id_ruta)    REFERENCES p_rute(id_ruta),
    CONSTRAINT fk_rand_vehicul   FOREIGN KEY (id_vehicul) REFERENCES p_vehicule(id_vehicul)
);

CREATE TABLE p_angajati (
    id_angajat NUMBER(6) CONSTRAINT pkey_angajati PRIMARY KEY,
    nume       VARCHAR2(20),
    id_manager NUMBER(6),
    id_vehicul NUMBER(6),
    CONSTRAINT fk_angajati_manager FOREIGN KEY (id_manager) REFERENCES p_angajati(id_angajat),
    CONSTRAINT fk_angajati         FOREIGN KEY (id_vehicul) REFERENCES p_vehicule(id_vehicul)
);
