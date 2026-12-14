<?xml version="1.0" encoding="UTF-8"?>
<!-- Kontrola konzistence konfigurace a obsahu (dokument xidml:input). -->
<sch:schema xmlns:sch="http://purl.oclc.org/dsdl/schematron" queryBinding="xslt2" xml:lang="cs">
  <sch:ns prefix="xidml" uri="https://www.daliboris.cz/ns/xproc/idml" />
  <sch:ns prefix="idc" uri="https://www.daliboris.cz/ns/idml/config" />
  <sch:ns prefix="ict" uri="https://www.daliboris.cz/ns/idml/content" />
  <sch:ns prefix="xs" uri="http://www.w3.org/2001/XMLSchema" />

  <sch:let name="cfg" value="/xidml:input/idc:template" />
  <!-- parts of the IDML template (xidml:read-idml), if the configuration refers to one -->
  <sch:let name="idml" value="/xidml:input/xidml:idml" />
  <sch:let name="idml-styles" value="$idml/xidml:part[@name = 'Resources/Styles.xml']" />
  <!-- styles of the template by Name, by the path in Self (Group:Style) and by the name within a group -->
  <sch:let name="pstyles" value="($cfg/idc:styles/idc:paragraph/@name, '$ID/NormalParagraphStyle',
    $idml-styles//*:ParagraphStyle ! (string(@Name), replace(substring-after(@Self, 'ParagraphStyle/'), '%3a', ':'),
      replace(substring-after(@Self, 'ParagraphStyle/'), '^.*%3a', '')))" />
  <sch:let name="cstyles" value="($cfg/idc:styles/idc:character/@name,
    $idml-styles//*:CharacterStyle ! (string(@Name), replace(substring-after(@Self, 'CharacterStyle/'), '%3a', ':'),
      replace(substring-after(@Self, 'CharacterStyle/'), '^.*%3a', '')))" />
  <sch:let name="mprefixes" value="if ($idml)
    then $idml/xidml:part[starts-with(@name, 'MasterSpreads/')]//*:MasterSpread/@NamePrefix
    else $cfg/idc:masters/idc:master/@prefix" />
  <sch:let name="length" value="'^-?[0-9]+(\.[0-9]+)?(mm|cm|pt|in)?$'" />

  <sch:pattern id="config">
    <sch:rule context="idc:template[@idml]">
      <sch:assert test="$idml">Šablonu IDML „<sch:value-of select="@idml" />“ se nepodařilo načíst.</sch:assert>
      <sch:assert test="not($idml) or exists($mprefixes)">Šablona IDML nemá žádnou vzorovou dvojstranu.</sch:assert>
    </sch:rule>
    <sch:rule context="idc:template">
      <sch:assert test="idc:document/@width and idc:document/@height">Chybí rozměry stránky (idc:document/@width, @height).</sch:assert>
      <sch:assert test="idc:margins/@top and idc:margins/@bottom and idc:margins/@inside and idc:margins/@outside">Chybí okraje (idc:margins).</sch:assert>
      <sch:assert test="idc:masters/idc:master">Není definována žádná vzorová strana.</sch:assert>
    </sch:rule>
    <sch:rule context="idc:pagination/idc:override">
      <sch:assert test="@master = $mprefixes">Odhad stran: neznámá vzorová strana „<sch:value-of select="@master" />“.</sch:assert>
      <sch:extends rule="pagination" />
    </sch:rule>
    <sch:rule context="idc:pagination">
      <sch:assert test="not(@smart-reflow) or @smart-reflow = ('true', 'false')">@smart-reflow musí být true nebo false.</sch:assert>
      <sch:extends rule="pagination" />
    </sch:rule>
    <sch:rule abstract="true" id="pagination">
      <sch:assert test="every $a in @*[local-name() = ('chars-per-page', 'footnote-weight', 'paragraph-chars', 'index-reference-chars')]
        satisfies ($a castable as xs:double and number($a) ge 0)">Hodnoty odhadu stran (<sch:name />) musí být nezáporná čísla.</sch:assert>
      <sch:assert test="not(@reserve) or @reserve castable as xs:integer">Rezerva stran (@reserve) musí být celé číslo.</sch:assert>
      <sch:assert test="not(@index-extra-pages) or (@index-extra-pages castable as xs:integer and xs:integer(@index-extra-pages) ge 0)">Strany navíc za rejstřík (@index-extra-pages) musí být nezáporné celé číslo.</sch:assert>
      <sch:assert test="not(@chars-per-page) or number(@chars-per-page) gt 0">Počet znaků na stranu (@chars-per-page) musí být kladný.</sch:assert>
    </sch:rule>
    <sch:rule context="idc:master">
      <sch:assert test="count(../idc:master[@prefix = current()/@prefix]) = 1">Prefix vzorové strany „<sch:value-of select="@prefix" />“ není jedinečný.</sch:assert>
      <sch:assert test="matches(@prefix, '^[A-Z0-9]{1,4}$')">Prefix vzorové strany má mít 1–4 znaky A–Z, 0–9.</sch:assert>
      <sch:assert test="count(idc:margins) le 1">Vzorová strana „<sch:value-of select="@prefix" />“ smí mít nejvýš jedny vlastní okraje (idc:margins).</sch:assert>
    </sch:rule>
    <!-- process colours (idc:colors/idc:color) and references to colours in styles -->
    <sch:rule context="idc:colors/idc:color">
      <sch:assert test="normalize-space(@name) and not(@name = ('Black', 'Paper', 'Registration', 'None'))">Barva musí mít název (@name) jiný než Black, Paper, Registration, None.</sch:assert>
      <sch:assert test="count(../idc:color[@name = current()/@name]) = 1">Název barvy „<sch:value-of select="@name" />“ není jedinečný.</sch:assert>
      <sch:assert test="every $v in tokenize(normalize-space(@cmyk), ' ') satisfies ($v castable as xs:double and number($v) ge 0 and number($v) le 100)
        and count(tokenize(normalize-space(@cmyk), ' ')) = 4">Barva „<sch:value-of select="@name" />“: @cmyk má být čtveřice čísel 0–100 (C M Y K).</sch:assert>
    </sch:rule>
    <sch:rule context="idc:header">
      <sch:assert test="@style-verso = $pstyles">Neznámý odstavcový styl záhlaví „<sch:value-of select="@style-verso" />“.</sch:assert>
      <sch:assert test="not(@style-recto) or @style-recto = $pstyles">Neznámý odstavcový styl záhlaví „<sch:value-of select="@style-recto" />“.</sch:assert>
    </sch:rule>
    <sch:rule context="idc:folio">
      <sch:assert test="@style = $pstyles">Neznámý odstavcový styl folia „<sch:value-of select="@style" />“.</sch:assert>
    </sch:rule>
    <sch:rule context="idc:footnotes">
      <sch:assert test="@marker-style = $cstyles">Neznámý znakový styl značky poznámky „<sch:value-of select="@marker-style" />“.</sch:assert>
      <sch:assert test="@text-style = $pstyles">Neznámý odstavcový styl poznámky „<sch:value-of select="@text-style" />“.</sch:assert>
      <sch:assert test="not(@number-style) or @number-style = $cstyles">Neznámý znakový styl čísla poznámky „<sch:value-of select="@number-style" />“.</sch:assert>
    </sch:rule>
    <sch:rule context="idc:marginalia">
      <sch:assert test="@paragraph-style = $pstyles">Neznámý odstavcový styl marginálií „<sch:value-of select="@paragraph-style" />“.</sch:assert>
      <sch:assert test="@object-style">Chybí název stylu objektu marginálií (@object-style).</sch:assert>
      <sch:assert test="not(@side) or @side = ('outside', 'inside')">Strana marginálií (@side) musí být outside nebo inside.</sch:assert>
      <sch:assert test="not(@id) or count(../idc:marginalia[@id = current()/@id]) = 1">Identifikátor marginálií „<sch:value-of select="@id" />“ není jedinečný.</sch:assert>
      <sch:assert test="@id or count(../idc:marginalia[not(@id)]) = 1">Marginálie bez @id smí být jen jedny (výchozí).</sch:assert>
      <sch:assert test="count(../idc:marginalia[@object-style = current()/@object-style]) = 1">Styl objektu marginálií „<sch:value-of select="@object-style" />“ je použit vícekrát.</sch:assert>
    </sch:rule>
    <sch:rule context="idc:toc">
      <sch:assert test="@title-style = $pstyles">Neznámý styl nadpisu obsahu „<sch:value-of select="@title-style" />“.</sch:assert>
      <sch:assert test="every $s in (idc:entry/@source, idc:entry/@format) satisfies $s = $pstyles">Položka obsahu odkazuje na neznámý odstavcový styl.</sch:assert>
      <sch:assert test="every $s in idc:exclude/@character-style satisfies $s = $cstyles">Obsah vynechává neznámý znakový styl (idc:exclude/@character-style).</sch:assert>
    </sch:rule>
    <sch:rule context="idc:indexes">
      <sch:assert test="every $s in (@heading-style, @level1-style, @level2-style) satisfies $s = $pstyles">Rejstříky odkazují na neznámý odstavcový styl.</sch:assert>
      <sch:assert test="not(@page-number-style) or @page-number-style = $cstyles">Neznámý znakový styl čísel stran rejstříku „<sch:value-of select="@page-number-style" />“.</sch:assert>
      <sch:assert test="count(idc:index) = count(distinct-values(idc:index/@id))">Identifikátory rejstříků (@id) nejsou jedinečné.</sch:assert>
    </sch:rule>
    <sch:rule context="idc:paragraph">
      <sch:assert test="count(../idc:paragraph[@name = current()/@name]) = 1">Odstavcový styl „<sch:value-of select="@name" />“ je definován vícekrát.</sch:assert>
      <sch:assert test="not(@based-on) or @based-on = $pstyles">Styl „<sch:value-of select="@name" />“: neznámý @based-on „<sch:value-of select="@based-on" />“.</sch:assert>
      <sch:assert test="not(@next) or @next = $pstyles">Styl „<sch:value-of select="@name" />“: neznámý @next „<sch:value-of select="@next" />“.</sch:assert>
    </sch:rule>
    <sch:rule context="idc:character">
      <sch:assert test="count(../idc:character[@name = current()/@name]) = 1">Znakový styl „<sch:value-of select="@name" />“ je definován vícekrát.</sch:assert>
      <sch:assert test="not(@shortcut) or @shortcut = ('i', 'b', 'sc')">Zkratka znakového stylu musí být i, b nebo sc.</sch:assert>
    </sch:rule>
  </sch:pattern>

  <!-- rules for elements that the pattern "config" checks too: a node fires only the first matching rule
    of a pattern (the length rule used to hide the rule of idc:marginalia) -->
  <sch:pattern id="config-values">
    <sch:rule context="idc:document | idc:margins | idc:marginalia | idc:baseline-grid">
      <sch:assert test="every $a in @*[local-name() = ('width', 'height', 'bleed', 'top', 'bottom', 'inside', 'outside', 'gutter', 'gap', 'first-baseline', 'start', 'increment')]
        satisfies matches($a, $length)">Neplatná délka v prvku <sch:name />.</sch:assert>
    </sch:rule>
    <sch:rule context="idc:styles/*[@FillColor | @StrokeColor]">
      <sch:let name="colors" value="('Color/Black', 'Color/Paper', 'Color/Registration', 'Swatch/None',
        $cfg/idc:colors/idc:color/@name ! ('Color/' || .),
        $idml/xidml:part[@name = 'Resources/Graphic.xml']//(*:Color | *:Swatch | *:Tint)/@Self)" />
      <sch:assert test="every $c in (@FillColor, @StrokeColor) satisfies $c = $colors">Styl „<sch:value-of select="@name" />“ odkazuje na neznámou barvu (<sch:value-of select="string-join((@FillColor, @StrokeColor), ', ')" />).</sch:assert>
    </sch:rule>
  </sch:pattern>

  <sch:pattern id="content">
    <sch:rule context="ict:section">
      <sch:assert test="not(@master) or @master = $mprefixes">Oddíl odkazuje na neznámou vzorovou stranu „<sch:value-of select="@master" />“.</sch:assert>
      <sch:assert test="not(@pages) or (@pages castable as xs:integer and xs:integer(@pages) ge 1)">Počet stran oddílu (@pages) musí být kladné celé číslo.</sch:assert>
      <sch:assert test="not(@generate = 'index') or $cfg/idc:indexes/idc:index">Oddíl s rejstříky vyžaduje idc:indexes v konfiguraci.</sch:assert>
      <sch:assert test="not(@generate = 'toc') or $cfg/idc:toc">Oddíl s obsahem vyžaduje idc:toc v konfiguraci.</sch:assert>
    </sch:rule>
    <sch:rule context="ict:p">
      <sch:assert test="not(@style) or @style = $pstyles">Neznámý odstavcový styl „<sch:value-of select="@style" />“.</sch:assert>
    </sch:rule>
    <sch:rule context="ict:c">
      <sch:assert test="@style = $cstyles">Neznámý znakový styl „<sch:value-of select="@style" />“.</sch:assert>
    </sch:rule>
    <sch:rule context="ict:i | ict:b | ict:sc">
      <sch:assert test="$cfg/idc:styles/idc:character[@shortcut = local-name(current())]">Pro prvek <sch:name /> není v konfiguraci znakový styl se zkratkou „<sch:value-of select="local-name()" />“.</sch:assert>
    </sch:rule>
    <sch:rule context="ict:idx">
      <sch:assert test="@index = $cfg/idc:indexes/idc:index/@id">Neznámý rejstřík „<sch:value-of select="@index" />“.</sch:assert>
      <sch:assert test="normalize-space(@entry) ne ''">Rejstříková značka nemá heslo (@entry).</sch:assert>
    </sch:rule>
    <sch:rule context="ict:fn">
      <sch:assert test="not(ancestor::ict:fn or ancestor::ict:marg)">Poznámka nesmí být uvnitř poznámky ani marginálie.</sch:assert>
      <sch:assert test="$cfg/idc:footnotes or $idml">Poznámky vyžadují idc:footnotes v konfiguraci nebo šablonu IDML.</sch:assert>
      <sch:assert test="not(ict:p) or empty((text()[normalize-space()], *[not(self::ict:p)]))">Poznámka obsahuje buď jen odstavce ict:p, nebo jen řádkové prvky.</sch:assert>
    </sch:rule>
    <sch:rule context="ict:marg">
      <sch:assert test="not(ancestor::ict:fn or ancestor::ict:marg)">Marginálie nesmí být uvnitř poznámky ani marginálie.</sch:assert>
      <sch:assert test="$cfg/idc:marginalia">Marginálie vyžadují idc:marginalia v konfiguraci.</sch:assert>
      <sch:assert test="not(@style) or @style = $pstyles">Neznámý odstavcový styl marginálie „<sch:value-of select="@style" />“.</sch:assert>
      <sch:assert test="not(@marginalia) or @marginalia = $cfg/idc:marginalia/@id">Neznámé marginálie „<sch:value-of select="@marginalia" />“ (idc:marginalia/@id).</sch:assert>
    </sch:rule>
  </sch:pattern>
</sch:schema>
