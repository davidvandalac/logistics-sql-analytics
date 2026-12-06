-- ============================================================================
-- 06_plsql_exceptii.sql
-- Tratarea excepțiilor predefinite și a celor definite de utilizator
-- Notă: Blocurile folosesc variabile de substituție (&...) pentru input interactiv.
-- ============================================================================

SET SERVEROUTPUT ON;

-- 1. Selectarea numelui clientului și a greutății unui pachet după ID.
--    Tratare NO_DATA_FOUND și OTHERS.
DECLARE
    v_id       p_pachete.id_pachet%TYPE := &id_pachet;
    v_greutate p_pachete.greutate%TYPE;
    v_nume     p_clienti.nume%TYPE;
BEGIN
    SELECT c.nume, p.greutate
    INTO v_nume, v_greutate
    FROM p_clienti c, p_pachete p
    WHERE p.id_client = c.id_client
      AND p.id_pachet = v_id;

    DBMS_OUTPUT.PUT_LINE(
        'Pachetul cu ID-ul ' || v_id || ' a fost comandat de clientul ' ||
        v_nume || ' si are o greutate de ' || v_greutate || ' kg'
    );
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Atentie! Pachetul cu ID-ul ' || v_id || ' nu exista!');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('A aparut o alta exceptie!');
END;
/

-- 2. Selectarea numelui și a numărului de pachete comandate de un client.
--    Excepție predefinită (NO_DATA_FOUND) și excepție utilizator (fara_pachete).
DECLARE
    v_id         p_clienti.id_client%TYPE := &id_client;
    v_count      NUMBER;
    v_nume       p_clienti.nume%TYPE;
    fara_pachete EXCEPTION;
BEGIN
    SELECT nume
    INTO v_nume
    FROM p_clienti
    WHERE id_client = v_id;

    DBMS_OUTPUT.PUT_LINE('Numele clientului cu ID-ul ' || v_id || ' este ' || v_nume);

    SELECT COUNT(id_pachet)
    INTO v_count
    FROM p_pachete
    WHERE id_client = v_id;

    IF v_count = 0 THEN
        RAISE fara_pachete;
    ELSE
        DBMS_OUTPUT.PUT_LINE('Clientul a comandat ' || v_count || ' pachete');
    END IF;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Atentie! Clientul cu ID-ul ' || v_id || ' nu exista!');
    WHEN fara_pachete THEN
        DBMS_OUTPUT.PUT_LINE('Clientul cu ID-ul ' || v_id || ' nu a comandat niciun pachet!');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('A aparut o alta exceptie!');
END;
/

-- 3. Verificarea capacității unui vehicul (>= 500 kg).
--    Excepție predefinită (NO_DATA_FOUND) și excepție utilizator (capacitate_mica).
DECLARE
    v_id            p_vehicule.id_vehicul%TYPE := &id_vehicul;
    v_capacitate    p_vehicule.capacitate_kg%TYPE;
    capacitate_mica EXCEPTION;
BEGIN
    SELECT capacitate_kg
    INTO v_capacitate
    FROM p_vehicule
    WHERE id_vehicul = v_id;

    IF v_capacitate < 500 THEN
        RAISE capacitate_mica;
    ELSE
        DBMS_OUTPUT.PUT_LINE('Vehiculul cu ID-ul ' || v_id || ' are o capacitate suficienta');
    END IF;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Atentie! Vehiculul cu ID-ul ' || v_id || ' nu exista!');
    WHEN capacitate_mica THEN
        DBMS_OUTPUT.PUT_LINE('Vehiculul cu ID-ul ' || v_id || ' are o capacitate prea mica');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('A aparut o alta exceptie!');
END;
/
