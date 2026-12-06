-- ============================================================================
-- 08_plsql_functii.sql
-- Funcții stocate și blocuri anonime de apelare/testare
-- Dependință: necesită procedura Afisare_manager din 07_plsql_proceduri.sql
-- ============================================================================

SET SERVEROUTPUT ON;

-- 1. Funcția Afisare_nume_manager: parcurge toți angajații și apelează
--    procedura Afisare_manager pentru fiecare.
CREATE OR REPLACE FUNCTION Afisare_nume_manager
RETURN VARCHAR2 IS
    CURSOR c IS
        SELECT id_angajat FROM p_angajati;
    v c%ROWTYPE;
BEGIN
    OPEN c;
    LOOP
        FETCH c INTO v;
        EXIT WHEN c%NOTFOUND;
        Afisare_manager(v.id_angajat);
    END LOOP;
    CLOSE c;
    RETURN 'Managerii au fost afisati';
EXCEPTION
    WHEN OTHERS THEN
        RETURN 'Eroare!';
END Afisare_nume_manager;
/

DECLARE
    v VARCHAR2(100);
BEGIN
    v := Afisare_nume_manager();
    DBMS_OUTPUT.PUT_LINE(v);
END;
/

-- 2. Funcția Calcul_greutate_pachete_client: returnează numele și greutatea
--    totală a pachetelor comandate de un client.
CREATE OR REPLACE FUNCTION Calcul_greutate_pachete_client (
    p_id IN p_clienti.id_client%TYPE
) RETURN VARCHAR2 IS
    v_nume       p_clienti.nume%TYPE;
    v_greutate   NUMBER;
    fara_pachete EXCEPTION;
BEGIN
    SELECT nume
    INTO v_nume
    FROM p_clienti
    WHERE id_client = p_id;

    SELECT SUM(greutate)
    INTO v_greutate
    FROM p_pachete
    WHERE id_client = p_id;

    IF v_greutate IS NULL THEN
        RAISE fara_pachete;
    ELSE
        RETURN 'Clientul cu numele ' || v_nume ||
               ' are pachete cu o greutate totala de ' || v_greutate || ' kg';
    END IF;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN 'Atentie! Clientul cu ID-ul ' || p_id || ' nu exista!';
    WHEN fara_pachete THEN
        RETURN 'Clientul cu ID-ul ' || p_id || ' nu a comandat niciun pachet!';
    WHEN OTHERS THEN
        RETURN 'A aparut o alta exceptie!';
END Calcul_greutate_pachete_client;
/

DECLARE
    v VARCHAR2(100);
BEGIN
    v := Calcul_greutate_pachete_client(2);
    DBMS_OUTPUT.PUT_LINE(v);
    v := Calcul_greutate_pachete_client(3);
    DBMS_OUTPUT.PUT_LINE(v);
END;
/

-- 3. Funcția Numar_subalterni: returnează numărul de subalterni direcți ai
--    angajatului specificat prin ID.
CREATE OR REPLACE FUNCTION Numar_subalterni (
    p_id IN p_angajati.id_angajat%TYPE
) RETURN NUMBER IS
    v_numar NUMBER := 0;
BEGIN
    SELECT COUNT(*)
    INTO v_numar
    FROM p_angajati
    WHERE id_manager = p_id;

    RETURN v_numar;
EXCEPTION
    WHEN OTHERS THEN
        RETURN NULL;
END Numar_subalterni;
/

DECLARE
    v_numar_subalterni NUMBER;
    v_id               p_angajati.id_angajat%TYPE := &id_angajat;
    v_nume             p_angajati.nume%TYPE;
BEGIN
    SELECT nume
    INTO v_nume
    FROM p_angajati
    WHERE id_angajat = v_id;

    v_numar_subalterni := Numar_subalterni(v_id);

    IF v_numar_subalterni IS NULL THEN
        DBMS_OUTPUT.PUT_LINE('Alta eroare!');
    ELSIF v_numar_subalterni = 0 THEN
        DBMS_OUTPUT.PUT_LINE('Angajatul ' || v_nume || ' nu are subalterni atribuiti.');
    ELSE
        DBMS_OUTPUT.PUT_LINE(
            'Numarul de subalterni ai angajatului ' || v_nume || ' este: ' || v_numar_subalterni
        );
    END IF;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Angajatul cu ID-ul ' || v_id || ' nu exista!');
END;
/
