-- zad 1

CREATE TYPE samochod AS OBJECT (
    marka VARCHAR2(20),
    model VARCHAR2(20),
    kilometry NUMBER,
    data_produkcji DATE,
    cena NUMBER(10, 2)
);
/

CREATE TABLE samochody OF samochod;

INSERT INTO samochody VALUES (NEW samochod('FIAT', 'BRAVA', 60000, DATE '1999-11-30', 25000));
INSERT INTO samochody VALUES (NEW samochod('FORD', 'MONDEO', 80000, DATE '1997-05-10', 45000));
INSERT INTO samochody VALUES (NEW samochod('MAZDA', '323', 12000, DATE '2000-09-22', 52000));

SELECT * FROM samochody;

-- zad 2

ALTER TYPE samochod ADD MEMBER FUNCTION wartosc RETURN NUMBER CASCADE;

CREATE OR REPLACE TYPE BODY samochod AS
    MEMBER FUNCTION wartosc RETURN NUMBER IS
        wiek NUMBER;
    BEGIN
        wiek := EXTRACT(YEAR FROM CURRENT_DATE) - EXTRACT(YEAR FROM data_produkcji);
        RETURN ROUND(cena * POWER(0.9, wiek), 2);
    END wartosc;
END;
/

SELECT s.marka, s.cena, s.wartosc() FROM samochody s;

-- zad 3

ALTER TYPE samochod ADD MAP MEMBER FUNCTION odwzoruj RETURN NUMBER CASCADE;

CREATE OR REPLACE TYPE BODY samochod AS
    MEMBER FUNCTION wartosc RETURN NUMBER IS
        wiek NUMBER;
    BEGIN
        wiek := EXTRACT(YEAR FROM CURRENT_DATE) - EXTRACT(YEAR FROM data_produkcji);
        RETURN ROUND(cena * POWER(0.9, wiek), 2);
    END wartosc;

    MAP MEMBER FUNCTION odwzoruj RETURN NUMBER IS
    BEGIN
        RETURN (EXTRACT(YEAR FROM CURRENT_DATE) - EXTRACT(YEAR FROM data_produkcji)) + (kilometry / 10000);
    END odwzoruj;
END;
/

SELECT * FROM samochody s ORDER BY VALUE(s);

-- zad 4

CREATE TABLE wlasciciele (
    imie VARCHAR2(100),
    nazwisko VARCHAR2(100),
    auto samochod
);

INSERT INTO wlasciciele VALUES ('JAN', 'KOWALSKI', NEW samochod('FIAT', 'SEICENTO', 30000, DATE '2010-12-02', 19500));
INSERT INTO wlasciciele VALUES ('ADAM', 'NOWAK', NEW samochod('OPEL', 'ASTRA', 34000, DATE '2009-06-01', 33700));

SELECT * FROM wlasciciele;

-- zad 5

DROP TABLE wlasciciele;

-- zad 6

CREATE TYPE wlasciciel AS OBJECT (
    imie VARCHAR2(100),
    nazwisko VARCHAR2(100)
);
/

CREATE TABLE wlasciciele OF wlasciciel;

INSERT INTO wlasciciele VALUES (NEW wlasciciel('JAN', 'KOWALSKI'));
INSERT INTO wlasciciele VALUES (NEW wlasciciel('ADAM', 'NOWAK'));

SELECT * FROM wlasciciele;

-- zad 7

ALTER TYPE samochod ADD ATTRIBUTE (wlasciciel_ref REF wlasciciel) CASCADE;

-- zad 8

DELETE FROM samochody;

-- zad 9

ALTER TABLE samochody ADD SCOPE FOR (wlasciciel_ref) IS wlasciciele;

-- zad 10

INSERT INTO samochody VALUES (
    NEW samochod('FIAT', 'BRAVA', 60000, DATE '1999-11-30', 25000,
    (SELECT REF(w) FROM wlasciciele w WHERE w.nazwisko = 'KOWALSKI'))
);

INSERT INTO samochody VALUES (
    NEW samochod('FORD', 'MONDEO', 80000, DATE '1997-05-10', 45000,
    (SELECT REF(w) FROM wlasciciele w WHERE w.nazwisko = 'NOWAK'))
);

SELECT s.marka, s.model, DEREF(s.wlasciciel_ref) FROM samochody s;

-- zad 11

DECLARE
    TYPE t_przedmioty IS VARRAY(10) OF VARCHAR2(20);
    moje_przedmioty t_przedmioty := t_przedmioty('');
