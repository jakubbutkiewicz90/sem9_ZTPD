-- zad 1
SELECT JSON_OBJECT(
    'idZesp' VALUE id_zesp,
    'nazwa'  VALUE INITCAP(nazwa),
    'adres'  VALUE INITCAP(adres)
    RETURNING JSON
) AS zespol_json
FROM ztpd.zespoly;

-- zad 2

SQL

SELECT JSON_OBJECT(
    'idPrac'   VALUE id_prac,
    'nazwisko' VALUE INITCAP(nazwisko),
    'etat'     VALUE LOWER(etat),
    'placaPod' VALUE placa_pod,
    'placaDod' VALUE placa_dod
    NULL ON NULL
    RETURNING JSON
) AS pracownik_json
FROM ztpd.pracownicy
WHERE id_zesp = 10;

SELECT JSON_OBJECT(
    'idPrac'   VALUE id_prac,
    'nazwisko' VALUE INITCAP(nazwisko),
    'etat'     VALUE LOWER(etat),
    'placaPod' VALUE placa_pod,
    'placaDod' VALUE placa_dod
    ABSENT ON NULL
    RETURNING JSON
) AS pracownik_json
FROM ztpd.pracownicy
WHERE id_zesp = 10;

-- zad 3

SELECT JSON_ARRAYAGG(
    INITCAP(nazwisko)
    ORDER BY id_prac
    RETURNING JSON
) AS nazwiska
FROM ztpd.pracownicy
WHERE id_zesp = 10;

SELECT JSON_ARRAYAGG(
    JSON_OBJECT(
        'idPrac'   VALUE id_prac,
        'nazwisko' VALUE INITCAP(nazwisko),
        'etat'     VALUE LOWER(etat),
        'placaPod' VALUE placa_pod,
        'placaDod' VALUE placa_dod
        ABSENT ON NULL
        RETURNING JSON
    )
    ORDER BY id_prac
    RETURNING JSON
) AS pracownicy
FROM ztpd.pracownicy
WHERE id_zesp = 10;

-- zad 4

SELECT JSON_OBJECT(
    'idZesp'     VALUE z.id_zesp,
    'nazwa'      VALUE INITCAP(z.nazwa),
    'adres'      VALUE INITCAP(z.adres),
    'pracownicy' VALUE COALESCE(
        (SELECT JSON_ARRAYAGG(
            JSON_OBJECT(
                'idPrac'   VALUE p.id_prac,
                'nazwisko' VALUE INITCAP(p.nazwisko),
                'etat'     VALUE LOWER(p.etat),
                'placaPod' VALUE p.placa_pod,
                'placaDod' VALUE p.placa_dod
                ABSENT ON NULL
                RETURNING JSON
            )
            ORDER BY p.id_prac
            RETURNING JSON
        )
        FROM ztpd.pracownicy p
        WHERE p.id_zesp = z.id_zesp),
        JSON_ARRAY(RETURNING JSON)
    )
    RETURNING JSON
) AS zespol_json
FROM ztpd.zespoly z
ORDER BY z.id_zesp;

-- zad 5

CREATE TABLE zespoly_json (
    id   NUMBER(4) PRIMARY KEY,
    dane JSON NOT NULL
);

-- zad 6

INSERT INTO zespoly_json (id, dane)
SELECT z.id_zesp,
       JSON_OBJECT(
           'idZesp'     VALUE z.id_zesp,
           'nazwa'      VALUE INITCAP(z.nazwa),
           'adres'      VALUE INITCAP(z.adres),
           'pracownicy' VALUE COALESCE(
               (SELECT JSON_ARRAYAGG(
                   JSON_OBJECT(
                       'idPrac'   VALUE p.id_prac,
                       'nazwisko' VALUE INITCAP(p.nazwisko),
                       'etat'     VALUE LOWER(p.etat),
                       'placaPod' VALUE p.placa_pod,
                       'placaDod' VALUE p.placa_dod
                       ABSENT ON NULL
                       RETURNING JSON
                   )
                   ORDER BY p.id_prac
                   RETURNING JSON
               )
               FROM ztpd.pracownicy p
               WHERE p.id_zesp = z.id_zesp),
               JSON_ARRAY(RETURNING JSON)
           )
           RETURNING JSON
       )
FROM ztpd.zespoly z;

-- zad 7

