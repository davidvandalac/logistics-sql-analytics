-- ============================================================================
-- 03_interogari_avansate.sql
-- Sisteme de Baze de Date Evoluate — Interogări Oracle SQL avansate
-- (Interogări ierarhice, agregări, subcereri și funcții analitice)
-- ============================================================================

--------------------------------------------------------------------------------
-- A. INTEROGĂRI IERARHICE
--------------------------------------------------------------------------------

-- 1. Afișați structura ierarhică a angajaților firmei, pornind de la managerul
--    general. Pentru fiecare angajat se vor afișa numele, nivelul ierarhic,
--    numele managerului direct și vehiculul atribuit, dacă există.
SELECT a.id_angajat,
       LPAD(' ', (LEVEL - 1) * 5) || a.nume AS ierarhie_angajat,
       a.id_manager,
       m.nume AS nume_manager,
       a.id_vehicul,
       v.capacitate_kg,
       LEVEL AS nivel_ierarhic
FROM p_angajati a, p_vehicule v, p_angajati m
WHERE a.id_vehicul = v.id_vehicul(+)
  AND a.id_manager = m.id_angajat(+)
START WITH a.id_manager IS NULL
CONNECT BY PRIOR a.id_angajat = a.id_manager;

-- 2. Pentru fiecare angajat al firmei, determinați traseul ierarhic până la
--    managerul general. Se vor afișa numele angajatului, nivelul acestuia în
--    ierarhie și lanțul complet de manageri.
SELECT nume,
       id_manager,
       LEVEL AS nivel_ierarhic,
       SYS_CONNECT_BY_PATH(nume, ' -> ') AS lant_manageri
FROM p_angajati
START WITH id_manager IS NULL
CONNECT BY PRIOR id_angajat = id_manager;

--------------------------------------------------------------------------------
-- B. AGREGĂRI, SUBCERERI, JONCȚIUNI ȘI EXPRESII CASE
--------------------------------------------------------------------------------

-- 3. Să se afișeze numele clienților care au comandat cel puțin două pachete,
--    numărul acestora și greutatea totală a pachetelor. Se vor afișa doar
--    clienții pentru care greutatea totală este mai mare decât greutatea medie
--    a unui pachet.
SELECT c.nume,
       COUNT(p.id_pachet) AS nr_pachete,
       SUM(p.greutate)    AS greutate_totala
FROM p_clienti c, p_pachete p
WHERE c.id_client = p.id_client
GROUP BY c.id_client, c.nume
HAVING COUNT(p.id_pachet) >= 2
   AND SUM(p.greutate) > (SELECT AVG(greutate) FROM p_pachete);

-- 4. Să se afișeze angajații care au un vehicul atribuit, capacitatea acestuia
--    și numărul de rute pe care este utilizat vehiculul. Se vor afișa doar
--    vehiculele cu o capacitate mai mare decât capacitatea medie a tuturor
--    vehiculelor.
SELECT a.nume,
       v.id_vehicul,
       v.capacitate_kg,
       COUNT(rr.id_ruta) AS nr_rute
FROM p_angajati a, p_vehicule v, p_rand_rute rr
WHERE a.id_vehicul = v.id_vehicul
  AND v.id_vehicul = rr.id_vehicul
  AND v.capacitate_kg > (SELECT AVG(capacitate_kg) FROM p_vehicule)
GROUP BY a.nume, v.id_vehicul, v.capacitate_kg;

-- 5. Să se afișeze id-ul pachetului, numele clientului, greutatea și categoria
--    pachetului în funcție de greutate.
SELECT p.id_pachet,
       c.nume,
       p.greutate,
       CASE
           WHEN p.greutate < 0.5 THEN 'mica'
           WHEN p.greutate BETWEEN 0.5 AND 2 THEN 'medie'
           ELSE 'mare'
       END AS categorie
FROM p_pachete p, p_clienti c
WHERE p.id_client = c.id_client
ORDER BY p.id_pachet;

-- 6. Să se afișeze id-ul și numele fiecărui client, numărul de pachete
--    comandate și greutatea totală a acestora.
SELECT c.id_client,
       c.nume,
       COUNT(p.id_pachet)     AS nr_pachete,
       NVL(SUM(p.greutate), 0) AS greutate_totala
