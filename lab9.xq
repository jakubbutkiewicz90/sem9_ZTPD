(:zad 5:)
(:

doc("db/bib/bib.xml")/bib/book/author/last
:)

(:zad 6:)
(:
for $b in doc("db/bib/bib.xml")/bib/book
for $a in $b/author
for $t in $b/title
return
  <ksiazka>
    {$a}
    {$t}
  </ksiazka>
  :)
  
(:zad 7:)
(:
for $b in doc("db/bib/bib.xml")/bib/book
for $a in $b/author
for $t in $b/title
return
  <ksiazka>
    <autor>{$a/last/text()}{$a/first/text()}</autor>
    <tytul>{$t/text()}</tytul>
  </ksiazka>
  :)
  
(:zad 8:)
(:
for $b in doc("db/bib/bib.xml")/bib/book
for $a in $b/author
for $t in $b/title
return
  <ksiazka>
    <autor>{concat($a/last, " ", $a/first)}</autor>
    <tytul>{$t/text()}</tytul>
  </ksiazka>
  :)
  
(:zad 9:)
(:
<wynik>
{
  for $b in doc("db/bib/bib.xml")/bib/book
  for $a in $b/author
  for $t in $b/title
  return
    <ksiazka>
      <autor>{$a/last || " " || $a/first}</autor>
      <tytul>{$t/text()}</tytul>
    </ksiazka>
}
</wynik>
:)

(:zad 10:)
(:
<imiona>
{
  for $f in doc("db/bib/bib.xml")/bib/book[title = "Data on the Web"]/author/first
  return <imie>{$f/text()}</imie>
}
</imiona>:)

(:zad 11:)
(:
<DataOnTheWeb>
{
  doc("db/bib/bib.xml")/bib/book[title = "Data on the Web"]
}
</DataOnTheWeb>
:)
(:
<DataOnTheWeb>
{
  for $b in doc("db/bib/bib.xml")/bib/book
  where $b/title = "Data on the Web"
  return $b
}
</DataOnTheWeb>
:)

(:zad 12:)
(:<Data>
{
  for $l in doc("db/bib/bib.xml")/bib/book[contains(title, "Data")]/author/last
  return <nazwisko>{$l/text()}</nazwisko>
}
</Data>
:)

(:zad 13:)
(:for $b in doc("db/bib/bib.xml")/bib/book[contains(title, "Data")]
return
  <Data>
    {$b/title}
    {
      for $l in $b/author/last
      return <nazwisko>{$l/text()}</nazwisko>
    }
  </Data>
  :)

(:zad 14:)
(:
for $b in doc("db/bib/bib.xml")/bib/book
where count($b/author) <= 2
return $b/title
:)

(:zad 15:)
(:
for $b in doc("db/bib/bib.xml")/bib/book
return
  <ksiazka>
    {$b/title}
    <autorow>{count($b/author)}</autorow>
  </ksiazka>
  :)
  
(:zad 16:)
(:
let $lata := doc("db/bib/bib.xml")/bib/book/@year
return <przedział>{concat(min($lata)," - ",max($lata))}</przedział>
:)

(:zad 17:)
(:
let $ceny := doc("db/bib/bib.xml")/bib/book/price
return <różnica>{max($ceny) - min($ceny)}</różnica>
:)

(:zad 18:)
(:
let $minCena := min(doc("db/bib/bib.xml")/bib/book/price)
return
  <najtańsze>
  {
    for $b in doc("db/bib/bib.xml")/bib/book[price = $minCena]
    return
      <najtańsza>
        {$b/title}
        {$b/author}
      </najtańsza>
  }
  </najtańsze>
  :)

(:zad 19:)
(:
for $last in distinct-values(doc("db/bib/bib.xml")/bib/book/author/last)
return
  <autor>
    <last>{$last}</last>
    {doc("db/bib/bib.xml")/bib/book[author/last = $last]/title}
  </autor>
:)

(:zad 20:)
(:
<wynik>
{
  for $p in collection("db/shakespeare")/PLAY
  return $p/TITLE
}
</wynik>
:)

(:zad 21:)
(:
for $p in collection("db/shakespeare")/PLAY
where some $l in $p//LINE satisfies contains($l, "or not to be")
return $p/TITLE
:)

(:zad 22:)
(:
<wynik>
{
  for $p in collection("db/shakespeare")/PLAY
  return
    <sztuka tytul="{$p/TITLE}">
      <postaci>{count($p//PERSONA)}</postaci>
      <aktow>{count($p//ACT)}</aktow>
      <scen>{count($p//SCENE)}</scen>
    </sztuka>
}
</wynik>
:)