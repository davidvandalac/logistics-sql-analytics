-- ============================================================================
-- 05_plsql_cursori.sql
-- Blocuri PL/SQL cu cursori impliciți și expliciți
-- ============================================================================

SET SERVEROUTPUT ON;

-- 1. Cursor implicit (SQL%ROWCOUNT): modificarea greutății pachetului cu ID 100
--    și verificarea existenței acestuia.
BEGIN
    UPDATE p_pachete
    SET greutate = 5
    WHERE id_pachet = 100;

    IF SQL%ROWCOUNT = 0 THEN
        DBMS_OUTPUT.PUT_LINE('Nu exista pachetul cu acest ID.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('Actualizare realizata cu succes.');
    END IF;
END;
/

-- 2. Cursor explicit: afișarea angajaților care au un vehicul atribuit
--    (nume angajat, ID vehicul și capacitate).
DECLARE
    CURSOR c IS
        SELECT a.id_angajat, a.nume, a.id_vehicul, vh.capacitate_kg
        FROM p_angajati a, p_vehicule vh
        WHERE a.id_vehicul = vh.id_vehicul;
    v c%ROWTYPE;
BEGIN
    OPEN c;
    LOOP
        FETCH c INTO v;
        EXIT WHEN c%NOTFOUND;
        DBMS_OUTPUT.PUT_LINE(
            'Angajatului ' || v.nume || ' ii este atribuit vehiculul cu ID-ul ' ||
            v.id_vehicul || ' cu capacitatea de ' || v.capacitate_kg || ' kg'
        );
    END LOOP;
    CLOSE c;
END;
/

-- 3. Cursor explicit: numărul de angajați atribuiți fiecărui vehicul.
DECLARE
    CURSOR c IS
        SELECT id_vehicul, COUNT(id_angajat) AS nr_angajati
        FROM p_angajati
        WHERE id_vehicul IS NOT NULL
        GROUP BY id_vehicul;
    v c%ROWTYPE;
BEGIN
    OPEN c;
    LOOP
        FETCH c INTO v;
        EXIT WHEN c%NOTFOUND;
        DBMS_OUTPUT.PUT_LINE(
            'Vehiculului ' || v.id_vehicul || ' ii sunt atribuiti ' ||
            v.nr_angajati || ' angajati'
        );
    END LOOP;
    CLOSE c;
END;
/

-- 4. Cursor explicit cu limitare (%ROWCOUNT): afișarea primilor 2 angajați
--    care îl au ca manager pe angajatul cu ID-ul 1.
DECLARE
    CURSOR c IS
        SELECT id_angajat, nume
        FROM p_angajati
        WHERE id_manager = 1;
    v c%ROWTYPE;
BEGIN
    OPEN c;
    LOOP
        FETCH c INTO v;
        EXIT WHEN c%NOTFOUND OR c%ROWCOUNT > 2;
        DBMS_OUTPUT.PUT_LINE(v.id_angajat || ' ' || v.nume);
    END LOOP;
    CLOSE c;
END;
/
