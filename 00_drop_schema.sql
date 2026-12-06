-- ============================================================================
-- 00_drop_schema.sql
-- Script opțional de curățare a obiectelor din schema curentă.
-- ============================================================================

DROP FUNCTION Numar_subalterni;
DROP FUNCTION Calcul_greutate_pachete_client;
DROP FUNCTION Afisare_nume_manager;

DROP PROCEDURE Afisare_manager;
DROP PROCEDURE Actualizare_capacitate_vehicul;
DROP PROCEDURE Pachete_client;

DROP TABLE p_angajati CASCADE CONSTRAINTS PURGE;
DROP TABLE p_rand_rute CASCADE CONSTRAINTS PURGE;
DROP TABLE p_pachete CASCADE CONSTRAINTS PURGE;
DROP TABLE p_vehicule CASCADE CONSTRAINTS PURGE;
DROP TABLE p_rute CASCADE CONSTRAINTS PURGE;
DROP TABLE p_clienti CASCADE CONSTRAINTS PURGE;
