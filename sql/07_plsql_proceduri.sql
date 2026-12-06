-- ============================================================================
-- 07_plsql_proceduri.sql
-- Proceduri stocate și blocuri anonime de apelare/testare
-- ============================================================================

SET SERVEROUTPUT ON;

-- 1. Procedura Pachete_client: afișează pachetele și greutatea acestora pentru
--    clientul al cărui ID este transmis ca parametru.
CREATE OR REPLACE PROCEDURE Pachete_client (
    p_id IN p_clienti.id_client%TYPE
) IS
    v_nume       p_clienti.nume%TYPE;
    v_count      NUMBER := 0;
    CURSOR c IS
        SELECT id_pachet, greutate
        FROM p_pachete
        WHERE id_client = p_id;
    v            c%ROWTYPE;
    fara_pachete EXCEPTION;
BEGIN
    SELECT nume
    INTO v_nume
    FROM p_clienti
    WHERE id_client = p_id;

    DBMS_OUTPUT.PUT_LINE('Pachetele clientului ' || v_nume || ' sunt:');

    OPEN c;
    LOOP
        FETCH c INTO v;
        EXIT WHEN c%NOTFOUND;
        DBMS_OUTPUT.PUT_LINE(
            'Pachet cu ID-ul ' || v.id_pachet || ' are o greutate de ' || v.greutate || ' kg'
        );
        v_count := v_count + 1;
    END LOOP;
    CLOSE c;

    IF v_count = 0 THEN
        RAISE fara_pachete;
    END IF;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Atentie! Clientul cu ID-ul ' || p_id || ' nu exista!');
    WHEN fara_pachete THEN
        DBMS_OUTPUT.PUT_LINE('Clientul cu ID-ul ' || p_id || ' nu a comandat niciun pachet!');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('A aparut o alta exceptie!');
END Pachete_client;
/

BEGIN
    Pachete_client(2);
    Pachete_client(4);
END;
/

-- 2. Procedura Actualizare_capacitate_vehicul: actualizează capacitatea unui
--    vehicul după ID și tratează cazul în care vehiculul nu există.
CREATE OR REPLACE PROCEDURE Actualizare_capacitate_vehicul (
    p_id      IN p_vehicule.id_vehicul%TYPE,
    p_valoare IN p_vehicule.capacitate_kg%TYPE
) IS
    v_capacitate p_vehicule.capacitate_kg%TYPE;
BEGIN
    UPDATE p_vehicule
    SET capacitate_kg = p_valoare
    WHERE id_vehicul = p_id;

    IF SQL%ROWCOUNT = 0 THEN
        RAISE NO_DATA_FOUND;
    END IF;

    SELECT capacitate_kg
    INTO v_capacitate
    FROM p_vehicule
    WHERE id_vehicul = p_id;

    DBMS_OUTPUT.PUT_LINE(
        'Vehiculul cu ID-ul ' || p_id || ' are acum o capacitate de ' || v_capacitate || ' kg'
    );
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Atentie! Vehiculul cu ID-ul ' || p_id || ' nu exista!');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('A aparut o alta exceptie!');
END Actualizare_capacitate_vehicul;
/

BEGIN
    Actualizare_capacitate_vehicul(5, 800);
    Actualizare_capacitate_vehicul(4, 800);
END;
/

-- 3. Procedura Afisare_manager: afișează numele managerului direct al unui
--    angajat, tratând lipsa angajatului sau lipsa unui manager.
CREATE OR REPLACE PROCEDURE Afisare_manager (
    p_id IN p_angajati.id_angajat%TYPE
) IS
    v_id_manager   p_angajati.id_angajat%TYPE;
    v_nume_manager p_angajati.nume%TYPE;
    fara_manager   EXCEPTION;
BEGIN
    SELECT id_manager
    INTO v_id_manager
    FROM p_angajati
    WHERE id_angajat = p_id;

    IF v_id_manager IS NULL THEN
        RAISE fara_manager;
    ELSE
        SELECT nume
        INTO v_nume_manager
        FROM p_angajati
        WHERE id_angajat = v_id_manager;

        DBMS_OUTPUT.PUT_LINE(
            'Managerul angajatului cu ID-ul ' || p_id || ' este ' || v_nume_manager
        );
    END IF;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Angajatul cu ID-ul ' || p_id || ' nu exista');
    WHEN fara_manager THEN
        DBMS_OUTPUT.PUT_LINE('Angajatul cu ID-ul ' || p_id || ' nu are manager');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('A aparut o alta exceptie!');
END Afisare_manager;
/

BEGIN
    Afisare_manager(1);
    Afisare_manager(3);
END;
/
