(:zad 26:)
(:
for $k in doc('file:///C:/Users/admin/Documents/studia/sem9/Zaawansowane technologie przetwarzania danych/XPath-XSLT/swiat.xml')/SWIAT/KONTYNENTY/KONTYNENT
return <KRAJ>
  {$k/NAZWA, $k/STOLICA}
</KRAJ>
:)

(:zad 27:)
(:
for $k in doc('file:///C:/Users/admin/Documents/studia/sem9/Zaawansowane technologie przetwarzania danych/XPath-XSLT/swiat.xml')/SWIAT/KRAJE/KRAJ
return <KRAJ>
  {$k/NAZWA, $k/STOLICA}
</KRAJ>
:)

(:zad 28:)
(:
for $k in doc('file:///C:/Users/admin/Documents/studia/sem9/Zaawansowane technologie przetwarzania danych/XPath-XSLT/swiat.xml')/SWIAT/KRAJE/KRAJ[starts-with(NAZWA,"A")]
return <KRAJ>
  {$k/NAZWA, $k/STOLICA}
</KRAJ>
:)

(:zad 29:)
(:
for $k in doc('file:///C:/Users/admin/Documents/studia/sem9/Zaawansowane technologie przetwarzania danych/XPath-XSLT/swiat.xml')/SWIAT/KRAJE/KRAJ[substring(NAZWA,1,1)=substring(STOLICA,1,1)]
return <KRAJ>
  {$k/NAZWA, $k/STOLICA}
</KRAJ>
:)

(:zad 30:)
(:
doc('file:///C:/Users/admin/Documents/studia/sem9/Zaawansowane technologie przetwarzania danych/XPath-XSLT/swiat.xml')//KRAJ
:)

(:zad 31:)
(:
doc('file:///C:/Users/admin/Documents/studia/sem9/Zaawansowane technologie przetwarzania danych/XPath-XSLT/zesp_prac.xml')
:)

(:zad 32:)
(:
doc('file:///C:/Users/admin/Documents/studia/sem9/Zaawansowane technologie przetwarzania danych/XPath-XSLT/zesp_prac.xml')/ZESPOLY/ROW/PRACOWNICY/ROW/NAZWISKO
:)

(:zad 33:)
(:
doc('file:///C:/Users/admin/Documents/studia/sem9/Zaawansowane technologie przetwarzania danych/XPath-XSLT/zesp_prac.xml')/ZESPOLY/ROW[NAZWA='SYSTEMY EKSPERCKIE']/PRACOWNICY/ROW/NAZWISKO
:)

(:zad 34:)
(:
count(doc('file:///C:/Users/admin/Documents/studia/sem9/Zaawansowane technologie przetwarzania danych/XPath-XSLT/zesp_prac.xml')/ZESPOLY/ROW[ID_ZESP=10]/PRACOWNICY/ROW/NAZWISKO)
:)

(:zad 35:)
(:
doc('file:///C:/Users/admin/Documents/studia/sem9/Zaawansowane technologie przetwarzania danych/XPath-XSLT/zesp_prac.xml')/ZESPOLY/ROW/PRACOWNICY/ROW[ID_SZEFA=100]/NAZWISKO
:)

(:zad 36:)
(:
sum(doc('file:///C:/Users/admin/Documents/studia/sem9/Zaawansowane technologie przetwarzania danych/XPath-XSLT/zesp_prac.xml')/ZESPOLY/ROW[ID_ZESP=PRACOWNICY/ROW[NAZWISKO='BRZEZINSKI']/ID_ZESP]/PRACOWNICY/ROW/PLACA_POD)
:)