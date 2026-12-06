-- ============================================================================
-- 04_plsql_structuri_control.sql
-- Blocuri PL/SQL cu structuri de control variate (IF, FOR, WHILE, CASE, LOOP)
-- ============================================================================

SET SERVEROUTPUT ON;

-- 1. Să se afișeze numele și superiorul angajatului cu ID-ul 4.
--    Să se precizeze dacă acesta nu are niciun superior.
DECLARE
    v_idm          p_angajati.id_manager%TYPE;
    v_nume         p_angajati.nume%TYPE;
    v_nume_manager p_angajati.nume%TYPE;
BEGIN
    SELECT nume, id_manager
    INTO v_nume, v_idm
    FROM p_angajati
    WHERE id_angajat = 4;

    IF v_idm IS NULL THEN
        DBMS_OUTPUT.PUT_LINE('Angajatul ' || v_nume || ' nu are superior.');
    ELSE
        SELECT nume
        INTO v_nume_manager
        FROM p_angajati
        WHERE id_angajat = v_idm;

        DBMS_OUTPUT.PUT_LINE('Superiorul angajatului ' || v_nume || ' este ' || v_nume_manager);
    END IF;
END;
/

-- 2. Să se afișeze numele tuturor angajaților (buclă FOR).
DECLARE
    v_id   p_angajati.id_angajat%TYPE;
    v_nume p_angajati.nume%TYPE;
BEGIN
    FOR i IN 1..8 LOOP
        SELECT id_angajat, nume
        INTO v_id, v_nume
        FROM p_angajati
        WHERE id_angajat = i;

        DBMS_OUTPUT.PUT_LINE('Numele angajatului ' || v_id || ' este ' || v_nume);
    END LOOP;
END;
/

-- 3. Să se parcurgă toate pachetele (buclă WHILE) și să se afișeze categoria
--    de greutate (CASE):
--      < 0.5 kg        -> mica
--      între 0.5 și 2  -> medie
--      > 2 kg          -> mare
DECLARE
    i          NUMBER := 1;
    v_id       p_pachete.id_pachet%TYPE;
    v_greutate p_pachete.greutate%TYPE;
    v_afis     VARCHAR2(20);
BEGIN
    WHILE i < 5 LOOP
        SELECT id_pachet, greutate
        INTO v_id, v_greutate
        FROM p_pachete
        WHERE id_pachet = i;

        v_afis := CASE
            WHEN v_greutate < 0.5 THEN 'mica'
            WHEN v_greutate BETWEEN 0.5 AND 2 THEN 'medie'
            ELSE 'mare'
        END;

        DBMS_OUTPUT.PUT_LINE(
            'Pachetul cu ID-ul ' || v_id || ' are greutatea de ' || v_greutate ||
            ' kg (categorie: ' || v_afis || ')'
        );
        i := i + 1;
    END LOOP;
END;
/

-- 4. Să se parcurgă toți clienții (buclă LOOP) și să se afișeze ID-ul,
--    numele și adresa fiecăruia.
DECLARE
    v_id     p_clienti.id_client%TYPE;
    v_nume   p_clienti.nume%TYPE;
    v_adresa p_clienti.adresa%TYPE;
    i        NUMBER := 1;
BEGIN
    LOOP
        SELECT id_client, adresa, nume
        INTO v_id, v_adresa, v_nume
        FROM p_clienti
        WHERE id_client = i;

        DBMS_OUTPUT.PUT_LINE(
            'Clientul ' || v_id || ' este numit ' || v_nume ||
            ' si adresa acestuia este ' || v_adresa
        );
        i := i + 1;
        EXIT WHEN i > 4;
    END LOOP;
END;
/