SELECT JSON_VALUE(dane, '$.nazwa') AS nazwa,
       JSON_VALUE(dane, '$.adres') AS adres,
       JSON_QUERY(dane, '$.pracownicy') AS pracownicy
FROM zespoly_json;

SELECT id,
       JSON_QUERY(dane, '$.pracownicy[0]') AS pierwszy_pracownik,
       JSON_VALUE(dane, '$.pracownicy[0].nazwisko') AS nazwisko
FROM zespoly_json
WHERE id IN (10, 50);

SELECT id,
       JSON_VALUE(dane, '$.pracownicy[0].placaPod' RETURNING NUMBER) AS placa_pod
FROM zespoly_json
WHERE JSON_VALUE(dane, '$.pracownicy[0].placaPod' RETURNING NUMBER) > 1000;

-- zad 8

SELECT id, JSON_VALUE(dane, '$.nazwa') AS nazwa
FROM zespoly_json
WHERE JSON_EXISTS(dane, '$.pracownicy[*].placaDod');

SELECT id, JSON_VALUE(dane, '$.nazwa') AS nazwa
FROM zespoly_json
WHERE JSON_EXISTS(dane, '$.pracownicy[*]?(@.nazwisko == "Marek")');

SELECT id, JSON_VALUE(dane, '$.nazwa') AS nazwa
FROM zespoly_json
WHERE JSON_EXISTS(dane, '$.pracownicy[1]');

SELECT id, JSON_VALUE(dane, '$.nazwa') AS nazwa
FROM zespoly_json
WHERE JSON_EXISTS(dane, '$.pracownicy[*]?(@.etat == "profesor" && @.placaPod > 1000)');

-- zad 9

SELECT jt.id_zesp, jt.nazwa, jt.adres, jt.pracownicy
FROM zespoly_json z,
     JSON_TABLE(
         z.dane, '$'
         COLUMNS (
             id_zesp    NUMBER        PATH '$.idZesp',
             nazwa      VARCHAR2(50)  PATH '$.nazwa',
             adres      VARCHAR2(100) PATH '$.adres',
             pracownicy CLOB FORMAT JSON PATH '$.pracownicy'
         )
     ) jt;

SELECT z.id AS id_zesp, jt.id_prac, jt.nazwisko, jt.etat, jt.placa_pod, jt.placa_dod
FROM zespoly_json z,
     JSON_TABLE(
         z.dane, '$.pracownicy[*]'
         COLUMNS (
             id_prac   NUMBER       PATH '$.idPrac',
             nazwisko  VARCHAR2(50) PATH '$.nazwisko',
             etat      VARCHAR2(30) PATH '$.etat',
             placa_pod NUMBER       PATH '$.placaPod',
             placa_dod NUMBER       PATH '$.placaDod'
         )
     ) jt;

SELECT jt.etat, COUNT(*) AS liczba_pracownikow
FROM zespoly_json z,
     JSON_TABLE(
         z.dane, '$.pracownicy[*]'
         COLUMNS (
             etat VARCHAR2(30) PATH '$.etat'
         )
     ) jt
GROUP BY jt.etat
ORDER BY liczba_pracownikow DESC, jt.etat ASC;

-- zad 10

SELECT z.id AS id_zesp, jt.nazwa_zespolu,
       jt.id_prac, jt.nazwisko, jt.etat, jt.placa_pod, jt.placa_dod
FROM zespoly_json z,
     JSON_TABLE(
         z.dane, '$'
         COLUMNS (
             nazwa_zespolu VARCHAR2(50) PATH '$.nazwa',
             NESTED PATH '$.pracownicy[*]'
             COLUMNS (
                 id_prac   NUMBER       PATH '$.idPrac',
                 nazwisko  VARCHAR2(50) PATH '$.nazwisko',
                 etat      VARCHAR2(30) PATH '$.etat',
                 placa_pod NUMBER       PATH '$.placaPod',
                 placa_dod NUMBER       PATH '$.placaDod'
             )
         )
     ) jt;

-- zad 11

SELECT z.id AS id_zesp, jt.nazwa_zespolu, jt.pozycja,
       jt.id_prac, jt.nazwisko, jt.etat, jt.placa_pod, jt.placa_dod
