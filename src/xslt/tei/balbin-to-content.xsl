<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="3.0"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:tei="http://www.tei-c.org/ns/1.0"
  xmlns:ict="https://www.daliboris.cz/ns/idml/content"
  xmlns:b2c="https://www.daliboris.cz/ns/xslt/idml/balbin-to-content"
  xmlns:xd="http://www.oxygenxml.com/ns/doc/xsl"
  exclude-result-prefixes="#all">

  <xd:doc scope="stylesheet" xml:lang="en">
    <xd:desc>
      <xd:p>TEI of Balbín's <xd:i>Miscellanea</xd:i> (Czech translation) → content for the IDML generator
        (<xd:i>ict:content</xd:i>). The style names match <xd:i>config/balbin-B5.xml</xd:i>.</xd:p>
      <xd:ul>
        <xd:li><xd:i>text/body/div</xd:i> → <xd:i>ict:section</xd:i> (one per chapter, see
          <xd:i>$chapter-start</xd:i>), without <xd:i>@pages</xd:i>: the generator estimates them;</xd:li>
        <xd:li><xd:i>head</xd:i> → paragraph <xd:i>Kapitola</xd:i>; <xd:i>p</xd:i> → <xd:i>Text</xd:i>
          (<xd:i>Text – první odstavec</xd:i> after a heading, <xd:i>Text – citát</xd:i> without
          <xd:i>@rendition</xd:i>, i.e. not justified: quotations and verses);</xd:li>
        <xd:li><xd:i>note[@place='margin']</xd:i> → marginal note <xd:i>ict:marg</xd:i>; other
          <xd:i>note</xd:i> → footnote <xd:i>ict:fn</xd:i> (several <xd:i>p</xd:i> → several
          paragraphs); <xd:i>app/note</xd:i> (comments of the working translation) only with
          <xd:i>$comments</xd:i>;</xd:li>
        <xd:li><xd:i>persName[@type='person']</xd:i>, <xd:i>persName[@type='noble']</xd:i>,
          <xd:i>placeName</xd:i>, <xd:i>orgName</xd:i> → index markers <xd:i>ict:idx</xd:i> in the
          indexes <xd:i>osoby</xd:i>, <xd:i>rody</xd:i>, <xd:i>mista</xd:i>, <xd:i>instituce</xd:i>; the
          entry shown is the name with <xd:i>@type='header'</xd:i> of the entity in <xd:i>standOff</xd:i> the
          name refers to by <xd:i>@ref</xd:i> or <xd:i>@key</xd:i>, sorted by its name with
          <xd:i>@type='sort'</xd:i> (see <xd:i>b2c:standoff-name</xd:i>); each falls back to the name with
          <xd:i>@type='main'</xd:i>, else the text of the name (inflected forms then make separate
          entries); with <xd:i>$index-marks</xd:i> a symbol of the index follows the name;</xd:li>
        <xd:li><xd:i>hi</xd:i>: <xd:i>italic</xd:i>, <xd:i>bold</xd:i>, <xd:i>smallcaps</xd:i> → shortcuts
          <xd:i>ict:i</xd:i>, <xd:i>ict:b</xd:i>, <xd:i>ict:sc</xd:i>; colours of the working translation only
          with <xd:i>$highlights</xd:i>; <xd:i>pb</xd:i> → page number of the 1687 print in a marginal
          frame (<xd:i>$page-breaks</xd:i>), not in the text; <xd:i>lb</xd:i> → line break.</xd:li>
      </xd:ul>
      <xd:p>Whitespace: text nodes consisting only of whitespace outside <xd:i>xml:space="preserve"</xd:i>
        are indentation and are dropped; significant spaces are inside <xd:i>seg xml:space="preserve"</xd:i>.</xd:p>
    </xd:desc>
  </xd:doc>
  <xd:doc scope="stylesheet" xml:lang="cs">
    <xd:desc>
      <xd:p>TEI Balbínových <xd:i>Miscellaneí</xd:i> (český překlad) → obsah pro generátor IDML
        (<xd:i>ict:content</xd:i>). Názvy stylů odpovídají <xd:i>config/balbin-B5.xml</xd:i>.</xd:p>
      <xd:ul>
        <xd:li><xd:i>text/body/div</xd:i> → <xd:i>ict:section</xd:i> (jeden na kapitolu, viz
          <xd:i>$chapter-start</xd:i>), bez <xd:i>@pages</xd:i>: počet stran odhadne generátor;</xd:li>
        <xd:li><xd:i>head</xd:i> → odstavec <xd:i>Kapitola</xd:i>; <xd:i>p</xd:i> → <xd:i>Text</xd:i>
          (<xd:i>Text – první odstavec</xd:i> po nadpisu, <xd:i>Text – citát</xd:i> bez
          <xd:i>@rendition</xd:i>, tj. nezarovnaný do bloku: citáty a verše);</xd:li>
        <xd:li><xd:i>note[@place='margin']</xd:i> → marginálie <xd:i>ict:marg</xd:i>; ostatní
          <xd:i>note</xd:i> → poznámka pod čarou <xd:i>ict:fn</xd:i> (více <xd:i>p</xd:i> → více odstavců);
          <xd:i>app/note</xd:i> (komentáře pracovního překladu) jen s <xd:i>$comments</xd:i>;</xd:li>
        <xd:li><xd:i>persName[@type='person']</xd:i>, <xd:i>persName[@type='noble']</xd:i>,
          <xd:i>placeName</xd:i>, <xd:i>orgName</xd:i> → rejstříkové značky <xd:i>ict:idx</xd:i> v rejstřících
          <xd:i>osoby</xd:i>, <xd:i>rody</xd:i>, <xd:i>mista</xd:i>, <xd:i>instituce</xd:i>; zobrazeným heslem
          je jméno s <xd:i>@type='header'</xd:i> entity v <xd:i>standOff</xd:i>, na kterou jméno odkazuje přes
          <xd:i>@ref</xd:i> nebo <xd:i>@key</xd:i>, řazené podle jejího jména s <xd:i>@type='sort'</xd:i>
          (viz <xd:i>b2c:standoff-name</xd:i>); chybí-li, použije se jméno s <xd:i>@type='main'</xd:i>, jinak
          text jména (skloňované tvary pak tvoří samostatná hesla);
          s <xd:i>$index-marks</xd:i> následuje za jménem symbol rejstříku;</xd:li>
        <xd:li><xd:i>hi</xd:i>: <xd:i>italic</xd:i>, <xd:i>bold</xd:i>, <xd:i>smallcaps</xd:i> → zkratky
          <xd:i>ict:i</xd:i>, <xd:i>ict:b</xd:i>, <xd:i>ict:sc</xd:i>; barvy pracovního překladu jen
          s <xd:i>$highlights</xd:i>; <xd:i>pb</xd:i> → číslo strany tisku z roku 1687 v rámečku na okraji
          (<xd:i>$page-breaks</xd:i>), ne v textu; <xd:i>lb</xd:i> → zalomení řádku.</xd:li>
      </xd:ul>
      <xd:p>Mezery: textové uzly jen z bílých znaků mimo <xd:i>xml:space="preserve"</xd:i> jsou odsazení
        a vynechávají se; významné mezery jsou uvnitř <xd:i>seg xml:space="preserve"</xd:i>.</xd:p>
    </xd:desc>
  </xd:doc>

  <xsl:output method="xml" encoding="UTF-8" indent="no" />

  <!-- ===== parameters ===== -->

  <xd:doc xml:lang="en"><xd:desc><xd:p>Where chapters start: <xd:i>continue</xd:i> (default: all chapters in
    one section, i.e. one story; the heading style starts a new page, so a chapter that does not fit its
    estimated pages pushes the following text on instead of being cut off), <xd:i>any</xd:i> (a section and
    story per chapter, starting on a new page), <xd:i>recto</xd:i> (likewise, on a new right-hand
    page).</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Kde začínají kapitoly: <xd:i>continue</xd:i> (výchozí: všechny kapitoly
    v jednom oddílu, tj. jednom příběhu; novou stranu začíná styl nadpisu, takže kapitola, která se do
    odhadnutých stran nevejde, posune další text, místo aby byla oříznutá), <xd:i>any</xd:i> (oddíl
    a příběh pro každou kapitolu, začíná na nové straně), <xd:i>recto</xd:i> (totéž na nové pravé
    straně).</xd:p></xd:desc></xd:doc>
  <xsl:param name="chapter-start" as="xs:string" select="'continue'" />

  <xd:doc xml:lang="en"><xd:desc><xd:p>Add a table of contents section at the beginning.</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Přidat na začátek oddíl s obsahem.</xd:p></xd:desc></xd:doc>
  <xsl:param name="toc" as="xs:boolean" select="true()" />

  <xd:doc xml:lang="en"><xd:desc><xd:p>Create index markers for names and add an index section at the end.</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Vytvořit rejstříkové značky jmen a přidat na konec oddíl s rejstříky.</xd:p></xd:desc></xd:doc>
  <xsl:param name="indexes" as="xs:boolean" select="true()" />

  <xd:doc xml:lang="en"><xd:desc><xd:p>Put a small symbol of the index next to every name that has an
    index marker (character style <xd:i>Rejstříková značka</xd:i>: superscript, 50 % grey), so that the
    reader sees which names are in which index. Needs <xd:i>$indexes</xd:i>; the position is
    <xd:i>$index-mark-position</xd:i>.</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Ke každému jménu s rejstříkovou značkou vložit drobný symbol rejstříku
    (znakový styl <xd:i>Rejstříková značka</xd:i>: horní index, šedá 50 %), aby čtenář viděl, která jména
    jsou ve kterém rejstříku. Vyžaduje <xd:i>$indexes</xd:i>; umístění určuje
    <xd:i>$index-mark-position</xd:i>.</xd:p></xd:desc></xd:doc>
  <xsl:param name="index-marks" as="xs:boolean" select="false()" />

  <xd:doc xml:lang="en"><xd:desc><xd:p>Where the symbol of <xd:i>$index-marks</xd:i> goes: <xd:i>after</xd:i>
    the last word of the name (default) or <xd:i>before</xd:i> its first word. Whitespace at the end or
    the start of the name stays outside, so the symbol always touches the name.</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Kam se vloží symbol z <xd:i>$index-marks</xd:i>: <xd:i>after</xd:i>
    za poslední slovo jména (výchozí), nebo <xd:i>before</xd:i> před jeho první slovo. Bílé znaky na konci
    nebo na začátku jména zůstanou vně, takže symbol vždy přiléhá ke jménu.</xd:p></xd:desc></xd:doc>
  <xsl:param name="index-mark-position" as="xs:string" select="'after'" />

  <xd:doc xml:lang="en"><xd:desc><xd:p>Symbols of the indexes for <xd:i>$index-marks</xd:i>, by index id:
    persons ○, noble families □, places △, institutions ◇ (all in Libertinus Serif).</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Symboly rejstříků pro <xd:i>$index-marks</xd:i> podle identifikátoru
    rejstříku: osoby ○, šlechtické rody □, místa △, instituce ◇ (všechny jsou v Libertinus Serif).</xd:p></xd:desc></xd:doc>
  <xsl:param name="index-mark-symbols" as="map(xs:string, xs:string)"
    select="map { 'osoby' : '&#x25CB;', 'rody' : '&#x25A1;', 'mista' : '&#x25B3;', 'instituce' : '&#x25C7;' }" />

  <xd:doc xml:lang="en"><xd:desc><xd:p>Mark the page breaks of the 1687 print: the number
    <xd:i>[n]</xd:i> in a marginal frame of <xd:i>$page-break-marginalia</xd:i> (paragraph style
    <xd:i>Marginálie – strana předlohy</xd:i>), anchored where the page breaks, and
    <xd:i>$line-break-mark</xd:i> in the text; inside a note, where no frame can be anchored, as
    <xd:i>[n]</xd:i> in the character style <xd:i>Strana předlohy</xd:i>.</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Vyznačit konce stran tisku z roku 1687: číslo <xd:i>[n]</xd:i>
    v rámečku marginálií <xd:i>$page-break-marginalia</xd:i> (odstavcový styl
    <xd:i>Marginálie – strana předlohy</xd:i>) ukotveném v místě konce strany a <xd:i>$line-break-mark</xd:i>
    v textu; uvnitř poznámky, kde rámeček ukotvit nelze, jako <xd:i>[n]</xd:i> ve znakovém stylu
    <xd:i>Strana předlohy</xd:i>.</xd:p></xd:desc></xd:doc>
  <xsl:param name="page-breaks" as="xs:boolean" select="true()" />

  <xd:doc xml:lang="en"><xd:desc><xd:p>Marginalia (<xd:i>idc:marginalia/@id</xd:i> in the configuration) of
    the page numbers of <xd:i>$page-breaks</xd:i>: <xd:i>strany</xd:i> = the inside margin.</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Marginálie (<xd:i>idc:marginalia/@id</xd:i> v konfiguraci) pro čísla
    stran z <xd:i>$page-breaks</xd:i>: <xd:i>strany</xd:i> = vnitřní okraj.</xd:p></xd:desc></xd:doc>
  <xsl:param name="page-break-marginalia" as="xs:string" select="'strany'" />

  <xd:doc xml:lang="en"><xd:desc><xd:p>Keep the colour highlights of the working translation
    (<xd:i>hi/@rendition</xd:i> other than italic, bold, smallcaps) in the character style
    <xd:i>Ke kontrole</xd:i> (for proofs).</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Zachovat barevná zvýraznění pracovního překladu
    (<xd:i>hi/@rendition</xd:i> jiné než italic, bold, smallcaps) ve znakovém stylu <xd:i>Ke kontrole</xd:i>
    (pro korektury).</xd:p></xd:desc></xd:doc>
  <xsl:param name="highlights" as="xs:boolean" select="false()" />

  <xd:doc xml:lang="en"><xd:desc><xd:p>Keep the comments of the working translation (<xd:i>app/note</xd:i>)
    as footnotes starting with <xd:i>Komentář:</xd:i> in the style <xd:i>Ke kontrole</xd:i> (for proofs).</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Zachovat komentáře pracovního překladu (<xd:i>app/note</xd:i>) jako
    poznámky pod čarou začínající <xd:i>Komentář:</xd:i> ve stylu <xd:i>Ke kontrole</xd:i> (pro korektury).</xd:p></xd:desc></xd:doc>
  <xsl:param name="comments" as="xs:boolean" select="false()" />

  <xd:doc xml:lang="en"><xd:desc><xd:p>Master prefixes of the text, table of contents and index sections.</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Prefixy vzorových stran oddílů s textem, obsahem a rejstříky.</xd:p></xd:desc></xd:doc>
  <xsl:param name="text-master" as="xs:string" select="'T'" />
  <xsl:param name="toc-master" as="xs:string" select="'O'" />
  <xsl:param name="index-master" as="xs:string" select="'R'" />

  <xd:doc xml:lang="en"><xd:desc><xd:p>Mark of a page break of the 1687 print in the text (character style
    <xd:i>Značka strany předlohy</xd:i>), with a space on both sides; empty = no mark.</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Značka konce strany tisku z roku 1687 v textu (znakový styl
    <xd:i>Značka strany předlohy</xd:i>), s mezerou z obou stran; prázdná = bez značky.</xd:p></xd:desc></xd:doc>
  <xsl:param name="line-break-mark" as="xs:string" select="'‖'" />

  <!-- ===== document ===== -->

  <xsl:template match="/">
    <xsl:if test="not($index-mark-position = ('after', 'before'))">
      <xsl:message terminate="yes" error-code="b2c:index-mark-position">Parameter index-mark-position must be 'after' or 'before', not '<xsl:value-of select="$index-mark-position" />'.</xsl:message>
    </xsl:if>
    <ict:content>
      <xsl:if test="$toc">
        <ict:section master="{$toc-master}" generate="toc" />
      </xsl:if>
      <xsl:variable name="chapters" select="tei:TEI/tei:text/tei:body/tei:div" />
      <xsl:choose>
        <xsl:when test="$chapter-start = 'continue'">
          <ict:section master="{$text-master}">
            <xsl:apply-templates select="$chapters/*" mode="b2c:block" />
          </ict:section>
        </xsl:when>
        <xsl:otherwise>
          <xsl:for-each select="$chapters">
            <ict:section master="{$text-master}" start="{if ($chapter-start = 'recto') then 'recto' else 'any'}">
              <xsl:apply-templates select="*" mode="b2c:block" />
            </ict:section>
          </xsl:for-each>
        </xsl:otherwise>
      </xsl:choose>
      <xsl:if test="$indexes">
        <ict:section master="{$index-master}" generate="index" />
      </xsl:if>
    </ict:content>
  </xsl:template>

  <!-- ===== blocks ===== -->

  <xsl:template match="tei:div" mode="b2c:block">
    <xsl:apply-templates select="*" mode="#current" />
  </xsl:template>

  <xd:doc xml:lang="en"><xd:desc><xd:p>A heading: of a chapter (<xd:i>body/div</xd:i>) in the style
    <xd:i>Kapitola</xd:i> (starts a new page), of a nested division in <xd:i>Podkapitola</xd:i> (runs on in
    the text).</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Nadpis: kapitoly (<xd:i>body/div</xd:i>) ve stylu <xd:i>Kapitola</xd:i>
    (začíná novou stranu), vnořeného oddílu v <xd:i>Podkapitola</xd:i> (plyne v textu).</xd:p></xd:desc></xd:doc>
  <xsl:template match="tei:head" mode="b2c:block">
    <ict:p style="{if (parent::tei:div/parent::tei:body) then 'Kapitola' else 'Podkapitola'}"><xsl:apply-templates mode="b2c:inline" /></ict:p>
  </xsl:template>

  <xd:doc xml:lang="en"><xd:desc><xd:p>A paragraph: not justified (no <xd:i>@rendition</xd:i>) means a
    quotation or verse; the first paragraph after a heading has no indent.</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Odstavec: nezarovnaný do bloku (bez <xd:i>@rendition</xd:i>) je citát
    nebo verš; první odstavec po nadpisu je bez odsazení.</xd:p></xd:desc></xd:doc>
 <!-- TODO:  Text – citát -->
  <xsl:template match="tei:p" mode="b2c:block">
    <xsl:variable name="style" select="
      if (not(@rendition)) then 'Text'
      else if (preceding-sibling::*[1][self::tei:head] or empty(preceding-sibling::tei:p)) then 'Text – první odstavec'
      else 'Text'" />
    <ict:p style="{$style}"><xsl:apply-templates mode="b2c:inline" /></ict:p>
  </xsl:template>

  <!-- other block elements: their content -->
  <xsl:template match="tei:*" mode="b2c:block">
    <xsl:apply-templates select="*" mode="#current" />
  </xsl:template>

  <!-- ===== inline content ===== -->

  <xd:doc xml:lang="en"><xd:desc><xd:p>Whitespace-only text outside <xd:i>xml:space="preserve"</xd:i> is
    indentation of the TEI file.</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Text jen z bílých znaků mimo <xd:i>xml:space="preserve"</xd:i> je
    odsazení souboru TEI.</xd:p></xd:desc></xd:doc>
  <xsl:template match="text()[not(normalize-space())][not(ancestor::*[@xml:space][1]/@xml:space = 'preserve')]"
    mode="b2c:inline" />

  <xd:doc xml:lang="en"><xd:desc><xd:p>Text. Leading whitespace right after a page break is dropped: when
    the break leaves a mark in the text, the break writes the space after it itself; when it leaves none,
    only if the text before already ends with whitespace or the break starts the paragraph, so that the
    spaces do not double.</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Text. Bílé znaky na začátku hned za koncem strany se vynechají: pokud
    konec strany zanechá v textu značku, mezeru za ní zapíše sám; pokud žádnou, jen když text před ním už
    bílým znakem končí nebo konec strany začíná odstavec, aby se mezery nezdvojily.</xd:p></xd:desc></xd:doc>
  <xsl:template match="text()" mode="b2c:inline">
    <!-- the nearest preceding node that is output (indentation is dropped) -->
    <xsl:variable name="prev" select="preceding::node()[not(self::text()[not(normalize-space())]
      [not(ancestor::*[@xml:space][1]/@xml:space = 'preserve')])][1]" />
    <xsl:choose>
      <xsl:when test="$prev/self::tei:pb and matches(., '^\s') and (b2c:pb-mark($prev) or b2c:space-before($prev))">
        <xsl:value-of select="replace(., '^\s+', '')" />
      </xsl:when>
      <xsl:otherwise><xsl:value-of select="." /></xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <xd:doc xml:lang="en"><xd:desc><xd:p>Whether the text of the block before a page break ends with whitespace
    or there is none (the break starts the block).</xd:p></xd:desc>
    <xd:param name="pb">The page break.</xd:param></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Zda text bloku před koncem strany končí bílým znakem, nebo žádný není
    (konec strany začíná blok).</xd:p></xd:desc>
    <xd:param name="pb">Konec strany.</xd:param></xd:doc>
  <xsl:function name="b2c:space-before" as="xs:boolean">
    <xsl:param name="pb" as="element(tei:pb)" />
    <xsl:variable name="block" select="$pb/ancestor::*[self::tei:p or self::tei:head or self::tei:note][1]" />
    <xsl:variable name="before" select="string(($pb/preceding::text()[normalize-space()]
      [ancestor::*[self::tei:p or self::tei:head or self::tei:note][1] is $block])[last()])" />
    <xsl:sequence select="not($before) or matches($before, '\s$')" />
  </xsl:function>

  <xd:doc xml:lang="en"><xd:desc><xd:p>The text a page break leaves in the text: <xd:i>[n]</xd:i> inside a
    note, else <xd:i>$line-break-mark</xd:i>; empty without <xd:i>$page-breaks</xd:i> or
    <xd:i>@n</xd:i>.</xd:p></xd:desc>
    <xd:param name="pb">The page break.</xd:param></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Text, který konec strany zanechá v textu: uvnitř poznámky
    <xd:i>[n]</xd:i>, jinak <xd:i>$line-break-mark</xd:i>; bez <xd:i>$page-breaks</xd:i> nebo
    <xd:i>@n</xd:i> prázdný.</xd:p></xd:desc>
    <xd:param name="pb">Konec strany.</xd:param></xd:doc>
  <xsl:function name="b2c:pb-mark" as="xs:string">
    <xsl:param name="pb" as="element(tei:pb)" />
    <xsl:sequence select="if (not($page-breaks and $pb/@n)) then ''
      else if ($pb/ancestor::tei:note) then '[' || $pb/@n || ']'
      else $line-break-mark" />
  </xsl:function>

  <xsl:template match="tei:hi" mode="b2c:inline">
    <xsl:variable name="tokens" select="tokenize(@rendition)" />
    <xsl:variable name="shortcut" select="($tokens[. = ('italic', 'bold', 'smallcaps')])[1]" />
    <xsl:variable name="inner">
      <xsl:choose>
        <xsl:when test="$shortcut = 'italic'"><ict:i><xsl:apply-templates mode="#current" /></ict:i></xsl:when>
        <xsl:when test="$shortcut = 'bold'"><ict:b><xsl:apply-templates mode="#current" /></ict:b></xsl:when>
        <xsl:when test="$shortcut = 'smallcaps'"><ict:sc><xsl:apply-templates mode="#current" /></ict:sc></xsl:when>
        <xsl:otherwise><xsl:apply-templates mode="#current" /></xsl:otherwise>
      </xsl:choose>
    </xsl:variable>
    <xsl:choose>
      <xsl:when test="$highlights and $tokens[not(. = ('italic', 'bold', 'smallcaps'))]">
        <ict:c style="Ke kontrole"><xsl:sequence select="$inner" /></ict:c>
      </xsl:when>
      <xsl:otherwise><xsl:sequence select="$inner" /></xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <xd:doc xml:lang="en"><xd:desc><xd:p>A name: an index marker before its text (italic with
    <xd:i>@rendition="italic"</xd:i>) and, with <xd:i>$index-marks</xd:i>, the symbol of the index after or
    before it (<xd:i>$index-mark-position</xd:i>).</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Jméno: rejstříková značka před jeho textem (kurzívou při
    <xd:i>@rendition="italic"</xd:i>) a s <xd:i>$index-marks</xd:i> symbol rejstříku za ním nebo před ním
    (<xd:i>$index-mark-position</xd:i>).</xd:p></xd:desc></xd:doc>
  <xsl:template match="tei:persName | tei:placeName | tei:orgName" mode="b2c:inline">
    <xsl:variable name="entry" select="normalize-space(string-join(.//text()[not(ancestor::tei:note)]))" />
    <xsl:if test="$indexes and $entry">
      <!-- shown: header form, sorted by: sort form; both fall back to the main form, then the text -->
      <xsl:variable name="label" select="(b2c:standoff-name(., ('header', 'main')), $entry)[1]" />
      <xsl:variable name="sort-as" select="(b2c:standoff-name(., ('sort', 'main')), $entry)[1]" />
      <ict:idx index="{b2c:index(.)}" entry="{$label}">
        <xsl:if test="$sort-as ne $label"><xsl:attribute name="sort-as" select="$sort-as" /></xsl:if>
      </ict:idx>
    </xsl:if>
    <xsl:variable name="content">
      <xsl:choose>
        <xsl:when test="tokenize(@rendition) = 'italic'"><ict:i><xsl:apply-templates mode="#current" /></ict:i></xsl:when>
        <xsl:otherwise><xsl:apply-templates mode="#current" /></xsl:otherwise>
      </xsl:choose>
    </xsl:variable>
    <xsl:choose>
      <xsl:when test="$indexes and $index-marks and $entry">
        <!-- the symbol touches the name: a name may start or end with a space (xml:space="preserve"),
          which then goes outside the symbol -->
        <xsl:variable name="words" select="$content//text()[not(ancestor::ict:fn or ancestor::ict:marg)][normalize-space()]" />
        <xsl:variable name="mark" as="element(ict:c)">
          <ict:c style="Rejstříková značka"><xsl:value-of select="$index-mark-symbols(b2c:index(.))" /></ict:c>
        </xsl:variable>
        <xsl:choose>
          <xsl:when test="$index-mark-position = 'before'">
            <xsl:variable name="first" select="$words[1]" />
            <xsl:value-of select="string-join($content//text()[. &lt;&lt; $first][not(ancestor::ict:fn or ancestor::ict:marg)])
              || (if (matches($first, '^\s')) then replace($first, '^(\s+).*$', '$1', 's') else '')" />
            <xsl:sequence select="$mark" />
            <xsl:apply-templates select="$content/node()" mode="b2c:trim">
              <xsl:with-param name="first" select="$first" tunnel="yes" />
            </xsl:apply-templates>
          </xsl:when>
          <xsl:otherwise>
            <xsl:variable name="last" select="$words[last()]" />
            <xsl:apply-templates select="$content/node()" mode="b2c:trim">
              <xsl:with-param name="last" select="$last" tunnel="yes" />
            </xsl:apply-templates>
            <xsl:sequence select="$mark" />
            <xsl:value-of select="(if (matches($last, '\s$')) then replace($last, '^.*?(\s+)$', '$1', 's') else '')
              || string-join($content//text()[. >> $last][not(ancestor::ict:fn or ancestor::ict:marg)])" />
          </xsl:otherwise>
        </xsl:choose>
      </xsl:when>
      <xsl:otherwise>
        <xsl:sequence select="$content/node()" />
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <xd:doc xml:lang="en"><xd:desc><xd:p>Copy of the content of a name without the whitespace before its first
    word or after its last word, where the index symbol goes; that whitespace is written outside the
    symbol.</xd:p></xd:desc>
    <xd:param name="first">The text node with the first word of the name (symbol before the name), or
      empty.</xd:param>
    <xd:param name="last">The text node with the last word of the name (symbol after the name), or
      empty.</xd:param></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Kopie obsahu jména bez bílých znaků před jeho prvním slovem nebo za
    jeho posledním slovem, kam přijde symbol rejstříku; tyto bílé znaky se zapíší vně symbolu.</xd:p></xd:desc>
    <xd:param name="first">Textový uzel s prvním slovem jména (symbol před jménem), nebo prázdné.</xd:param>
    <xd:param name="last">Textový uzel s posledním slovem jména (symbol za jménem), nebo prázdné.</xd:param></xd:doc>
  <xsl:template match="text()" mode="b2c:trim" priority="1">
    <xsl:param name="first" as="text()?" tunnel="yes" />
    <xsl:param name="last" as="text()?" tunnel="yes" />
    <xsl:variable name="outside" select="ancestor::ict:fn or ancestor::ict:marg" />
    <xsl:choose>
      <xsl:when test=". is $first"><xsl:value-of select="replace(., '^\s+', '')" /></xsl:when>
      <xsl:when test=". is $last"><xsl:value-of select="replace(., '\s+$', '')" /></xsl:when>
      <!-- whitespace before the first or after the last word moves outside the symbol -->
      <xsl:when test="exists($first) and . &lt;&lt; $first and not($outside)" />
      <xsl:when test="exists($last) and . >> $last and not($outside)" />
      <xsl:otherwise><xsl:value-of select="." /></xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template match="node()" mode="b2c:trim">
    <xsl:copy>
      <xsl:copy-of select="@*" />
      <xsl:apply-templates mode="#current" />
    </xsl:copy>
  </xsl:template>

  <xd:doc xml:lang="en"><xd:desc><xd:p>Entities of the lists in <xd:i>standOff</xd:i> (<xd:i>person</xd:i>,
    <xd:i>personGrp</xd:i>, <xd:i>place</xd:i>, <xd:i>org</xd:i>…) by <xd:i>@xml:id</xd:i>. Names in the text
    have their own <xd:i>@xml:id</xd:i> too, so <xd:i>id()</xd:i> cannot be used.</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Entity ze seznamů v <xd:i>standOff</xd:i> (<xd:i>person</xd:i>,
    <xd:i>personGrp</xd:i>, <xd:i>place</xd:i>, <xd:i>org</xd:i>…) podle <xd:i>@xml:id</xd:i>. Vlastní
    <xd:i>@xml:id</xd:i> mají i jména v textu, proto nelze použít <xd:i>id()</xd:i>.</xd:p></xd:desc></xd:doc>
  <xsl:key name="b2c:entity" match="tei:standOff//*[@xml:id]" use="@xml:id" />

  <xd:doc xml:lang="en"><xd:desc><xd:p>A name of the entity a name refers to in <xd:i>standOff</xd:i>:
    the first name of the entity whose <xd:i>@type</xd:i> is the first of <xd:i>$types</xd:i> the entity has
    (e.g. <xd:i>('header', 'main')</xd:i> for the entry shown in the index, <xd:i>('sort', 'main')</xd:i>
    for its sort key). The reference is the first token of <xd:i>@ref</xd:i> (without <xd:i>#</xd:i>),
    else <xd:i>@key</xd:i> (the TEI of the <xd:i>Miscellanea</xd:i> uses <xd:i>@key</xd:i> with the bare
    <xd:i>@xml:id</xd:i>). Empty when the name has no reference, the entity does not exist or has no such
    name; the caller then uses the text of the name.</xd:p></xd:desc>
    <xd:param name="name">persName, placeName or orgName.</xd:param>
    <xd:param name="types">Values of <xd:i>@type</xd:i> in order of preference.</xd:param>
    <xd:return>The normalized name, or empty.</xd:return></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Jméno entity v <xd:i>standOff</xd:i>, na kterou jméno odkazuje:
    první jméno entity s <xd:i>@type</xd:i>, který je první z <xd:i>$types</xd:i>, jež entita má (např.
    <xd:i>('header', 'main')</xd:i> pro heslo zobrazené v rejstříku, <xd:i>('sort', 'main')</xd:i> pro jeho
    řadicí klíč). Odkazem je první token <xd:i>@ref</xd:i> (bez <xd:i>#</xd:i>), jinak <xd:i>@key</xd:i>
    (TEI <xd:i>Miscellaneí</xd:i> používá <xd:i>@key</xd:i> s holým <xd:i>@xml:id</xd:i>). Prázdné, když
    jméno odkaz nemá, entita neexistuje nebo takové jméno nemá; volající pak použije text jména.</xd:p></xd:desc>
    <xd:param name="name">persName, placeName nebo orgName.</xd:param>
    <xd:param name="types">Hodnoty <xd:i>@type</xd:i> v pořadí přednosti.</xd:param>
    <xd:return>Normalizované jméno, nebo prázdné.</xd:return></xd:doc>
  <xsl:function name="b2c:standoff-name" as="xs:string?">
    <xsl:param name="name" as="element()" />
    <xsl:param name="types" as="xs:string+" />
    <xsl:variable name="id" select="(tokenize($name/@ref)[1] ! replace(., '^#', ''), normalize-space($name/@key))[.][1]" />
    <xsl:variable name="entity" select="if ($id) then key('b2c:entity', $id, root($name))[1] else ()" />
    <!-- any name of the entity: a name in the text may point to an entity of another kind (orgName → place);
      the header form wraps its text in tei:name -->
    <xsl:variable name="names" select="$entity/*[self::tei:persName or self::tei:placeName or self::tei:orgName or self::tei:name]" />
    <xsl:sequence select="(for $t in $types return $names[@type = $t] ! normalize-space()[.])[1]" />
  </xsl:function>

  <xd:doc xml:lang="en"><xd:desc><xd:p>The index of a name.</xd:p></xd:desc>
    <xd:param name="name">persName, placeName or orgName.</xd:param>
    <xd:return>Index id from <xd:i>config/balbin-B5.xml</xd:i>.</xd:return></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Rejstřík pro jméno.</xd:p></xd:desc>
    <xd:param name="name">persName, placeName nebo orgName.</xd:param>
    <xd:return>Identifikátor rejstříku z <xd:i>config/balbin-B5.xml</xd:i>.</xd:return></xd:doc>
  <xsl:function name="b2c:index" as="xs:string">
    <xsl:param name="name" as="element()" />
    <xsl:sequence select="
      if ($name/self::tei:persName[@type = 'noble']) then 'rody'
      else if ($name/self::tei:persName) then 'osoby'
      else if ($name/self::tei:placeName) then 'mista'
      else if ($name/self::tei:orgName) then 'instituce'
      else $name/name()" />
  </xsl:function>

  <xsl:template match="tei:note[@place = 'margin']" mode="b2c:inline">
    <ict:marg><xsl:apply-templates mode="#current" /></ict:marg>
  </xsl:template>

  <xd:doc xml:lang="en"><xd:desc><xd:p>A footnote; several paragraphs (e.g. several citations) become
    paragraphs of the footnote, the second and further ones in the style
    <xd:i>Poznámka – další odstavec</xd:i>.</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Poznámka pod čarou; více odstavců (např. více citací) se stane
    odstavci poznámky, druhý a další ve stylu <xd:i>Poznámka – další odstavec</xd:i>.</xd:p></xd:desc></xd:doc>
  <xsl:template match="tei:note" mode="b2c:inline">
    <ict:fn>
      <xsl:choose>
        <xsl:when test="count(tei:p) gt 1">
          <xsl:for-each select="tei:p">
            <ict:p>
              <xsl:if test="position() gt 1"><xsl:attribute name="style" select="'Poznámka – další odstavec'" /></xsl:if>
              <xsl:apply-templates mode="#current" />
            </ict:p>
          </xsl:for-each>
        </xsl:when>
        <xsl:when test="tei:p">
          <xsl:apply-templates select="tei:p/node()" mode="#current" />
        </xsl:when>
        <xsl:otherwise><xsl:apply-templates mode="#current" /></xsl:otherwise>
      </xsl:choose>
    </ict:fn>
  </xsl:template>

  <xd:doc xml:lang="en"><xd:desc><xd:p>Comments of the working translation (<xd:i>app</xd:i>).</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Komentáře pracovního překladu (<xd:i>app</xd:i>).</xd:p></xd:desc></xd:doc>
  <xsl:template match="tei:app" mode="b2c:inline">
    <xsl:if test="$comments">
      <xsl:for-each select="tei:note">
        <ict:fn>
          <ict:c style="Ke kontrole">Komentář:</ict:c>
          <xsl:text> </xsl:text>
          <xsl:apply-templates select="(tei:p/node(), node()[not(self::tei:p)])" mode="#current" />
        </ict:fn>
      </xsl:for-each>
    </xsl:if>
  </xsl:template>

  <xd:doc xml:lang="en"><xd:desc><xd:p>A page break of the 1687 print: its number in a marginal frame of
    <xd:i>$page-break-marginalia</xd:i> anchored at the break and <xd:i>$line-break-mark</xd:i> in the text;
    inside a note <xd:i>[n]</xd:i> in the text. The mark in the text has a space on both sides (none at the
    start or end of the paragraph, none before closing punctuation). Without a mark, words that touch the
    break on both sides are kept apart by a space.</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Konec strany tisku z roku 1687: jeho číslo v rámečku marginálií
    <xd:i>$page-break-marginalia</xd:i> ukotveném v místě konce strany a <xd:i>$line-break-mark</xd:i>
    v textu; uvnitř poznámky <xd:i>[n]</xd:i> v textu. Značka v textu má mezeru z obou stran (žádnou na
    začátku a konci odstavce a před zavírající interpunkcí). Bez značky oddělí mezera slova, která se konce
    strany dotýkají z obou stran.</xd:p></xd:desc></xd:doc>
  <xsl:template match="tei:pb" mode="b2c:inline">
    <xsl:variable name="block" select="ancestor::*[self::tei:p or self::tei:head or self::tei:note][1]" />
    <xsl:variable name="before" select="string((preceding::text()[normalize-space()][ancestor::*[self::tei:p or self::tei:head or self::tei:note][1] is $block])[last()])" />
    <xsl:variable name="after" select="string((following::text()[normalize-space()][ancestor::*[self::tei:p or self::tei:head or self::tei:note][1] is $block])[1])" />
    <xsl:variable name="mark" select="b2c:pb-mark(.)" />
    <!-- the text after the break loses its leading whitespace (see the text() template) -->
    <xsl:variable name="after-text" select="replace($after, '^\s+', '')" />
    <xsl:variable name="space-before" select="$before and not(matches($before, '\s$'))" />
    <xsl:variable name="space-after" select="$after-text and not(matches($after-text, '^[\p{Pe}\p{Pf}\p{Po}]'))" />
    <xsl:if test="$page-breaks and @n and not(ancestor::tei:note)">
      <ict:marg marginalia="{$page-break-marginalia}" style="Marginálie – strana předlohy">[<xsl:value-of select="@n" />]</ict:marg>
    </xsl:if>
    <xsl:choose>
      <xsl:when test="$mark">
        <xsl:if test="$space-before"><xsl:text> </xsl:text></xsl:if>
        <ict:c style="{if (ancestor::tei:note) then 'Strana předlohy' else 'Značka strany předlohy'}"><xsl:value-of select="$mark" /></ict:c>
        <xsl:if test="$space-after"><xsl:text> </xsl:text></xsl:if>
      </xsl:when>
      <xsl:otherwise>
        <!-- no mark: keep touching words apart -->
        <xsl:if test="$space-before and $after and not(matches($after, '^[\s\p{P}]'))"><xsl:text> </xsl:text></xsl:if>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <xd:doc xml:lang="en"><xd:desc><xd:p>A line break; one at the start of a paragraph is dropped.</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Zalomení řádku; na začátku odstavce se vynechá.</xd:p></xd:desc></xd:doc>
  <xsl:template match="tei:lb" mode="b2c:inline">
    <xsl:variable name="block" select="ancestor::*[self::tei:p or self::tei:head or self::tei:note][1]" />
    <xsl:if test="preceding::text()[normalize-space()][ancestor::*[self::tei:p or self::tei:head or self::tei:note][1] is $block]">
      <ict:br />
    </xsl:if>
  </xsl:template>

  <!-- seg, label, pc, bibl and other inline elements: their content -->
  <xsl:template match="tei:*" mode="b2c:inline">
    <xsl:apply-templates mode="#current" />
  </xsl:template>

 <xsl:variable name="pozn-prekl-sigla-regex">(Pozn\.(\spřekl\.)?)(\s\p{Lu}+)(:\s)</xsl:variable>
 <xsl:template match="tei:label[matches(., $pozn-prekl-sigla-regex)]" mode="b2c:inline">
  <ict:i><xsl:value-of select="replace(., $pozn-prekl-sigla-regex, '$1$4')"/></ict:i>
 </xsl:template>

 <xsl:variable name="cit-regex">Cit\.:\s</xsl:variable>
 <xsl:template match="tei:label[matches(., $cit-regex)]" mode="b2c:inline">
  <ict:i><xsl:apply-templates mode="#current" /></ict:i>
 </xsl:template>

</xsl:stylesheet>