BEGIN
    moje_przedmioty(1) := 'MATEMATYKA';
    moje_przedmioty.EXTEND(9);
    FOR i IN 2..10 LOOP
        moje_przedmioty(i) := 'PRZEDMIOT_' || i;
    END LOOP;

    FOR i IN moje_przedmioty.FIRST()..moje_przedmioty.LAST() LOOP
        DBMS_OUTPUT.PUT_LINE(moje_przedmioty(i));
    END LOOP;

    moje_przedmioty.TRIM(2);
    FOR i IN moje_przedmioty.FIRST()..moje_przedmioty.LAST() LOOP
        DBMS_OUTPUT.PUT_LINE(moje_przedmioty(i));
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('Limit: ' || moje_przedmioty.LIMIT());
    DBMS_OUTPUT.PUT_LINE('Liczba elementow: ' || moje_przedmioty.COUNT());

    moje_przedmioty.EXTEND();
    moje_przedmioty(9) := '9';
    DBMS_OUTPUT.PUT_LINE('Limit: ' || moje_przedmioty.LIMIT());
    DBMS_OUTPUT.PUT_LINE('Liczba elementow: ' || moje_przedmioty.COUNT());

    moje_przedmioty.DELETE();
    DBMS_OUTPUT.PUT_LINE('Limit: ' || moje_przedmioty.LIMIT());
    DBMS_OUTPUT.PUT_LINE('Liczba elementow: ' || moje_przedmioty.COUNT());
END;
/

-- zad 12

DECLARE
    TYPE t_ksiazki IS VARRAY(10) OF VARCHAR2(50);
    moje_ksiazki t_ksiazki := t_ksiazki('Wiedzmin', 'Lalka', 'Solaris');
BEGIN
    moje_ksiazki.EXTEND(2);
    moje_ksiazki(4) := 'Diuna';
    moje_ksiazki(5) := 'Hobbit';

    moje_ksiazki.TRIM(1);

    moje_ksiazki.EXTEND(1);
    moje_ksiazki(5) := 'Pan Tadeusz';

    FOR i IN moje_ksiazki.FIRST()..moje_ksiazki.LAST() LOOP
        DBMS_OUTPUT.PUT_LINE(i || ': ' || moje_ksiazki(i));
    END LOOP;
END;
/

-- zad 13

DECLARE
    TYPE t_wykladowcy IS TABLE OF VARCHAR2(20);
    moi_wykladowcy t_wykladowcy := t_wykladowcy();
BEGIN
    moi_wykladowcy.EXTEND(2);
    moi_wykladowcy(1) := 'MORZY';
    moi_wykladowcy(2) := 'WOJCIECHOWSKI';
    moi_wykladowcy.EXTEND(8);

    FOR i IN 3..10 LOOP
        moi_wykladowcy(i) := 'WYKLADOWCA_' || i;
    END LOOP;

    FOR i IN moi_wykladowcy.FIRST()..moi_wykladowcy.LAST() LOOP
        DBMS_OUTPUT.PUT_LINE(moi_wykladowcy(i));
    END LOOP;

    moi_wykladowcy.TRIM(2);
    FOR i IN moi_wykladowcy.FIRST()..moi_wykladowcy.LAST() LOOP
        DBMS_OUTPUT.PUT_LINE(moi_wykladowcy(i));
    END LOOP;

    moi_wykladowcy.DELETE(5, 7);
    DBMS_OUTPUT.PUT_LINE('Limit: ' || moi_wykladowcy.LIMIT());
    DBMS_OUTPUT.PUT_LINE('Liczba elementow: ' || moi_wykladowcy.COUNT());

    FOR i IN moi_wykladowcy.FIRST()..moi_wykladowcy.LAST() LOOP
        IF moi_wykladowcy.EXISTS(i) THEN
            DBMS_OUTPUT.PUT_LINE(moi_wykladowcy(i));
        END IF;
    END LOOP;

    moi_wykladowcy(5) := 'ZAKRZEWICZ';
    moi_wykladowcy(6) := 'KROLIKOWSKI';
    moi_wykladowcy(7) := 'KOSZLAJDA';

    FOR i IN moi_wykladowcy.FIRST()..moi_wykladowcy.LAST() LOOP
        IF moi_wykladowcy.EXISTS(i) THEN
            DBMS_OUTPUT.PUT_LINE(moi_wykladowcy(i));
        END IF;
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('Limit: ' || moi_wykladowcy.LIMIT());
    DBMS_OUTPUT.PUT_LINE('Liczba elementow: ' || moi_wykladowcy.COUNT());