FROM zespoly_json z,
     JSON_TABLE(
         z.dane, '$'
         COLUMNS (
             nazwa_zespolu VARCHAR2(50) PATH '$.nazwa',
             NESTED PATH '$.pracownicy[*]'
             COLUMNS (
                 pozycja   FOR ORDINALITY,
                 id_prac   NUMBER       PATH '$.idPrac',
                 nazwisko  VARCHAR2(50) PATH '$.nazwisko',
                 etat      VARCHAR2(30) PATH '$.etat',
                 placa_pod NUMBER       PATH '$.placaPod',
                 placa_dod NUMBER       PATH '$.placaDod'
             )
         )
     ) jt
ORDER BY z.id, jt.pozycja;

-- zad 12

SELECT z.id AS id_zesp, jt.nazwa_zespolu, jt.pozycja,
       jt.id_prac, jt.nazwisko, jt.etat, jt.placa_pod, jt.placa_dod,
       jt.ma_place_dod
FROM zespoly_json z,
     JSON_TABLE(
         z.dane, '$'
         COLUMNS (
             nazwa_zespolu VARCHAR2(50) PATH '$.nazwa',
             NESTED PATH '$.pracownicy[*]'
             COLUMNS (
                 pozycja      FOR ORDINALITY,
                 id_prac      NUMBER       PATH '$.idPrac',
                 nazwisko     VARCHAR2(50) PATH '$.nazwisko',
                 etat         VARCHAR2(30) PATH '$.etat',
                 placa_pod    NUMBER       PATH '$.placaPod',
                 placa_dod    NUMBER       PATH '$.placaDod',
                 ma_place_dod VARCHAR2(5)  EXISTS PATH '$.placaDod'
             )
         )
     ) jt
ORDER BY z.id, jt.pozycja;

-- zad 13

SELECT id,
       JSON_QUERY(
           dane, '$.pracownicy[*].nazwisko'
           WITH WRAPPER
           EMPTY ARRAY ON EMPTY
       ) AS nazwiska
FROM zespoly_json
ORDER BY id;

-- zad 14

SELECT JSON_VALUE(
           dane, '$.pracownicy[1].placaDod'
           RETURNING NUMBER
       ) AS placa_dod
FROM zespoly_json
WHERE id = 10;

-- zad 15

SELECT JSON_VALUE(
           dane, '$.pracownicy[1].placaDod'
           RETURNING NUMBER
           ERROR ON ERROR
       ) AS placa_dod
FROM zespoly_json
WHERE id = 10;

SELECT JSON_VALUE(
           dane, '$.pracownicy[1].placaDod'
           RETURNING NUMBER
           NULL ON ERROR
       ) AS placa_dod
FROM zespoly_json
WHERE id = 10;

SELECT JSON_VALUE(
           dane, '$.pracownicy[1].placaDod'
           RETURNING NUMBER
           NULL ON EMPTY
           ERROR ON ERROR
       ) AS placa_dod
FROM zespoly_json
WHERE id = 10;

SELECT JSON_VALUE(
           dane, '$.pracownicy[1].placaDod'
           RETURNING NUMBER
           DEFAULT 0 ON EMPTY
           ERROR ON ERROR
       ) AS placa_dod
FROM zespoly_json
WHERE id = 10;

-- zad 16

SELECT JSON_SERIALIZE(dane RETURNING CLOB PRETTY) AS tekst_json
FROM zespoly_json
WHERE id = 10;

-- zad 17

WITH dokumenty AS (
    SELECT JSON_SERIALIZE(dane RETURNING CLOB PRETTY) AS tekst_json
    FROM zespoly_json
    WHERE id = 10
)
SELECT * FROM dokumenty;

-- zad 18

WITH dokumenty AS (
    SELECT JSON_SERIALIZE(dane RETURNING CLOB PRETTY) AS tekst_json
    FROM zespoly_json
    WHERE id = 10
)
SELECT *
FROM dokumenty
WHERE tekst_json IS JSON STRICT;

-- zad 19

WITH dokumenty AS (
    SELECT JSON_SERIALIZE(dane RETURNING CLOB PRETTY) AS tekst_json
    FROM zespoly_json
    WHERE id = 10
)
SELECT JSON_VALUE(JSON(tekst_json), '$.idZesp' RETURNING NUMBER) AS id_zesp
FROM dokumenty
WHERE tekst_json IS JSON STRICT;