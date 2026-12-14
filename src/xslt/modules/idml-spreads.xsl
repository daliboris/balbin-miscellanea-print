<?xml version="1.0" encoding="UTF-8"?>
<!-- Vzorové dvojstrany (MasterSpreads) a dvojstrany dokumentu (Spreads). -->
<xsl:stylesheet version="3.0"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:map="http://www.w3.org/2005/xpath-functions/map"
  xmlns:idc="https://www.daliboris.cz/ns/idml/config"
  xmlns:xidml="https://www.daliboris.cz/ns/xproc/idml"
  xmlns:idf="https://www.daliboris.cz/ns/xslt/idml/functions"
  xmlns:xd="http://www.oxygenxml.com/ns/doc/xsl"
  xmlns:idPkg="http://ns.adobe.com/AdobeInDesign/idml/1.0/packaging"
  exclude-result-prefixes="#all">

  <!-- ===== stránka ===== -->
  <xsl:function name="idf:page" as="element(Page)">
    <xsl:param name="id" as="xs:string" />
    <xsl:param name="name" as="xs:string" />
    <xsl:param name="side" as="xs:string" />
    <xsl:param name="master" as="xs:string" />
    <xsl:param name="margins" as="element(MarginPreference)?" />
    <Page Self="{$id}" Name="{$name}" AppliedMaster="{$master}" OverrideList="" TabOrder=""
      MasterPageTransform="1 0 0 1 0 0" GeometricBounds="0 0 {$PH} {$PW}"
      ItemTransform="1 0 0 1 {if ($side = 'L') then -$PW else 0} {-$HY}" GridStartingPoint="TopOutside"
      UseMasterGrid="true">
      <xsl:copy-of select="$margins" copy-namespaces="no" />
    </Page>
  </xsl:function>

  <xd:doc xml:lang="en"><xd:desc><xd:p>Margins and columns of document pages without a master (blank
    pages): from the configuration, or the document default of the IDML template.</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Okraje a sloupce stránek dokumentu bez vzorové strany (prázdné
    stránky): z konfigurace, nebo výchozí hodnoty dokumentu ze šablony IDML.</xd:p></xd:desc></xd:doc>
  <xsl:variable name="doc-margins" as="element(MarginPreference)?"
    select="if ($idml) then $idml-margins else idf:margin-preference(1)" />

  <!-- ===== master pages and their primary text frames ===== -->

  <xd:doc xml:lang="en"><xd:desc><xd:p>The page of a master spread used for a document page on the given
    side: the first page for the left side, the second for the right one; a one-page master serves
    both sides.</xd:p></xd:desc>
    <xd:param name="ms">The master spread.</xd:param>
    <xd:param name="side">L or R.</xd:param>
    <xd:return>The master page.</xd:return></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Stránka vzorové dvojstrany pro stránku dokumentu na dané straně:
    první pro levou, druhá pro pravou; jednostránková vzorová strana slouží oběma.</xd:p></xd:desc>
    <xd:param name="ms">Vzorová dvojstrana.</xd:param>
    <xd:param name="side">L nebo R.</xd:param>
    <xd:return>Stránka vzorové dvojstrany.</xd:return></xd:doc>
  <xsl:function name="idf:master-page" as="element(Page)?">
    <xsl:param name="ms" as="element(MasterSpread)?" />
    <xsl:param name="side" as="xs:string" />
    <xsl:sequence select="if (count($ms/Page) ge 2) then $ms/Page[if ($side = 'L') then 1 else 2] else $ms/Page[1]" />
  </xsl:function>

  <xd:doc xml:lang="en"><xd:desc><xd:p>The primary text frame of a master spread on the given side: a
    frame of the story of <xd:i>MasterSpread/@PrimaryTextFrame</xd:i> whose centre lies left (L) or right
    (R) of the spine.</xd:p></xd:desc>
    <xd:param name="ms">The master spread.</xd:param>
    <xd:param name="side">L or R.</xd:param>
    <xd:return>The frame; empty when the master has no primary text frame on that side.</xd:return></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Primární textový rámeček vzorové dvojstrany na dané straně: rámeček
    příběhu z <xd:i>MasterSpread/@PrimaryTextFrame</xd:i>, jehož střed leží vlevo (L) nebo vpravo (R) od
    hřbetu.</xd:p></xd:desc>
    <xd:param name="ms">Vzorová dvojstrana.</xd:param>
    <xd:param name="side">L nebo R.</xd:param>
    <xd:return>Rámeček; prázdné, nemá-li vzorová strana na té straně primární textový rámeček.</xd:return></xd:doc>
  <xsl:function name="idf:master-frame" as="element(TextFrame)?">
    <xsl:param name="ms" as="element(MasterSpread)?" />
    <xsl:param name="side" as="xs:string" />
    <xsl:variable name="primary" select="$ms//TextFrame[@Self = $ms/@PrimaryTextFrame]" />
    <xsl:variable name="thread" select="$ms//TextFrame[@ParentStory = $primary/@ParentStory]" />
    <xsl:sequence select="$thread[(idf:center-x(.) lt 0) = ($side = 'L')][1]" />
  </xsl:function>

  <xd:doc xml:lang="en"><xd:desc><xd:p>A document text frame at the place of a primary text frame of a
    master: a copy of the master frame (geometry, object style, frame preferences) with its own id, story
    and threading. It is a plain page item, not an override of the master frame
    (<xd:i>OverriddenMasterPageItem</xd:i>): InDesign 2026 left such overrides empty and unthreaded and
    poured the whole story into pages added by smart text reflow (see docs/gotchas.md).</xd:p></xd:desc>
    <xd:param name="master-frame">The primary text frame of the master.</xd:param>
    <xd:param name="frame">Map with the keys id, story, prev, next.</xd:param>
    <xd:return>The text frame.</xd:return></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Textový rámeček dokumentu v místě primárního textového rámečku
    vzorové strany: kopie rámečku vzorové strany (geometrie, styl objektu, předvolby rámečku) s vlastním
    identifikátorem, příběhem a zřetězením. Je to obyčejný objekt stránky, ne přepsaný prvek vzorové
    strany (<xd:i>OverriddenMasterPageItem</xd:i>): takto přepsané rámečky nechal InDesign 2026 prázdné a
    nezřetězené a celý příběh nalil do stran přidaných inteligentním přeformátováním textu (viz
    docs/gotchas.md).</xd:p></xd:desc>
    <xd:param name="master-frame">Primární textový rámeček vzorové strany.</xd:param>
    <xd:param name="frame">Mapa s klíči id, story, prev, next.</xd:param>
    <xd:return>Textový rámeček.</xd:return></xd:doc>
  <xsl:function name="idf:master-frame-copy" as="element(TextFrame)">
    <xsl:param name="master-frame" as="element(TextFrame)" />
    <xsl:param name="frame" as="map(*)" />
    <TextFrame Self="{$frame?id}" ParentStory="{$frame?story}" PreviousTextFrame="{($frame?prev, 'n')[1]}"
      NextTextFrame="{($frame?next, 'n')[1]}">
      <xsl:copy-of select="$master-frame/@*[not(local-name() = ('Self', 'ParentStory', 'PreviousTextFrame',
        'NextTextFrame', 'OverriddenMasterPageItem', 'AllowOverrides'))]" />
      <xsl:copy-of select="$master-frame/*" copy-namespaces="no" />
    </TextFrame>
  </xsl:function>

  <!-- ===== textový rámeček ===== -->
  <xsl:function name="idf:text-frame" as="element(TextFrame)">
    <xsl:param name="frame" as="map(*)" />
    <!-- optional keys inside, width, gutter: the margins of a master (idf:margins) -->
    <xsl:variable name="x" select="idf:text-x($frame?side, ($frame?width, $TW)[1], ($frame?inside, $M-inside)[1])" />
    <TextFrame Self="{$frame?id}" ParentStory="{$frame?story}" PreviousTextFrame="{($frame?prev, 'n')[1]}"
      NextTextFrame="{($frame?next, 'n')[1]}" ContentType="TextType" ItemLayer="{$layer-id}"
      AppliedObjectStyle="ObjectStyle/$ID/[Normal Text Frame]" Visible="true" Name="$ID/"
      ItemTransform="1 0 0 1 0 0">
      <xsl:sequence select="idf:rect($x[1], ($frame?top, $T-top)[1], $x[2], ($frame?bottom, $T-bottom)[1])" />
      <TextFramePreference TextColumnCount="{($frame?cols, 1)[1]}" TextColumnGutter="{($frame?gutter, $gutter)[1]}"
        UseFixedColumnWidth="false" FirstBaselineOffset="AscentOffset" VerticalJustification="TopAlign" />
    </TextFrame>
  </xsl:function>

  <!-- ===== vzorová dvojstrana ===== -->
  <xsl:template match="idc:master" mode="xidml:master-spread">
    <xsl:variable name="mid" select="idf:master-id(@prefix)" />
    <xsl:variable name="cols" select="xs:integer((@columns, 1)[1])" />
    <!-- the master's own margins (idc:master/idc:margins), else the document margins -->
    <xsl:variable name="m" select="idf:margins(idc:margins)" />
    <xsl:variable name="h" select="map{'inside': $m?inside, 'width': $m?width}" />
    <xsl:variable name="body" select="map:merge(($h, map{'top': $m?frame-top, 'bottom': $m?frame-bottom,
      'gutter': $m?gutter, 'cols': $cols}))" />
    <idPkg:MasterSpread DOMVersion="{$dom-version}">
      <MasterSpread Self="{$mid}" ItemTransform="1 0 0 1 0 0" OverriddenPageItemProps="" Name="{@prefix}-{@name}"
        NamePrefix="{@prefix}" BaseName="{@name}" ShowMasterItems="true" PageCount="2"
        PrimaryTextFrame="{$mid}_tfL">
        <xsl:sequence select="idf:page($mid || 'pL', @prefix, 'L', 'n', idf:margin-preference($cols, $m)),
                              idf:page($mid || 'pR', @prefix, 'R', 'n', idf:margin-preference($cols, $m))" />
        <!-- primární textový rámeček, zřetězený zleva doprava -->
        <xsl:sequence select="idf:text-frame(map:merge(($body, map{'id': $mid || '_tfL', 'story': $mid || '_body',
                                                 'side': 'L', 'next': $mid || '_tfR'}))),
                              idf:text-frame(map:merge(($body, map{'id': $mid || '_tfR', 'story': $mid || '_body',
                                                 'side': 'R', 'prev': $mid || '_tfL'})))" />
        <!-- running heads and folios span the master's text width -->
        <xsl:for-each select="idc:header">
          <xsl:variable name="top" select="-$HY + idf:pt(@top)" />
          <xsl:variable name="bottom" select="$top + idf:pt(@height)" />
          <xsl:sequence select="idf:text-frame(map:merge(($h, map{'id': $mid || '_hfL', 'story': $mid || '_headL',
                                                   'side': 'L', 'top': $top, 'bottom': $bottom}))),
                                idf:text-frame(map:merge(($h, map{'id': $mid || '_hfR', 'story': $mid || '_headR',
                                                   'side': 'R', 'top': $top, 'bottom': $bottom})))" />
        </xsl:for-each>
        <xsl:for-each select="idc:folio">
          <xsl:variable name="bottom" select="$HY - idf:pt(@bottom)" />
          <xsl:variable name="top" select="$bottom - idf:pt(@height)" />
          <xsl:sequence select="idf:text-frame(map:merge(($h, map{'id': $mid || '_ffL', 'story': $mid || '_folioL',
                                                   'side': 'L', 'top': $top, 'bottom': $bottom}))),
                                idf:text-frame(map:merge(($h, map{'id': $mid || '_ffR', 'story': $mid || '_folioR',
                                                   'side': 'R', 'top': $top, 'bottom': $bottom})))" />
        </xsl:for-each>
      </MasterSpread>
    </idPkg:MasterSpread>
  </xsl:template>

  <!-- ===== dvojstrana dokumentu ===== -->
  <xsl:template name="xidml:spread">
    <xsl:param name="no" as="xs:integer" />
    <xsl:param name="spread-pages" as="element(page)+" />
    <idPkg:Spread DOMVersion="{$dom-version}">
      <Spread Self="uSp{$no}" FlattenerOverride="Default" ShowMasterItems="true" PageCount="{count($spread-pages)}"
        BindingLocation="{count($spread-pages[@side = 'L'])}" AllowPageShuffle="true" ItemTransform="1 0 0 1 0 0">
        <!-- pages and frames follow the master spread: its page margins and its primary text frame -->
        <xsl:for-each select="$spread-pages">
          <xsl:variable name="ms" select="$master-spreads[@NamePrefix = current()/@master]" />
          <xsl:sequence select="if (@blank = 'true')
            then idf:page('uP' || @n, @n, @side, 'n', $doc-margins)
            else idf:page('uP' || @n, @n, @side, string(($ms/@Self, 'n')[1]),
                          (idf:master-page($ms, @side)/MarginPreference, $doc-margins)[1])" />
        </xsl:for-each>
        <xsl:for-each select="$spread-pages[not(@blank = 'true')]">
          <xsl:variable name="ms" select="$master-spreads[@NamePrefix = current()/@master]" />
          <xsl:variable name="master-frame" select="idf:master-frame($ms, @side)" />
          <xsl:variable name="prev" select="$pages[@section = current()/@section][@k = current()/@k - 1]" />
          <xsl:variable name="next" select="$pages[@section = current()/@section][@k = current()/@k + 1]" />
          <xsl:variable name="frame" select="map{
            'id': 'uTF' || @n,
            'story': idf:section-story-id(xs:integer(@section)),
            'side': string(@side),
            'prev': $prev ! ('uTF' || @n),
            'next': $next ! ('uTF' || @n),
            'cols': xs:integer((idf:master-page($ms, @side)/MarginPreference/@ColumnCount, 1)[1])}" />
          <!-- without a primary text frame on the master the frame fills the page margins -->
          <xsl:sequence select="if ($master-frame) then idf:master-frame-copy($master-frame, $frame) else idf:text-frame($frame)" />
        </xsl:for-each>
      </Spread>
    </idPkg:Spread>
  </xsl:template>

</xsl:stylesheet>