END;
/

-- zad 14

DECLARE
    TYPE t_miesiace IS TABLE OF VARCHAR2(20);
    miesiace t_miesiace := t_miesiace(
        'Styczen', 'Luty', 'Marzec', 'Kwiecien', 'Maj', 'Czerwiec',
        'Lipiec', 'Sierpien', 'Wrzesien', 'Pazdziernik', 'Listopad', 'Grudzien'
    );
BEGIN
    miesiace.DELETE(2);
    miesiace.DELETE(7, 8);

    FOR i IN miesiace.FIRST()..miesiace.LAST() LOOP
        IF miesiace.EXISTS(i) THEN
            DBMS_OUTPUT.PUT_LINE(i || ': ' || miesiace(i));
        END IF;
    END LOOP;
END;
/

-- zad 15

CREATE TYPE jezyki_obce AS VARRAY(10) OF VARCHAR2(20);
/

CREATE TYPE stypendium AS OBJECT (
    nazwa VARCHAR2(50),
    kraj VARCHAR2(30),
    jezyki jezyki_obce
);
/

CREATE TABLE stypendia OF stypendium;

INSERT INTO stypendia VALUES ('SOKRATES', 'FRANCJA', jezyki_obce('ANGIELSKI', 'FRANCUSKI', 'NIEMIECKI'));
INSERT INTO stypendia VALUES ('ERASMUS', 'NIEMCY', jezyki_obce('ANGIELSKI', 'NIEMIECKI', 'HISZPANSKI'));

SELECT * FROM stypendia;
SELECT s.jezyki FROM stypendia s;

UPDATE stypendia
SET jezyki = jezyki_obce('ANGIELSKI', 'NIEMIECKI', 'HISZPANSKI', 'FRANCUSKI')
WHERE nazwa = 'ERASMUS';

CREATE TYPE lista_egzaminow AS TABLE OF VARCHAR2(20);
/

CREATE TYPE semestr AS OBJECT (
    numer NUMBER,
    egzaminy lista_egzaminow
);
/

CREATE TABLE semestry OF semestr
NESTED TABLE egzaminy STORE AS tab_egzaminy;

INSERT INTO semestry VALUES (semestr(1, lista_egzaminow('MATEMATYKA', 'LOGIKA', 'ALGEBRA')));
INSERT INTO semestry VALUES (semestr(2, lista_egzaminow('BAZY DANYCH', 'SYSTEMY OPERACYJNE')));

SELECT s.numer, e.* FROM semestry s, TABLE(s.egzaminy) e;
SELECT e.* FROM semestry s, TABLE(s.egzaminy) e;
SELECT * FROM TABLE(SELECT s.egzaminy FROM semestry s WHERE numer = 1);

INSERT INTO TABLE(SELECT s.egzaminy FROM semestry s WHERE numer = 2)
VALUES ('METODY NUMERYCZNE');

UPDATE TABLE(SELECT s.egzaminy FROM semestry s WHERE numer = 2) e
SET e.column_value = 'SYSTEMY ROZPROSZONE'
WHERE e.column_value = 'SYSTEMY OPERACYJNE';

DELETE FROM TABLE(SELECT s.egzaminy FROM semestry s WHERE numer = 2) e
WHERE e.column_value = 'BAZY DANYCH';

-- zad 16

CREATE TYPE koszyk_produktow AS TABLE OF VARCHAR2(30);
/

CREATE TABLE zakupy (
    id_zakupu NUMBER PRIMARY KEY,
    data_zakupu DATE,
    koszyk koszyk_produktow
) NESTED TABLE koszyk STORE AS tab_koszyk;

INSERT INTO zakupy VALUES (1, DATE '2026-12-01', koszyk_produktow('CHLEB', 'MASLO', 'MLEKO'));
INSERT INTO zakupy VALUES (2, DATE '2026-12-02', koszyk_produktow('KAWA', 'CUKIER'));
INSERT INTO zakupy VALUES (3, DATE '2026-12-03', koszyk_produktow('CHLEB', 'SER', 'SZYNKA'));

SELECT z.id_zakupu, z.data_zakupu, k.column_value AS produkt
FROM zakupy z, TABLE(z.koszyk) k;