FROM p_clienti c, p_pachete p
WHERE c.id_client = p.id_client(+)
GROUP BY c.id_client, c.nume
ORDER BY c.id_client;

-- 7. Să se afișeze pentru fiecare angajat care are un vehicul atribuit numele
--    angajatului, capacitatea vehiculului și numărul de rute pe care este
--    utilizat vehiculul (doar vehicule utilizate pe cel puțin o rută).
SELECT a.nume,
       v.id_vehicul,
       v.capacitate_kg,
       COUNT(rr.id_ruta) AS nr_rute
FROM p_angajati a, p_vehicule v, p_rand_rute rr
WHERE a.id_vehicul = v.id_vehicul
  AND v.id_vehicul = rr.id_vehicul
GROUP BY a.nume, v.id_vehicul, v.capacitate_kg;

-- 8. Afișați clienții care nu au comandat niciun pachet și adresa acestora.
SELECT c.id_client, c.nume, c.adresa
FROM p_clienti c
WHERE NOT EXISTS (
    SELECT 1
    FROM p_pachete p
    WHERE p.id_client = c.id_client
);

-- 9. Să se afișeze pentru fiecare vehicul numărul de angajați cărora le este
--    atribuit și capacitatea vehiculului.
SELECT v.id_vehicul,
       v.capacitate_kg,
       COUNT(a.id_angajat) AS nr_angajati
FROM p_vehicule v, p_angajati a
WHERE v.id_vehicul = a.id_vehicul(+)
GROUP BY v.id_vehicul, v.capacitate_kg
ORDER BY v.id_vehicul;

--------------------------------------------------------------------------------
-- C. FUNCȚII ANALITICE (WINDOW FUNCTIONS)
--------------------------------------------------------------------------------

-- 10. Calculați greutatea cumulată a pachetelor.
SELECT id_pachet,
       greutate,
       SUM(greutate) OVER (
           ORDER BY id_pachet
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS greutate_cumulata
FROM p_pachete
ORDER BY id_pachet;

-- 11. Să se afișeze pentru fiecare pachet greutatea acestuia, greutatea medie
--     a pachetelor de pe aceeași rută și diferența față de media rutei.
SELECT id_pachet,
       id_ruta,
       greutate,
       ROUND(AVG(greutate) OVER (PARTITION BY id_ruta), 2) AS greutate_medie_ruta,
       ROUND(greutate - AVG(greutate) OVER (PARTITION BY id_ruta), 2) AS diferenta_fata_de_medie
FROM p_pachete
ORDER BY id_pachet;

-- 12. Să se identifice cel mai greu pachet de pe fiecare rută (id_pachet,
--     ruta și greutatea).
SELECT id_pachet, id_ruta, greutate
FROM (
    SELECT id_pachet,
           id_ruta,
           greutate,
           RANK() OVER (PARTITION BY id_ruta ORDER BY greutate DESC) AS rang
    FROM p_pachete
)
WHERE rang = 1
ORDER BY id_ruta;

-- 13. Calculați greutatea cumulată a pachetelor pentru fiecare rută.
SELECT id_pachet,
       id_ruta,
       greutate,
       SUM(greutate) OVER (
           PARTITION BY id_ruta
           ORDER BY id_pachet
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS greutate_cumulata_ruta
FROM p_pachete
ORDER BY id_ruta, id_pachet;

-- 14. Calculați media capacității vehiculului curent și a celui anterior.
SELECT id_vehicul,
       capacitate_kg,
       ROUND(
           AVG(capacitate_kg) OVER (
               ORDER BY id_vehicul
               ROWS BETWEEN 1 PRECEDING AND CURRENT ROW
           ), 2
       ) AS medie_capacitate
FROM p_vehicule
ORDER BY id_vehicul;

-- 15. Calculați numărul cumulat de angajați pentru fiecare manager.
SELECT id_angajat,
       nume,
       id_manager,
       COUNT(*) OVER (
           PARTITION BY id_manager
           ORDER BY id_angajat
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS nr_angajati_cumulat
FROM p_angajati
WHERE id_manager IS NOT NULL
ORDER BY id_manager, id_angajat;
