-- ============================================================================
-- 02_seed_data.sql
-- Popularea tabelelor cu date de test (DML)
-- ============================================================================

-- Clienți
INSERT INTO p_clienti (id_client, nume, adresa, telefon) VALUES (1, 'Vandalac_David', 'ABC', '01234');
INSERT INTO p_clienti (id_client, nume, adresa, telefon) VALUES (2, 'Ionescu',        'ABF', '12356');
INSERT INTO p_clienti (id_client, nume, adresa, telefon) VALUES (3, 'Popescu',        'ADC', '02351');
INSERT INTO p_clienti (id_client, nume, adresa, telefon) VALUES (4, 'Ciobanu',        'AFG', '09813');

-- Rute
INSERT INTO p_rute (id_ruta, distanta_km, durata_ore, origine, destinatie) VALUES (1, 40, 1.5, 'A1', 'B2');
INSERT INTO p_rute (id_ruta, distanta_km, durata_ore, origine, destinatie) VALUES (2, 60, 2.0, 'A1', 'C3');

-- Vehicule
INSERT INTO p_vehicule (id_vehicul, capacitate_kg) VALUES (1, 800);
INSERT INTO p_vehicule (id_vehicul, capacitate_kg) VALUES (2, 750);
INSERT INTO p_vehicule (id_vehicul, capacitate_kg) VALUES (3, 900);
INSERT INTO p_vehicule (id_vehicul, capacitate_kg) VALUES (4, 300);

-- Pachete
INSERT INTO p_pachete (id_pachet, stare, greutate, id_client, id_ruta) VALUES (1, 'nelivrat', 0.5, 1, 1);
INSERT INTO p_pachete (id_pachet, stare, greutate, id_client, id_ruta) VALUES (2, 'livrat',   3.0, 2, 2);
INSERT INTO p_pachete (id_pachet, stare, greutate, id_client, id_ruta) VALUES (3, 'livrat',   0.1, 2, 2);
INSERT INTO p_pachete (id_pachet, stare, greutate, id_client, id_ruta) VALUES (4, 'livrat',   1.0, 3, 2);

-- Alocare vehicule pe rute (M:N)
INSERT INTO p_rand_rute (id_ruta, id_vehicul) VALUES (1, 1);
INSERT INTO p_rand_rute (id_ruta, id_vehicul) VALUES (1, 2);
INSERT INTO p_rand_rute (id_ruta, id_vehicul) VALUES (2, 2);
INSERT INTO p_rand_rute (id_ruta, id_vehicul) VALUES (2, 3);

-- Angajați (inserați în ordine ierarhică pentru a respecta cheia externă id_manager)
INSERT INTO p_angajati (id_angajat, nume, id_manager, id_vehicul) VALUES (1, 'Marin',      NULL, NULL);
INSERT INTO p_angajati (id_angajat, nume, id_manager, id_vehicul) VALUES (2, 'Dinu',       1,    NULL);
INSERT INTO p_angajati (id_angajat, nume, id_manager, id_vehicul) VALUES (3, 'Iordanescu', 1,    NULL);
INSERT INTO p_angajati (id_angajat, nume, id_manager, id_vehicul) VALUES (4, 'Stoica',     1,    1);
INSERT INTO p_angajati (id_angajat, nume, id_manager, id_vehicul) VALUES (5, 'Ciubotaru',  3,    2);
INSERT INTO p_angajati (id_angajat, nume, id_manager, id_vehicul) VALUES (6, 'Manole',     2,    2);
INSERT INTO p_angajati (id_angajat, nume, id_manager, id_vehicul) VALUES (7, 'Feraru',     2,    3);
INSERT INTO p_angajati (id_angajat, nume, id_manager, id_vehicul) VALUES (8, 'Manea',      3,    3);

COMMIT;
