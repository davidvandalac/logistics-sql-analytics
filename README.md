# Proiect SGBD & Baze de Date Evoluate — Firmă de Curierat (Oracle SQL & PL/SQL)

![Oracle](https://img.shields.io/badge/Database-Oracle%20SQL%20%2F%20PL%2FSQL-F80000?style=flat&logo=oracle&logoColor=white)
![ASE CSIE](https://img.shields.io/badge/ASE%20Bucure%C8%99ti-CSIE%20(BDSA)-003366?style=flat)
![Year](https://img.shields.io/badge/An-2026-2ea44f?style=flat)

Bază de date relațională în **Oracle** pentru gestionarea operațiunilor unei firme de curierat (clienți, pachete, rute, vehicule și angajați), reunită din două etape de proiect:
1. **SGBD Oracle (PL/SQL):** modelarea bazei de date, structuri de control, cursori impliciți și expliciți, tratarea excepțiilor, proceduri și funcții stocate.
2. **Sisteme de Baze de Date Evoluate (Oracle SQL avansat):** interogări ierarhice (`CONNECT BY`), subcereri și agregări complexe, precum și funcții analitice (window functions).

---

## Descrierea domeniului

O firmă de curierat își sistematizează informațiile pentru eficientizarea procesului de livrare prin următoarele entități:

- **`p_clienti`** — datele clienților (nume, adresă de livrare, telefon).
- **`p_pachete`** — coletele expediate, cu greutatea exprimată în kilograme, starea (`livrat` / `nelivrat`), clientul și ruta asociată.
- **`p_rute`** — rutele prestabilite (distanța în km, durata în ore, depozitul de origine și destinația finală).
- **`p_vehicule`** — vehiculele disponibile și capacitatea maximă de transport (kg).
- **`p_rand_rute`** — tabelă de legătură (M:N) între rute și vehiculele alocate acestora.
- **`p_angajati`** — angajații firmei, structura ierarhică (`id_manager`) și vehiculul atribuit (dacă există).

---

## Diagrama ER

```mermaid
erDiagram
    p_clienti ||--o{ p_pachete : "comanda"
    p_rute ||--o{ p_pachete : "transporta"
    p_rute ||--o{ p_rand_rute : "include"
    p_vehicule ||--o{ p_rand_rute : "alocat_pe"
    p_vehicule ||--o{ p_angajati : "atribuit_la"
    p_angajati ||--o{ p_angajati : "coordoneaza"

    p_clienti {
        NUMBER(6) id_client PK
        VARCHAR2(20) nume
        VARCHAR2(20) adresa
        VARCHAR2(20) telefon
    }
    p_pachete {
        NUMBER(6) id_pachet PK
        VARCHAR2(20) stare
        NUMBER(4_1) greutate
        NUMBER(6) id_client FK
        NUMBER(6) id_ruta FK
    }
    p_rute {
        NUMBER(6) id_ruta PK
        NUMBER(5_2) distanta_km
        NUMBER(4_2) durata_ore
        VARCHAR2(20) origine
        VARCHAR2(20) destinatie
    }
    p_vehicule {
        NUMBER(6) id_vehicul PK
        NUMBER(6_2) capacitate_kg
    }
    p_rand_rute {
        NUMBER(6) id_ruta PK, FK
        NUMBER(6) id_vehicul PK, FK
    }
    p_angajati {
        NUMBER(6) id_angajat PK
        VARCHAR2(20) nume
        NUMBER(6) id_manager FK
        NUMBER(6) id_vehicul FK
    }
```

---

## Structura repository-ului

```text
proiect-sgbd-curierat-oracle/
├── README.md
├── .gitignore
└── sql/
    ├── 00_drop_schema.sql              # Curățare tabele și subprograme (opțional)
    ├── 01_schema.sql                   # Crearea tabelelor și a constrângerilor (DDL)
    ├── 02_seed_data.sql                # Popularea tabelelor cu date de test (DML)
    ├── 03_interogari_avansate.sql      # Interogări ierarhice, agregări și funcții analitice
    ├── 04_plsql_structuri_control.sql  # Blocuri PL/SQL: IF, FOR, WHILE, CASE, LOOP
    ├── 05_plsql_cursori.sql            # Cursori impliciți (SQL%ROWCOUNT) și expliciți
    ├── 06_plsql_exceptii.sql           # Excepții predefinite și definite de utilizator
    ├── 07_plsql_proceduri.sql          # Proceduri stocate + blocuri de test
    └── 08_plsql_functii.sql            # Funcții stocate + blocuri de test
```

---

## Funcționalități implementate

### 1. Interogări SQL avansate (`03_interogari_avansate.sql`)
- **Interogări ierarhice:** organigrama angajaților cu indentare (`LEVEL`, `LPAD`, `START WITH ... CONNECT BY PRIOR`) și lanțul complet de raportare (`SYS_CONNECT_BY_PATH`).
- **Agregări, joncțiuni și subcereri:** filtrări cu `HAVING` față de media globală, clasificări cu `CASE`, joncțiuni externe (`(+)`), verificare absență comenzi cu `NOT EXISTS`.
- **Funcții analitice (Window Functions):** greutate cumulată globală și pe rută (`SUM() OVER`), comparație cu media rutei (`AVG() OVER (PARTITION BY ...)`), identificarea celui mai greu pachet per rută (`RANK() OVER`), medie mobilă pe vehicule (`ROWS BETWEEN 1 PRECEDING AND CURRENT ROW`) și număr cumulat de subalterni per manager (`COUNT() OVER`).

### 2. Programare PL/SQL (`04` – `08`)
- **Structuri de control:** `IF / ELSE`, `FOR LOOP`, `WHILE LOOP`, expresii `CASE`, `BASIC LOOP`.
- **Cursori:** verificarea modificărilor cu `SQL%ROWCOUNT`, parcurgere cu cursori expliciți și atributele `%NOTFOUND`, `%ROWCOUNT`.
- **Excepții:** tratarea `NO_DATA_FOUND`, `OTHERS` și a excepțiilor definite de utilizator (`fara_pachete`, `capacitate_mica`, `fara_manager`).
- **Proceduri stocate:**
  - `Pachete_client(p_id)` — listează pachetele și greutatea acestora pentru un client.
  - `Actualizare_capacitate_vehicul(p_id, p_valoare)` — actualizează capacitatea unui vehicul cu validare.
  - `Afisare_manager(p_id)` — afișează managerul direct al unui angajat.
- **Funcții stocate:**
  - `Afisare_nume_manager()` — parcurge toți angajații și apelează procedura `Afisare_manager`.
  - `Calcul_greutate_pachete_client(p_id)` — returnează greutatea totală a pachetelor comandate de un client.
  - `Numar_subalterni(p_id)` — calculează numărul de subalterni direcți ai unui angajat.

---

## Cum se rulează proiectul

Proiectul este compatibil cu **Oracle SQL Developer**, **Oracle SQL*Plus** sau **Oracle Live SQL**.

1. Deschide o conexiune într-o schemă Oracle curată (sau rulează întâi `sql/00_drop_schema.sql` dacă tabelele există deja).
2. Activează afișarea în consolă pentru blocurile PL/SQL:
   ```sql
   SET SERVEROUTPUT ON;
   ```
3. Rulează scripturile în ordinea numerotării:
   - `sql/01_schema.sql` — creează structura tabelelor.
   - `sql/02_seed_data.sql` — inserează datele inițiale.
   - `sql/03_interogari_avansate.sql` — rulează interogările SQL avansate.
   - `sql/04_plsql_structuri_control.sql` → `sql/08_plsql_functii.sql` — execută modulele PL/SQL.

> **Notă:** Scripturile `06_plsql_exceptii.sql` și `08_plsql_functii.sql` folosesc variabile de substituție (`&id_pachet`, `&id_client`, `&id_vehicul`, `&id_angajat`) pentru testare interactivă în SQL Developer / SQL*Plus. În Oracle Live SQL, înlocuiește `&...` cu o valoare numerică directă (ex. `1`, `4`, `100`).

---

## Autor

**Vandalac David**  
Academia de Studii Economice din București (ASE)  
Facultatea de Cibernetică, Statistică și Informatică Economică (CSIE)  
Programul: *Baze de Date — Suport pentru Afaceri*, 2026
