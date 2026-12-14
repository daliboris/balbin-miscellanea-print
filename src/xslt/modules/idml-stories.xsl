<?xml version="1.0" encoding="UTF-8"?>
<!-- Příběhy (Stories): oddíly obsahu, marginálie, záhlaví vzorových stran, zástupný obsah a rejstříky. -->
<xsl:stylesheet version="3.0"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:idc="https://www.daliboris.cz/ns/idml/config"
  xmlns:ict="https://www.daliboris.cz/ns/idml/content"
  xmlns:xidml="https://www.daliboris.cz/ns/xproc/idml"
  xmlns:idf="https://www.daliboris.cz/ns/xslt/idml/functions"
  xmlns:xd="http://www.oxygenxml.com/ns/doc/xsl"
  xmlns:idPkg="http://ns.adobe.com/AdobeInDesign/idml/1.0/packaging"
  exclude-result-prefixes="#all">

  <!-- ===== seznam všech příběhů: <story id="…">ParagraphStyleRange*</story> ===== -->
  <xsl:variable name="stories" as="element(story)*">
    <!-- vzorové strany: primární textový rámeček, záhlaví, folio -->
    <xsl:for-each select="$masters">
      <xsl:variable name="mid" select="idf:master-id(@prefix)" />
      <xsl:sequence select="idf:story($mid || '_body', idf:psr('$ID/NormalParagraphStyle', ()))" />
      <xsl:for-each select="idc:header">
        <xsl:sequence select="idf:story($mid || '_headL', idf:psr(@style-verso,
          (idf:ace(18), idf:csr($NOCS, idf:content('&#9;' || @verso)))))" />
        <xsl:sequence select="idf:story($mid || '_headR', idf:psr((@style-recto, @style-verso)[1],
          (idf:csr($NOCS, idf:content(@recto || '&#9;')), idf:ace(18))))" />
      </xsl:for-each>
      <xsl:for-each select="idc:folio">
        <!-- the page number, with the text of @before and @after around it, e.g. ") 70 (" -->
        <xsl:variable name="folio" as="element()+" select="(
          @before[string()] ! idf:csr($NOCS, idf:content(.)), idf:ace(18),
          @after[string()] ! idf:csr($NOCS, idf:content(.)))" />
        <xsl:sequence select="idf:story($mid || '_folioL', idf:psr(@style, $folio))" />
        <xsl:sequence select="idf:story($mid || '_folioR', idf:psr(@style, $folio))" />
      </xsl:for-each>
    </xsl:for-each>
    <!-- oddíly -->
    <xsl:apply-templates select="$content/ict:section" mode="xidml:story" />
    <!-- marginálie -->
    <xsl:for-each select="$content//ict:marg">
      <xsl:variable name="psr" as="element()">
        <ParagraphStyleRange AppliedParagraphStyle="{idf:style-ref('ParagraphStyle', (@style, idf:marginalia(.)/@paragraph-style)[1])}">
          <xsl:apply-templates mode="xidml:inline" />
        </ParagraphStyleRange>
      </xsl:variable>
      <xsl:sequence select="idf:story(idf:marg-story-id(.), $psr)" />
    </xsl:for-each>
  </xsl:variable>

  <!-- ===== konstruktory ===== -->
  <xsl:function name="idf:story" as="element(story)">
    <xsl:param name="id" as="xs:string" />
    <xsl:param name="paragraphs" as="element()*" />
    <story id="{$id}">
      <xsl:for-each select="$paragraphs">
        <xsl:choose>
          <xsl:when test="position() lt last()">
            <xsl:copy>
              <xsl:copy-of select="@*, node()" />
              <CharacterStyleRange AppliedCharacterStyle="{$NOCS}"><Br /></CharacterStyleRange>
            </xsl:copy>
          </xsl:when>
          <xsl:otherwise><xsl:copy-of select="." /></xsl:otherwise>
        </xsl:choose>
      </xsl:for-each>
    </story>
  </xsl:function>

  <xsl:function name="idf:psr" as="element(ParagraphStyleRange)">
    <xsl:param name="style" as="xs:string" />
    <xsl:param name="ranges" as="element()*" />
    <ParagraphStyleRange AppliedParagraphStyle="{idf:style-ref('ParagraphStyle', $style)}">
      <xsl:sequence select="if (empty($ranges)) then idf:csr($NOCS, ()) else $ranges" />
    </ParagraphStyleRange>
  </xsl:function>

  <xsl:function name="idf:csr" as="element(CharacterStyleRange)">
    <xsl:param name="style" as="xs:string" />
    <xsl:param name="nodes" as="node()*" />
    <CharacterStyleRange AppliedCharacterStyle="{$style}"><xsl:sequence select="$nodes" /></CharacterStyleRange>
  </xsl:function>

  <xsl:function name="idf:content" as="element(Content)">
    <xsl:param name="text" as="xs:string" />
    <Content><xsl:value-of select="$text" /></Content>
  </xsl:function>

  <!-- speciální znak InDesignu: 4 = číslo poznámky, 8 = tabulátor k pravé zarážce, 18 = číslo strany -->
  <xsl:function name="idf:ace" as="element(CharacterStyleRange)">
    <xsl:param name="code" as="xs:integer" />
    <CharacterStyleRange AppliedCharacterStyle="{$NOCS}">
      <Content><xsl:processing-instruction name="ACE" select="$code" /></Content>
    </CharacterStyleRange>
  </xsl:function>

  <!-- ===== soubor příběhu ===== -->
  <xsl:template match="story" mode="xidml:story-part">
    <idPkg:Story DOMVersion="{$dom-version}">
      <Story Self="{@id}" AppliedTOCStyle="n" TrackChanges="false" StoryTitle="$ID/" AppliedNamedGrid="n">
        <StoryPreference OpticalMarginAlignment="false" OpticalMarginSize="12" FrameType="TextFrameType"
          StoryOrientation="Horizontal" StoryDirection="LeftToRightDirection" />
        <xsl:sequence select="node()" />
      </Story>
    </idPkg:Story>
  </xsl:template>

  <!-- ===== oddíly ===== -->
  <xsl:template match="ict:section" mode="xidml:story">
    <xsl:variable name="paragraphs" as="element()*">
      <xsl:choose>
        <xsl:when test="@generate = 'toc'"><xsl:call-template name="xidml:toc-placeholder" /></xsl:when>
        <xsl:when test="@generate = 'index'"><xsl:call-template name="xidml:index-placeholder" /></xsl:when>
      </xsl:choose>
      <xsl:apply-templates select="ict:p" mode="xidml:paragraph" />
    </xsl:variable>
    <xsl:sequence select="idf:story(idf:section-story-id(count(preceding-sibling::ict:section) + 1),
      if (empty($paragraphs)) then idf:psr('$ID/NormalParagraphStyle', ())
      else (idf:no-page-break($paragraphs[1]), tail($paragraphs)))" />
  </xsl:template>

  <xd:doc xml:lang="en"><xd:desc><xd:p>The first paragraph of a section story without the page break of its
    style: the section starts on a new page anyway, and a page break at the very start of a story would
    leave the first page empty in programs that do not ignore it there as InDesign does (DesignCraft).</xd:p></xd:desc>
    <xd:param name="psr">The first ParagraphStyleRange of the story.</xd:param></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>První odstavec příběhu oddílu bez zalomení strany z jeho stylu: oddíl
    začíná na nové straně tak jako tak a zalomení na samém začátku příběhu by ponechalo první stranu
    prázdnou v programech, které ho tam neignorují jako InDesign (DesignCraft).</xd:p></xd:desc>
    <xd:param name="psr">První ParagraphStyleRange příběhu.</xd:param></xd:doc>
  <xsl:function name="idf:no-page-break" as="element()">
    <xsl:param name="psr" as="element()" />
    <xsl:choose>
      <xsl:when test="$psr/self::ParagraphStyleRange
        and idf:starts-page(substring-after($psr/@AppliedParagraphStyle, 'ParagraphStyle/'))">
        <xsl:copy select="$psr">
          <xsl:copy-of select="@*" />
          <xsl:attribute name="StartParagraph" select="'Anywhere'" />
          <xsl:copy-of select="node()" />
        </xsl:copy>
      </xsl:when>
      <xsl:otherwise><xsl:sequence select="$psr" /></xsl:otherwise>
    </xsl:choose>
  </xsl:function>

  <xsl:template match="ict:p" mode="xidml:paragraph">
    <ParagraphStyleRange AppliedParagraphStyle="{idf:style-ref('ParagraphStyle', (@style, '$ID/NormalParagraphStyle')[1])}">
      <xsl:apply-templates mode="xidml:inline" />
    </ParagraphStyleRange>
  </xsl:template>

  <!-- ===== řádkové prvky ===== -->
  <xsl:template match="text()" mode="xidml:inline">
    <xsl:param name="cs" as="xs:string" select="$NOCS" tunnel="yes" />
    <xsl:variable name="block" select="ancestor::*[self::ict:p or self::ict:fn or self::ict:marg][1]" />
    <!-- text nodes of the block itself (not of footnotes or marginalia nested in it) -->
    <xsl:variable name="own" select="$block//text()[ancestor::*[self::ict:p or self::ict:fn or self::ict:marg][1] is $block]" />
    <xsl:variable name="text" as="xs:string">
      <xsl:value-of>
        <xsl:variable name="t1" select="replace(., '\s+', ' ')" />
        <xsl:variable name="t2" select="if (. is $own[1]) then replace($t1, '^ ', '') else $t1" />
        <xsl:sequence select="if (. is $own[last()]) then replace($t2, ' $', '') else $t2" />
      </xsl:value-of>
    </xsl:variable>
    <xsl:if test="$text ne ''">
      <xsl:sequence select="idf:csr($cs, idf:content($text))" />
    </xsl:if>
  </xsl:template>

  <xsl:template match="ict:c" mode="xidml:inline">
    <xsl:apply-templates mode="#current">
      <xsl:with-param name="cs" select="idf:style-ref('CharacterStyle', @style)" tunnel="yes" />
    </xsl:apply-templates>
  </xsl:template>

  <xsl:template match="ict:i | ict:b | ict:sc" mode="xidml:inline">
    <xsl:variable name="style" select="$config/idc:styles/idc:character[@shortcut = local-name(current())]/@name" />
    <xsl:apply-templates mode="#current">
      <xsl:with-param name="cs" select="if ($style) then idf:style-ref('CharacterStyle', $style) else $NOCS" tunnel="yes" />
    </xsl:apply-templates>
  </xsl:template>

  <xd:doc xml:lang="en"><xd:desc><xd:p>Paragraph style of footnotes: from the configuration
    (<xd:i>idc:footnotes/@text-style</xd:i>), else from the footnote options of the IDML template.</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Odstavcový styl poznámek pod čarou: z konfigurace
    (<xd:i>idc:footnotes/@text-style</xd:i>), jinak z nastavení poznámek šablony IDML.</xd:p></xd:desc></xd:doc>
  <xsl:variable name="footnote-style" as="xs:string" select="
    if ($config/idc:footnotes/@text-style) then idf:style-ref('ParagraphStyle', $config/idc:footnotes/@text-style)
    else string(($idml-prefs/FootnoteOption/@FootnoteTextStyle, 'ParagraphStyle/$ID/NormalParagraphStyle')[1])" />

  <xd:doc xml:lang="en"><xd:desc><xd:p>Character style of the footnote number at the start of the footnote
    text (<xd:i>idc:footnotes/@number-style</xd:i>, e.g. superscript like the reference in the text), else
    no character style.</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Znakový styl čísla poznámky na začátku textu poznámky
    (<xd:i>idc:footnotes/@number-style</xd:i>, např. horní index jako odkaz v textu), jinak žádný znakový
    styl.</xd:p></xd:desc></xd:doc>
  <xsl:variable name="footnote-number-style" as="xs:string" select="
    if ($config/idc:footnotes/@number-style) then idf:style-ref('CharacterStyle', $config/idc:footnotes/@number-style)
    else $NOCS" />

  <xd:doc xml:lang="en"><xd:desc><xd:p>Character style of the footnote reference in the text
    (<xd:i>idc:footnotes/@marker-style</xd:i>), else the one of the footnote options of the IDML template,
    else no character style. InDesign applies this style to the reference when a footnote is inserted, but
    not when it reads an IDML, so the story carries it.</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Znakový styl odkazu na poznámku v textu
    (<xd:i>idc:footnotes/@marker-style</xd:i>), jinak styl z nastavení poznámek šablony IDML, jinak žádný
    znakový styl. InDesign tento styl přiřadí odkazu při vložení poznámky, ne však při čtení IDML, proto ho
    nese příběh.</xd:p></xd:desc></xd:doc>
  <xsl:variable name="footnote-marker-style" as="xs:string" select="
    if ($config/idc:footnotes/@marker-style) then idf:style-ref('CharacterStyle', $config/idc:footnotes/@marker-style)
    else string(($idml-prefs/FootnoteOption/@FootnoteMarkerStyle, $NOCS)[1])" />

  <xd:doc xml:lang="en"><xd:desc><xd:p>A footnote. Its content is either inline (one paragraph) or a
    sequence of <xd:i>ict:p</xd:i> (several paragraphs; <xd:i>@style</xd:i> overrides the footnote style).
    The reference in the text gets <xd:i>$footnote-marker-style</xd:i>; the footnote number (character
    style <xd:i>$footnote-number-style</xd:i>) and a tab start the first paragraph.</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Poznámka pod čarou. Obsahuje buď řádkové prvky (jeden odstavec),
    nebo posloupnost <xd:i>ict:p</xd:i> (více odstavců; <xd:i>@style</xd:i> nahradí styl poznámky).
    Odkaz v textu dostane <xd:i>$footnote-marker-style</xd:i>; číslo poznámky (znakový styl
    <xd:i>$footnote-number-style</xd:i>) a tabulátor zahajují první odstavec.</xd:p></xd:desc></xd:doc>
  <xsl:template match="ict:fn" mode="xidml:inline">
    <xsl:variable name="paragraphs" select="if (ict:p) then ict:p else ." />
    <CharacterStyleRange AppliedCharacterStyle="{$footnote-marker-style}">
      <Footnote>
        <xsl:for-each select="$paragraphs">
          <ParagraphStyleRange AppliedParagraphStyle="{if (self::ict:p[@style])
            then idf:style-ref('ParagraphStyle', @style) else $footnote-style}">
            <xsl:if test="position() = 1">
              <xsl:choose>
                <xsl:when test="$footnote-number-style ne $NOCS">
                  <!-- the tab after the number keeps no character style -->
                  <CharacterStyleRange AppliedCharacterStyle="{$footnote-number-style}">
                    <Content><xsl:processing-instruction name="ACE" select="4" /></Content>
                  </CharacterStyleRange>
                  <CharacterStyleRange AppliedCharacterStyle="{$NOCS}">
                    <Content><xsl:text>&#9;</xsl:text></Content>
                  </CharacterStyleRange>
                </xsl:when>
                <xsl:otherwise>
                  <CharacterStyleRange AppliedCharacterStyle="{$NOCS}">
                    <Content><xsl:processing-instruction name="ACE" select="4" /><xsl:text>&#9;</xsl:text></Content>
                  </CharacterStyleRange>
                </xsl:otherwise>
              </xsl:choose>
            </xsl:if>
            <xsl:apply-templates mode="#current">
              <xsl:with-param name="cs" select="$NOCS" tunnel="yes" />
            </xsl:apply-templates>
            <xsl:if test="position() lt last()">
              <CharacterStyleRange AppliedCharacterStyle="{$NOCS}"><Br /></CharacterStyleRange>
            </xsl:if>
          </ParagraphStyleRange>
        </xsl:for-each>
      </Footnote>
    </CharacterStyleRange>
  </xsl:template>

  <xsl:template match="ict:marg" mode="xidml:inline">
    <xsl:variable name="m" select="idf:marginalia(.)" />
    <xsl:variable name="w" select="idf:pt(($m/@width, '30mm')[1])" />
    <CharacterStyleRange AppliedCharacterStyle="{$NOCS}">
      <TextFrame Self="{replace(idf:marg-story-id(.), 'uSt', 'uTF')}" ParentStory="{idf:marg-story-id(.)}"
        PreviousTextFrame="n" NextTextFrame="n" ContentType="TextType" ItemLayer="{$layer-id}"
        AppliedObjectStyle="{idf:style-ref('ObjectStyle', $m/@object-style)}" Visible="true" Name="$ID/"
        ItemTransform="1 0 0 1 0 0">
        <xsl:sequence select="idf:rect(0, 0, $w, 30)" />
        <xsl:call-template name="xidml:marginal-frame-settings">
          <xsl:with-param name="m" select="$m" />
        </xsl:call-template>
      </TextFrame>
    </CharacterStyleRange>
  </xsl:template>

  <xsl:template match="ict:idx" mode="xidml:inline">
    <xsl:variable name="title" select="$config/idc:indexes/idc:index[@id = current()/@index]/@title" />
    <CharacterStyleRange AppliedCharacterStyle="{$NOCS}">
      <PageReference Self="uPageRef{count(preceding::ict:idx) + 1}" PageReferenceType="CurrentPage"
        ReferencedTopic="{idf:topic-id(($title, @entry, @sub))}" />
    </CharacterStyleRange>
    <xsl:apply-templates mode="#current" />
  </xsl:template>

  <xsl:template match="ict:tab" mode="xidml:inline">
    <xsl:sequence select="idf:csr($NOCS, idf:content('&#9;'))" />
  </xsl:template>
  <xsl:template match="ict:right-tab" mode="xidml:inline"><xsl:sequence select="idf:ace(8)" /></xsl:template>
  <xsl:template match="ict:page-number" mode="xidml:inline"><xsl:sequence select="idf:ace(18)" /></xsl:template>
  <xsl:template match="ict:br" mode="xidml:inline">
    <xsl:sequence select="idf:csr($NOCS, idf:content('&#x2028;'))" />
  </xsl:template>

  <!-- ===== zástupný obsah (nahradí Rozvržení › Obsah) ===== -->
  <xsl:template name="xidml:toc-placeholder">
    <xsl:variable name="toc" select="$config/idc:toc" />
    <!-- between the entry and its page number: idc:toc/@separator (e.g. an en space and "("), else a
      right indent tab -->
    <xsl:variable name="separator" as="element(CharacterStyleRange)"
      select="if ($toc/@separator) then idf:csr($NOCS, idf:content($toc/@separator)) else idf:ace(8)" />
    <xsl:sequence select="idf:psr($toc/@title-style, idf:csr($NOCS, idf:content($toc/@title)))" />
    <xsl:for-each select="$content/ict:section[not(@generate)]/ict:p[@style = $toc/idc:entry/@source]">
      <xsl:variable name="sec-no" select="count(parent::ict:section/preceding-sibling::ict:section) + 1" />
      <!-- first page of the section + the page groups before the heading (chapters in one section) -->
      <xsl:variable name="page" select="xs:integer($pages[@section = $sec-no][1]/@n) + idf:page-offset(.)" />
      <xsl:variable name="text" select="idf:toc-text(.)" />
      <xsl:sequence select="idf:psr($toc/idc:entry[@source = current()/@style]/@format,
        (idf:csr($NOCS, idf:content($text)), $separator, idf:csr($NOCS, idf:content(string($page)))))" />
    </xsl:for-each>
    <xsl:for-each select="$content/ict:section[@generate = 'index']">
      <xsl:variable name="sec-no" select="count(preceding-sibling::ict:section) + 1" />
      <xsl:for-each select="$config/idc:indexes/idc:index">
        <xsl:sequence select="idf:psr(($toc/idc:entry/@format)[1],
          (idf:csr($NOCS, idf:content(@title)), $separator,
           idf:csr($NOCS, idf:content(string($pages[@section = $sec-no][1]/@n)))))" />
      </xsl:for-each>
    </xsl:for-each>
  </xsl:template>

  <!-- ===== zástupné rejstříky (nahradí Rozvržení › Rejstřík › Generovat) ===== -->
  <xsl:template name="xidml:index-placeholder">
    <xsl:variable name="ix" select="$config/idc:indexes" />
    <xsl:variable name="collation" select="string(($ix/@collation, 'http://www.w3.org/2005/xpath-functions/collation/codepoint')[1])" />
    <xsl:for-each select="$ix/idc:index">
      <xsl:variable name="markers" select="$content//ict:idx[@index = current()/@id]" />
      <!-- texts as the topic names (idf:topic-name), so the placeholder matches the generated index -->
      <xsl:sequence select="idf:psr($ix/@heading-style, idf:csr($NOCS, idf:content(idf:topic-name(@title))))" />
      <xsl:for-each-group select="$markers" group-by="@entry">
        <xsl:sort select="(@sort-as, @entry)[1]" collation="{$collation}" />
        <xsl:sequence select="idf:psr($ix/@level1-style,
          (idf:csr($NOCS, idf:content(idf:topic-name(current-grouping-key()))), idf:page-list(current-group()[not(@sub)])))" />
        <xsl:for-each-group select="current-group()[@sub]" group-by="@sub">
          <xsl:sort select="current-grouping-key()" collation="{$collation}" />
          <xsl:sequence select="idf:psr(($ix/@level2-style, $ix/@level1-style)[1],
            (idf:csr($NOCS, idf:content(idf:topic-name(current-grouping-key()))), idf:page-list(current-group())))" />
        </xsl:for-each-group>
      </xsl:for-each-group>
    </xsl:for-each>
  </xsl:template>

  <!-- přibližná čísla stran (první strana úseku oddílu, viz idf:page-groups) – po vygenerování rejstříku je InDesign nahradí -->
  <xd:doc xml:lang="en"><xd:desc><xd:p>The page numbers of an index entry, each preceded by ", " and set
    in <xd:i>idc:indexes/@page-number-style</xd:i> (else no character style), as InDesign sets them.</xd:p></xd:desc>
    <xd:param name="markers">The index markers of the entry.</xd:param>
    <xd:return>Character style ranges, or nothing without markers.</xd:return></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Čísla stran hesla rejstříku, před každým ", ", ve znakovém stylu
    <xd:i>idc:indexes/@page-number-style</xd:i> (jinak bez znakového stylu), jak je sází InDesign.</xd:p></xd:desc>
    <xd:param name="markers">Rejstříkové značky hesla.</xd:param>
    <xd:return>Úseky znakových stylů, bez značek nic.</xd:return></xd:doc>
  <xsl:function name="idf:page-list" as="element(CharacterStyleRange)*">
    <xsl:param name="markers" as="element(ict:idx)*" />
    <xsl:variable name="style" select="$config/idc:indexes/@page-number-style" />
    <xsl:variable name="style-ref" select="if ($style) then idf:style-ref('CharacterStyle', $style) else $NOCS" />
    <xsl:variable name="numbers" select="distinct-values(for $m in $markers return
      xs:integer($pages[@section = count($m/ancestor::ict:section/preceding-sibling::ict:section) + 1][1]/@n)
      + idf:page-offset($m))" />
    <xsl:for-each select="$numbers">
      <xsl:sequence select="idf:csr($NOCS, idf:content(', ')), idf:csr($style-ref, idf:content(string(.)))" />
    </xsl:for-each>
  </xsl:function>

</xsl:stylesheet>