DELETE FROM zakupy z
WHERE 'CHLEB' IN (SELECT column_value FROM TABLE(z.koszyk));

SELECT * FROM zakupy;

-- zad 17

CREATE TYPE instrument AS OBJECT (
    nazwa VARCHAR2(20),
    dzwiek VARCHAR2(20),
    MEMBER FUNCTION graj RETURN VARCHAR2
) NOT FINAL;
/

CREATE TYPE BODY instrument AS
    MEMBER FUNCTION graj RETURN VARCHAR2 IS
    BEGIN
        RETURN dzwiek;
    END;
END;
/

CREATE TYPE instrument_dety UNDER instrument (
    material VARCHAR2(20),
    OVERRIDING MEMBER FUNCTION graj RETURN VARCHAR2,
    MEMBER FUNCTION graj(glosnosc VARCHAR2) RETURN VARCHAR2
);
/

CREATE OR REPLACE TYPE BODY instrument_dety AS
    OVERRIDING MEMBER FUNCTION graj RETURN VARCHAR2 IS
    BEGIN
        RETURN 'dmucham: ' || dzwiek;
    END;

    MEMBER FUNCTION graj(glosnosc VARCHAR2) RETURN VARCHAR2 IS
    BEGIN
        RETURN glosnosc || ':' || dzwiek;
    END;
END;
/

CREATE TYPE instrument_klawiszowy UNDER instrument (
    producent VARCHAR2(20),
    OVERRIDING MEMBER FUNCTION graj RETURN VARCHAR2
);
/

CREATE OR REPLACE TYPE BODY instrument_klawiszowy AS
    OVERRIDING MEMBER FUNCTION graj RETURN VARCHAR2 IS
    BEGIN
        RETURN 'stukam w klawisze: ' || dzwiek;
    END;
END;
/

DECLARE
    tamburyn instrument := instrument('tamburyn', 'brzdek-brzdek');
    trabka instrument_dety := instrument_dety('trabka', 'tra-ta-ta', 'metalowa');
    fortepian instrument_klawiszowy := instrument_klawiszowy('fortepian', 'ping-ping', 'steinway');
BEGIN
    DBMS_OUTPUT.PUT_LINE(tamburyn.graj);
    DBMS_OUTPUT.PUT_LINE(trabka.graj);
    DBMS_OUTPUT.PUT_LINE(trabka.graj('glosno'));
    DBMS_OUTPUT.PUT_LINE(fortepian.graj);
END;
/

-- zad 18

CREATE TYPE istota AS OBJECT (
    nazwa VARCHAR2(20),
    NOT INSTANTIABLE MEMBER FUNCTION poluj(ofiara CHAR) RETURN CHAR
) NOT INSTANTIABLE NOT FINAL;
/

CREATE TYPE lew UNDER istota (
    liczba_nog NUMBER,
    OVERRIDING MEMBER FUNCTION poluj(ofiara CHAR) RETURN CHAR
);
/

CREATE OR REPLACE TYPE BODY lew AS
    OVERRIDING MEMBER FUNCTION poluj(ofiara CHAR) RETURN CHAR IS
    BEGIN
        RETURN 'upolowana ofiara: ' || ofiara;
    END;
END;
/

DECLARE
    KrolLew lew := lew('LEW', 4);
BEGIN
    DBMS_OUTPUT.PUT_LINE(KrolLew.poluj('antylopa'));
END;
/

-- zad 19

DECLARE
    tamburyn instrument;
    cymbalki instrument;
    trabka instrument_dety;
    saksofon instrument_dety;
BEGIN
    tamburyn := instrument('tamburyn', 'brzdek-brzdek');
    cymbalki := instrument_dety('cymbalki', 'ding-ding', 'metalowe');
    trabka := instrument_dety('trabka', 'tra-ta-ta', 'metalowa');

    -- saksofon := instrument('saksofon', 'tra-taaaa');
    -- saksofon := TREAT(instrument('saksofon', 'tra-taaaa') AS instrument_dety);
END;
/

-- zad 20

CREATE TABLE instrumenty OF instrument;

INSERT INTO instrumenty VALUES (instrument('tamburyn', 'brzdek-brzdek'));
INSERT INTO instrumenty VALUES (instrument_dety('trabka', 'tra-ta-ta', 'metalowa'));
INSERT INTO instrumenty VALUES (instrument_klawiszowy('fortepian', 'ping-ping', 'steinway'));

SELECT i.nazwa, i.graj() FROM instrumenty i;