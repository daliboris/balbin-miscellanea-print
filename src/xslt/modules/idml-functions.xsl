<?xml version="1.0" encoding="UTF-8"?>
<!-- Pomocné funkce: jednotky, identifikátory, geometrie, stránky a rámečky. -->
<xsl:stylesheet version="3.0"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:map="http://www.w3.org/2005/xpath-functions/map"
  xmlns:idc="https://www.daliboris.cz/ns/idml/config"
  xmlns:ict="https://www.daliboris.cz/ns/idml/content"
  xmlns:xidml="https://www.daliboris.cz/ns/xproc/idml"
  xmlns:idf="https://www.daliboris.cz/ns/xslt/idml/functions"
  xmlns:xd="http://www.oxygenxml.com/ns/doc/xsl"
  exclude-result-prefixes="#all">

  <!-- ===== jednotky ===== -->

  <!-- délka s jednotkou → body (zaokrouhleno na 3 desetinná místa) -->
  <xsl:function name="idf:pt" as="xs:decimal">
    <xsl:param name="value" as="xs:string?" />
    <xsl:variable name="v" select="normalize-space($value)" />
    <xsl:variable name="num" select="number(replace($v, '[a-z]+$', ''))" />
    <xsl:variable name="pt" as="xs:double">
      <xsl:choose>
        <xsl:when test="ends-with($v, 'mm')"><xsl:sequence select="$num * 72 div 25.4" /></xsl:when>
        <xsl:when test="ends-with($v, 'cm')"><xsl:sequence select="$num * 72 div 2.54" /></xsl:when>
        <xsl:when test="ends-with($v, 'in')"><xsl:sequence select="$num * 72" /></xsl:when>
        <xsl:when test="$v = ''"><xsl:sequence select="0" /></xsl:when>
        <xsl:otherwise><xsl:sequence select="$num" /></xsl:otherwise>
      </xsl:choose>
    </xsl:variable>
    <xsl:sequence select="xs:decimal(round($pt * 1000)) div 1000" />
  </xsl:function>

  <!-- hodnota atributu IDML: délky s jednotkou převede na body, ostatní ponechá -->
  <xsl:function name="idf:value" as="xs:string">
    <xsl:param name="value" as="xs:string" />
    <xsl:sequence select="if (matches($value, '^-?[0-9]+(\.[0-9]+)?(mm|cm|pt|in)$'))
      then string(idf:pt($value)) else $value" />
  </xsl:function>

  <xsl:function name="idf:n" as="xs:string">
    <xsl:param name="value" as="xs:decimal" />
    <xsl:sequence select="string(round($value, 3))" />
  </xsl:function>

  <!-- ===== identifikátory a názvy částí ===== -->

  <xsl:function name="idf:master-id" as="xs:string">
    <xsl:param name="prefix" as="xs:string" />
    <xsl:sequence select="'uM' || $prefix" />
  </xsl:function>

  <xsl:function name="idf:master-part" as="xs:string">
    <xsl:param name="master" as="element(idc:master)" />
    <xsl:sequence select="'MasterSpreads/MasterSpread_' || idf:master-id($master/@prefix) || '.xml'" />
  </xsl:function>

  <xsl:function name="idf:spread-no" as="xs:integer">
    <xsl:param name="page" as="xs:integer" />
    <xsl:sequence select="if ($page = 1) then 1 else $page idiv 2 + 1" />
  </xsl:function>

  <xsl:function name="idf:spread-part" as="xs:string">
    <xsl:param name="no" as="xs:integer" />
    <xsl:sequence select="'Spreads/Spread_uSp' || $no || '.xml'" />
  </xsl:function>

  <xsl:function name="idf:story-part" as="xs:string">
    <xsl:param name="id" as="xs:string" />
    <xsl:sequence select="'Stories/Story_' || $id || '.xml'" />
  </xsl:function>

  <xsl:function name="idf:section-story-id" as="xs:string">
    <xsl:param name="section-no" as="xs:integer" />
    <xsl:sequence select="'uStSec' || $section-no" />
  </xsl:function>

  <xsl:function name="idf:marg-story-id" as="xs:string">
    <xsl:param name="marg" as="element(ict:marg)" />
    <xsl:sequence select="'uStMarg' || count($marg/preceding::ict:marg) + 1" />
  </xsl:function>

  <xd:doc xml:lang="en"><xd:desc><xd:p>The name of an index topic (also its sort order and the text of the
    placeholder index): every colon replaced by U+2236 RATIO, which looks the same. InDesign 21.6 crashes
    when it opens an IDML whose topic name has two colons, e.g. <xd:i>Jizera (Česko : řeka : dolní
    tok)</xd:i> (see <xd:i>docs/gotchas.md</xd:i>).</xd:p></xd:desc>
    <xd:param name="name">An index title, entry, subentry or sort key.</xd:param>
    <xd:return>The name without colons.</xd:return></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Název tématu rejstříku (také jeho řadicí klíč a text zástupného
    rejstříku): každá dvojtečka nahrazená znakem U+2236 RATIO, který vypadá stejně. InDesign 21.6 spadne
    při otevření IDML, jehož téma má v názvu dvě dvojtečky, např. <xd:i>Jizera (Česko : řeka : dolní
    tok)</xd:i> (viz <xd:i>docs/gotchas.md</xd:i>).</xd:p></xd:desc>
    <xd:param name="name">Název rejstříku, heslo, podheslo nebo řadicí klíč.</xd:param>
    <xd:return>Název bez dvojteček.</xd:return></xd:doc>
  <xsl:function name="idf:topic-name" as="xs:string">
    <xsl:param name="name" as="xs:string?" />
    <xsl:sequence select="translate(string($name), ':', '&#x2236;')" />
  </xsl:function>

  <!-- the path elements are the raw names; idf:topic-name keeps Self in step with Name -->
  <xsl:function name="idf:topic-id" as="xs:string">
    <xsl:param name="path" as="xs:string*" />
    <xsl:sequence select="string-join(('uIndex', $path ! ('Topicn' || idf:topic-name(.))), '')" />
  </xsl:function>

  <!-- ===== geometrie ===== -->

  <!-- vodorovné meze sazby na stránce ve souřadnicích dvojstrany (hřbet = 0) -->
  <xsl:function name="idf:text-x" as="xs:decimal+">
    <xsl:param name="side" as="xs:string" />
    <xsl:param name="TW" as="xs:decimal" />
    <xsl:param name="inside" as="xs:decimal" />
    <xsl:sequence select="if ($side = 'R') then ($inside, $inside + $TW) else (-$inside - $TW, -$inside)" />
  </xsl:function>

  <xd:doc xml:lang="en"><xd:desc><xd:p>Margins of a master: the attributes of its own <xd:i>idc:margins</xd:i>
    (each optional), else the document margins (<xd:i>$M-top</xd:i> …, <xd:i>$gutter</xd:i>).</xd:p></xd:desc>
    <xd:param name="margins">idc:master/idc:margins, or empty.</xd:param>
    <xd:return>Map with the keys top, bottom, inside, outside, gutter (points), width (text width) and
      frame-top, frame-bottom (the text area in spread coordinates).</xd:return></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Okraje vzorové strany: atributy jejího vlastního
    <xd:i>idc:margins</xd:i> (každý nepovinný), jinak okraje dokumentu (<xd:i>$M-top</xd:i> …,
    <xd:i>$gutter</xd:i>).</xd:p></xd:desc>
    <xd:param name="margins">idc:master/idc:margins, nebo prázdné.</xd:param>
    <xd:return>Mapa s klíči top, bottom, inside, outside, gutter (body), width (šířka sazby) a frame-top,
      frame-bottom (sazební obrazec v souřadnicích dvojstrany).</xd:return></xd:doc>
  <xsl:function name="idf:margins" as="map(*)">
    <xsl:param name="margins" as="element(idc:margins)?" />
    <xsl:variable name="top" as="xs:decimal" select="($margins/@top ! idf:pt(.), $M-top)[1]" />
    <xsl:variable name="bottom" as="xs:decimal" select="($margins/@bottom ! idf:pt(.), $M-bottom)[1]" />
    <xsl:variable name="inside" as="xs:decimal" select="($margins/@inside ! idf:pt(.), $M-inside)[1]" />
    <xsl:variable name="outside" as="xs:decimal" select="($margins/@outside ! idf:pt(.), $M-outside)[1]" />
    <xsl:sequence select="map {
      'top' : $top, 'bottom' : $bottom, 'inside' : $inside, 'outside' : $outside,
      'gutter' : ($margins/@gutter ! idf:pt(.), $gutter)[1],
      'width' : $PW - $inside - $outside,
      'frame-top' : -$HY + $top, 'frame-bottom' : $HY - $bottom }" />
  </xsl:function>

  <xd:doc xml:lang="en">
    <xd:desc><xd:p>Horizontal centre of a page item in spread coordinates: the mean of the smallest and
      the largest x of its path anchors, transformed by its <xd:i>ItemTransform</xd:i>
      (<xd:i>a b c d tx ty</xd:i>). Used to tell left-page frames (negative) from right-page ones.</xd:p></xd:desc>
    <xd:param name="item">A page item with <xd:i>Properties/PathGeometry</xd:i>.</xd:param>
    <xd:return>The x coordinate of the centre, 0 when the item has no geometry.</xd:return>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc><xd:p>Vodorovný střed objektu v souřadnicích dvojstrany: průměr nejmenšího a největšího x
      kotevních bodů cesty, transformovaných jeho <xd:i>ItemTransform</xd:i> (<xd:i>a b c d tx ty</xd:i>).
      Slouží k rozlišení rámečků levé (záporné) a pravé strany.</xd:p></xd:desc>
    <xd:param name="item">Objekt s <xd:i>Properties/PathGeometry</xd:i>.</xd:param>
    <xd:return>Souřadnice x středu, 0, nemá-li objekt geometrii.</xd:return>
  </xd:doc>
  <xsl:function name="idf:center-x" as="xs:double">
    <xsl:param name="item" as="element()" />
    <xsl:variable name="m" as="xs:double*"
      select="(tokenize(normalize-space(($item/@ItemTransform, '1 0 0 1 0 0')[1]), ' ') ! number(.))" />
    <xsl:variable name="xs" as="xs:double*" select="
      for $a in $item/Properties/PathGeometry//PathPointType/@Anchor
      return (let $p := tokenize(normalize-space($a), ' ') ! number(.)
              return $m[1] * $p[1] + $m[3] * $p[2] + $m[5])" />
    <xsl:sequence select="if (empty($xs)) then 0 else (min($xs) + max($xs)) div 2" />
  </xsl:function>

  <!-- ===== styles ===== -->

  <xd:doc xml:lang="en">
    <xd:desc><xd:p>Reference (<xd:i>Self</xd:i>) of a style given by its name. When an IDML template is
      used, the style is looked up in its <xd:i>Styles.xml</xd:i> (global <xd:i>$style-defs</xd:i>) by
      <xd:i>Self</xd:i> (also with the group path written as <xd:i>Group:Style</xd:i>), then by
      <xd:i>Name</xd:i>, then as a style of that name in any style group; otherwise, and when nothing is
      found, the reference is built from the name.</xd:p></xd:desc>
    <xd:param name="kind">ParagraphStyle, CharacterStyle or ObjectStyle.</xd:param>
    <xd:param name="name">Name of the style as used in the configuration or content.</xd:param>
    <xd:return>The value for <xd:i>AppliedParagraphStyle</xd:i> etc., e.g. <xd:i>ParagraphStyle/Text</xd:i>.</xd:return>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc><xd:p>Odkaz (<xd:i>Self</xd:i>) na styl podle jeho názvu. Při šabloně IDML se styl hledá v jejím
      <xd:i>Styles.xml</xd:i> (globální <xd:i>$style-defs</xd:i>) podle <xd:i>Self</xd:i> (i s cestou skupiny
      zapsanou jako <xd:i>Skupina:Styl</xd:i>), pak podle <xd:i>Name</xd:i> a nakonec jako styl daného názvu
      v libovolné skupině stylů; jinak a také není-li nalezen, sestaví se odkaz z názvu.</xd:p></xd:desc>
    <xd:param name="kind">ParagraphStyle, CharacterStyle nebo ObjectStyle.</xd:param>
    <xd:param name="name">Název stylu, jak je uveden v konfiguraci nebo obsahu.</xd:param>
    <xd:return>Hodnota pro <xd:i>AppliedParagraphStyle</xd:i> ap., např. <xd:i>ParagraphStyle/Text</xd:i>.</xd:return>
  </xd:doc>
  <xsl:function name="idf:style-ref" as="xs:string">
    <xsl:param name="kind" as="xs:string" />
    <xsl:param name="name" as="xs:string" />
    <xsl:variable name="defs" select="$style-defs[local-name() = $kind]" />
    <xsl:variable name="selfs" select="($kind || '/' || $name, $kind || '/' || replace($name, ':', '%3a'))" />
    <!-- last resort: a style of that name in any style group (Self="ParagraphStyle/Group%3aName") -->
    <xsl:variable name="in-group" select="$defs[replace(substring-after(@Self, $kind || '/'), '^.*%3a', '') = $name]" />
    <xsl:sequence select="string(($defs[@Self = $selfs]/@Self, $defs[@Name = $name]/@Self, $in-group/@Self,
      $kind || '/' || $name)[1])" />
  </xsl:function>

  <!-- ===== marginalia ===== -->

  <xd:doc xml:lang="en">
    <xd:desc><xd:p>The marginalia definition (<xd:i>idc:marginalia</xd:i>) of a marginal note: the one whose
      <xd:i>@id</xd:i> is the note's <xd:i>@marginalia</xd:i>, else the one without <xd:i>@id</xd:i>, else the
      first one.</xd:p></xd:desc>
    <xd:param name="marg">The marginal note.</xd:param>
    <xd:return>The definition, or empty without any.</xd:return>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc><xd:p>Definice marginálií (<xd:i>idc:marginalia</xd:i>) pro marginálii: ta, jejíž
      <xd:i>@id</xd:i> je <xd:i>@marginalia</xd:i> marginálie, jinak ta bez <xd:i>@id</xd:i>, jinak
      první.</xd:p></xd:desc>
    <xd:param name="marg">Marginálie.</xd:param>
    <xd:return>Definice, nebo prázdné, pokud žádná není.</xd:return>
  </xd:doc>
  <xsl:function name="idf:marginalia" as="element(idc:marginalia)?">
    <xsl:param name="marg" as="element(ict:marg)" />
    <xsl:variable name="all" select="$config/idc:marginalia" />
    <xsl:sequence select="($all[@id = $marg/@marginalia], $all[not(@id)], $all)[1]" />
  </xsl:function>

  <xd:doc xml:lang="en"><xd:desc><xd:p>The text of a heading in the table of contents: its text without
    footnotes, marginalia and text in the character styles of <xd:i>idc:toc/idc:exclude/@character-style</xd:i>
    (e.g. a page mark at the start of the heading), whitespace normalized.</xd:p></xd:desc>
    <xd:param name="heading">The heading paragraph.</xd:param></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Text nadpisu v obsahu: jeho text bez poznámek, marginálií a textu ve
    znakových stylech z <xd:i>idc:toc/idc:exclude/@character-style</xd:i> (např. značky strany na začátku
    nadpisu), s normalizovanými bílými znaky.</xd:p></xd:desc>
    <xd:param name="heading">Odstavec nadpisu.</xd:param></xd:doc>
  <xsl:function name="idf:toc-text" as="xs:string">
    <xsl:param name="heading" as="element(ict:p)" />
    <xsl:variable name="excluded" select="$config/idc:toc/idc:exclude/@character-style" />
    <xsl:sequence select="normalize-space(string-join($heading//text()
      [not(ancestor::ict:fn | ancestor::ict:marg | ancestor::ict:c[@style = $excluded])]))" />
  </xsl:function>

  <!-- ===== page estimation ===== -->

  <xd:doc xml:lang="en">
    <xd:desc>
      <xd:p>Estimated number of pages of a section without <xd:i>@pages</xd:i>, from the settings in
        <xd:i>idc:pagination</xd:i> (an <xd:i>idc:override</xd:i> for the section's master wins):</xd:p>
      <xd:ul>
        <xd:li>body text: characters outside footnotes and marginalia, plus <xd:i>@paragraph-chars</xd:i>
          for each paragraph (unfilled last lines, spacing);</xd:li>
        <xd:li>footnotes: their characters times <xd:i>@footnote-weight</xd:i> (smaller type);</xd:li>
        <xd:li>a generated index: for every entry and subentry its name, <xd:i>@paragraph-chars</xd:i>
          and <xd:i>@index-reference-chars</xd:i> for each of its markers (the page numbers; an upper bound,
          as several markers on one page give one number);</xd:li>
        <xd:li>a generated table of contents: its title and, like the placeholder, one entry per heading of
          a style in <xd:i>idc:toc/idc:entry/@source</xd:i> and per index of every generated index section,
          each with its text, <xd:i>@paragraph-chars</xd:i> and <xd:i>@index-reference-chars</xd:i> (the page
          number);</xd:li>
        <xd:li>the sum is divided by <xd:i>@chars-per-page</xd:i>, rounded up, and <xd:i>@reserve</xd:i>
          pages are added; a generated index also gets <xd:i>@index-extra-pages</xd:i> for each
          <xd:i>idc:index</xd:i> (each index starts at the top of a column, the rest of the column
          before stays empty).</xd:li>
      </xd:ul>
    </xd:desc>
    <xd:param name="section">The section.</xd:param>
    <xd:param name="master">Prefix of the master applied to the section.</xd:param>
    <xd:return>At least 1.</xd:return>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc>
      <xd:p>Odhad počtu stran oddílu bez <xd:i>@pages</xd:i> podle nastavení v <xd:i>idc:pagination</xd:i>
        (přednost má <xd:i>idc:override</xd:i> pro vzorovou stranu oddílu):</xd:p>
      <xd:ul>
        <xd:li>hlavní text: znaky mimo poznámky a marginálie a k tomu <xd:i>@paragraph-chars</xd:i>
          za každý odstavec (nedopsané poslední řádky, mezery);</xd:li>
        <xd:li>poznámky: jejich znaky krát <xd:i>@footnote-weight</xd:i> (menší písmo);</xd:li>
        <xd:li>generovaný rejstřík: u každého hesla a podhesla jeho název, <xd:i>@paragraph-chars</xd:i>
          a <xd:i>@index-reference-chars</xd:i> za každou jeho značku (čísla stran; horní odhad, více
          značek na jedné straně dá jedno číslo);</xd:li>
        <xd:li>generovaný obsah: jeho nadpis a stejně jako v zástupném obsahu jedna položka za každý nadpis
          ve stylu z <xd:i>idc:toc/idc:entry/@source</xd:i> a za každý rejstřík každého generovaného oddílu
          rejstříků, každá s textem, <xd:i>@paragraph-chars</xd:i> a <xd:i>@index-reference-chars</xd:i>
          (číslo strany);</xd:li>
        <xd:li>součet se vydělí <xd:i>@chars-per-page</xd:i>, zaokrouhlí nahoru a přičte se
          <xd:i>@reserve</xd:i> stran; generovaný rejstřík navíc dostane <xd:i>@index-extra-pages</xd:i>
          za každý <xd:i>idc:index</xd:i> (každý rejstřík začíná na začátku sloupce, zbytek předchozího
          sloupce zůstane prázdný).</xd:li>
      </xd:ul>
    </xd:desc>
    <xd:param name="section">Oddíl.</xd:param>
    <xd:param name="master">Prefix vzorové strany oddílu.</xd:param>
    <xd:return>Nejméně 1.</xd:return>
  </xd:doc>
  <xsl:function name="idf:estimate-pages" as="xs:integer">
    <xsl:param name="section" as="element(ict:section)" />
    <xsl:param name="master" as="xs:string" />
    <xsl:variable name="pg" select="$config/idc:pagination" />
    <xsl:variable name="ov" select="$pg/idc:override[@master = $master]" />
    <xsl:variable name="cpp" as="xs:double" select="number(($ov/@chars-per-page, $pg/@chars-per-page, 2800)[1])" />
    <xsl:variable name="fw" as="xs:double" select="number(($ov/@footnote-weight, $pg/@footnote-weight, 0.6)[1])" />
    <xsl:variable name="pc" as="xs:double" select="number(($ov/@paragraph-chars, $pg/@paragraph-chars, 40)[1])" />
    <xsl:variable name="reserve" as="xs:integer" select="xs:integer(($ov/@reserve, $pg/@reserve, 0)[1])" />
    <xsl:variable name="rc" as="xs:double" select="number(($ov/@index-reference-chars, $pg/@index-reference-chars, 5)[1])" />
    <xsl:variable name="per-index" as="xs:integer" select="xs:integer(($ov/@index-extra-pages, $pg/@index-extra-pages, 1)[1])" />
    <xsl:variable name="chars" as="xs:double">
      <xsl:choose>
        <xsl:when test="$section/@generate = 'toc'">
          <!-- the entries of xidml:toc-placeholder: the title, one paragraph per heading (its text, the page
            number) and one per index of every generated index section -->
          <xsl:variable name="toc" select="$config/idc:toc" />
          <xsl:variable name="headings" select="$content/ict:section[not(@generate)]/ict:p[@style = $toc/idc:entry/@source]" />
          <xsl:variable name="index-titles" select="$config/idc:indexes/idc:index/@title" />
          <xsl:sequence select="string-length($toc/@title) + $pc
            + sum(for $h in $headings return string-length(idf:toc-text($h)) + $pc + $rc)
            + count($content/ict:section[@generate = 'index'])
              * sum(for $t in $index-titles return string-length($t) + $pc + $rc)" />
        </xsl:when>
        <xsl:when test="$section/@generate = 'index'">
          <!-- one paragraph per entry and subentry: name, page numbers, unfilled last line -->
          <xsl:variable name="entries" as="xs:double*">
            <xsl:for-each-group select="$content//ict:idx" group-by="@index || '|' || @entry">
              <xsl:sequence select="string-length(@entry) + $pc + $rc * count(current-group()[not(@sub)])" />
              <xsl:for-each-group select="current-group()[@sub]" group-by="@sub">
                <xsl:sequence select="string-length(@sub) + $pc + $rc * count(current-group())" />
              </xsl:for-each-group>
            </xsl:for-each-group>
          </xsl:variable>
          <xsl:sequence select="sum($entries)" />
        </xsl:when>
        <xsl:otherwise>
          <!-- text: counted by page groups (idf:page-groups), see below -->
          <xsl:sequence select="0" />
        </xsl:otherwise>
      </xsl:choose>
    </xsl:variable>
    <xsl:variable name="extra" as="xs:integer"
      select="if ($section/@generate = 'index') then $per-index * count($config/idc:indexes/idc:index) else 0" />
    <xsl:variable name="pages" as="xs:integer" select="if ($section/@generate)
      then xs:integer(ceiling($chars div $cpp)) + $extra
      else xs:integer(sum(idf:page-groups($section, $master) ! ?pages))" />
    <xsl:sequence select="max((1, $pages + $reserve))" />
  </xsl:function>

  <xd:doc xml:lang="en"><xd:desc><xd:p>A setting of the page estimation: the attribute of the
    <xd:i>idc:override</xd:i> for the master, else of <xd:i>idc:pagination</xd:i>, else the default.</xd:p></xd:desc>
    <xd:param name="master">Prefix of the master.</xd:param>
    <xd:param name="name">Name of the attribute.</xd:param>
    <xd:param name="default">Default value.</xd:param></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Nastavení odhadu stran: atribut <xd:i>idc:override</xd:i> pro vzorovou
    stranu, jinak <xd:i>idc:pagination</xd:i>, jinak výchozí hodnota.</xd:p></xd:desc>
    <xd:param name="master">Prefix vzorové strany.</xd:param>
    <xd:param name="name">Název atributu.</xd:param>
    <xd:param name="default">Výchozí hodnota.</xd:param></xd:doc>
  <xsl:function name="idf:pagination" as="xs:double">
    <xsl:param name="master" as="xs:string" />
    <xsl:param name="name" as="xs:string" />
    <xsl:param name="default" as="xs:double" />
    <xsl:variable name="pg" select="$config/idc:pagination" />
    <xsl:sequence select="number(($pg/idc:override[@master = $master]/@*[local-name() = $name],
      $pg/@*[local-name() = $name], $default)[1])" />
  </xsl:function>

  <xd:doc xml:lang="en"><xd:desc><xd:p>Whether a paragraph style starts a new page
    (<xd:i>StartParagraph</xd:i> <xd:i>NextPage</xd:i>, <xd:i>NextOddPage</xd:i>, <xd:i>NextEvenPage</xd:i>),
    also through the styles it is based on; looked up in the configuration, then in the IDML
    template.</xd:p></xd:desc>
    <xd:param name="style">Name of the paragraph style.</xd:param></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Zda odstavcový styl začíná novou stranu (<xd:i>StartParagraph</xd:i>
    <xd:i>NextPage</xd:i>, <xd:i>NextOddPage</xd:i>, <xd:i>NextEvenPage</xd:i>), i přes styly, na nichž je
    založen; hledá se v konfiguraci, pak v šabloně IDML.</xd:p></xd:desc>
    <xd:param name="style">Název odstavcového stylu.</xd:param></xd:doc>
  <xsl:function name="idf:starts-page" as="xs:boolean">
    <xsl:param name="style" as="xs:string?" />
    <xsl:variable name="def" select="($config/idc:styles/idc:paragraph[@name = $style],
      $style-defs[self::ParagraphStyle][@Name = $style or @Self = 'ParagraphStyle/' || $style])[1]" />
    <xsl:variable name="based-on" as="xs:string?" select="
      if ($def/@based-on) then string($def/@based-on)
      else $def/Properties/BasedOn[starts-with(., 'ParagraphStyle/')] ! substring-after(., 'ParagraphStyle/')" />
    <xsl:sequence select="
      if (empty($style) or empty($def)) then false()
      else if ($def/@StartParagraph) then $def/@StartParagraph = ('NextPage', 'NextOddPage', 'NextEvenPage')
      else if ($based-on and $based-on ne $style) then idf:starts-page($based-on)
      else false()" />
  </xsl:function>

  <xd:doc xml:lang="en"><xd:desc><xd:p>Page groups of a text section: its paragraphs split before every
    paragraph whose style starts a new page (<xd:i>idf:starts-page</xd:i>, e.g. chapter headings when all
    chapters are one section), each estimated on its own and rounded up, as the empty rest of the page
    before a page break is lost. Per group: body characters outside footnotes and marginalia, plus
    <xd:i>@paragraph-chars</xd:i> per paragraph, plus <xd:i>@footnote-weight</xd:i> times (footnote
    characters + <xd:i>@paragraph-chars</xd:i> per footnote), divided by <xd:i>@chars-per-page</xd:i>.
    Cached in <xd:i>$page-groups</xd:i>.</xd:p></xd:desc>
    <xd:param name="section">The section.</xd:param>
    <xd:param name="master">Prefix of the master applied to the section.</xd:param>
    <xd:return>Per group a map: first (its first paragraph), pages (at least 1).</xd:return></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Úseky stran oddílu s textem: jeho odstavce rozdělené před každým
    odstavcem, jehož styl začíná novou stranu (<xd:i>idf:starts-page</xd:i>, např. nadpisy kapitol, jsou-li
    všechny kapitoly jedním oddílem); každý úsek se odhadne zvlášť a zaokrouhlí nahoru, protože prázdný
    zbytek strany před zalomením se ztratí. Za úsek: znaky textu mimo poznámky a marginálie, k tomu
    <xd:i>@paragraph-chars</xd:i> za odstavec a <xd:i>@footnote-weight</xd:i> krát (znaky poznámek +
    <xd:i>@paragraph-chars</xd:i> za poznámku), děleno <xd:i>@chars-per-page</xd:i>. Uloženo
    v <xd:i>$page-groups</xd:i>.</xd:p></xd:desc>
    <xd:param name="section">Oddíl.</xd:param>
    <xd:param name="master">Prefix vzorové strany oddílu.</xd:param>
    <xd:return>Za každý úsek mapa: first (jeho první odstavec), pages (nejméně 1).</xd:return></xd:doc>
  <xsl:function name="idf:page-groups" as="map(*)*">
    <xsl:param name="section" as="element(ict:section)" />
    <xsl:param name="master" as="xs:string" />
    <xsl:sequence select="if (map:contains($page-groups, generate-id($section)))
      then $page-groups(generate-id($section))
      else idf:compute-page-groups($section, $master)" />
  </xsl:function>

  <xsl:function name="idf:compute-page-groups" as="map(*)*">
    <xsl:param name="section" as="element(ict:section)" />
    <xsl:param name="master" as="xs:string" />
    <xsl:variable name="cpp" select="idf:pagination($master, 'chars-per-page', 2800)" />
    <xsl:variable name="fw" select="idf:pagination($master, 'footnote-weight', 0.6)" />
    <xsl:variable name="pc" select="idf:pagination($master, 'paragraph-chars', 40)" />
    <xsl:for-each-group select="$section/ict:p" group-starting-with="ict:p[idf:starts-page(@style)]">
      <xsl:variable name="body" select="current-group()//text()[not(ancestor::ict:fn or ancestor::ict:marg)]" />
      <xsl:variable name="notes" select="current-group()//ict:fn" />
      <xsl:variable name="chars" select="string-length(normalize-space(string-join($body, '')))
        + $pc * count(current-group())
        + $fw * (string-length(normalize-space(string-join($notes//text(), ' '))) + $pc * count($notes))" />
      <xsl:sequence select="map { 'first' : current-group()[1], 'pages' : max((1, xs:integer(ceiling($chars div $cpp)))) }" />
    </xsl:for-each-group>
  </xsl:function>

  <xd:doc xml:lang="en"><xd:desc><xd:p>Page groups of every text section, by <xd:i>generate-id</xd:i> of the
    section (computed once: the table of contents and the index placeholders ask for them often).</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Úseky stran všech oddílů s textem podle <xd:i>generate-id</xd:i>
    oddílu (počítají se jednou: zástupný obsah a rejstříky se na ně ptají často).</xd:p></xd:desc></xd:doc>
  <xsl:variable name="page-groups" as="map(xs:string, map(*)*)" select="map:merge(
    $content/ict:section[not(@generate)] ! map:entry(generate-id(.),
      idf:compute-page-groups(., string((@master, $master-spreads[1]/@NamePrefix)[1]))))" />

  <xd:doc xml:lang="en"><xd:desc><xd:p>Estimated page of a node within its section (0 = the first page of
    the section): the pages of the page groups before the group of its paragraph.</xd:p></xd:desc>
    <xd:param name="node">A node inside a text section (a paragraph, an index marker …).</xd:param></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Odhadnutá strana uzlu v rámci jeho oddílu (0 = první strana oddílu):
    strany úseků před úsekem jeho odstavce.</xd:p></xd:desc>
    <xd:param name="node">Uzel uvnitř oddílu s textem (odstavec, rejstříková značka …).</xd:param></xd:doc>
  <xsl:function name="idf:page-offset" as="xs:integer">
    <xsl:param name="node" as="node()" />
    <xsl:variable name="section" select="$node/ancestor-or-self::ict:section[1]" />
    <xsl:variable name="groups" select="$page-groups(generate-id($section))" />
    <xsl:variable name="before" select="$groups[?first is $node or ?first &lt;&lt; $node]" />
    <xsl:sequence select="xs:integer(sum(subsequence($before, 1, count($before) - 1) ! ?pages))" />
  </xsl:function>

  <xsl:function name="idf:rect" as="element(Properties)">
    <xsl:param name="x1" as="xs:decimal" />
    <xsl:param name="y1" as="xs:decimal" />
    <xsl:param name="x2" as="xs:decimal" />
    <xsl:param name="y2" as="xs:decimal" />
    <Properties>
      <PathGeometry>
        <GeometryPathType PathOpen="false">
          <PathPointArray>
            <xsl:for-each select="([$x1, $y1], [$x1, $y2], [$x2, $y2], [$x2, $y1])">
              <xsl:variable name="p" select="idf:n(?1) || ' ' || idf:n(?2)" />
              <PathPointType Anchor="{$p}" LeftDirection="{$p}" RightDirection="{$p}" />
            </xsl:for-each>
          </PathPointArray>
        </GeometryPathType>
      </PathGeometry>
    </Properties>
  </xsl:function>

</xsl:stylesheet>
