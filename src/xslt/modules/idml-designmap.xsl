<?xml version="1.0" encoding="UTF-8"?>
<!-- designmap.xml: odkazy na části, vrstva, oddíl číslování, témata rejstříků. -->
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

  <xsl:template name="xidml:designmap">
    <xsl:choose>
      <xsl:when test="$idml">
        <xsl:apply-templates select="$idml-designmap/preceding-sibling::processing-instruction(), $idml-designmap"
          mode="xidml:template-designmap" />
      </xsl:when>
      <xsl:otherwise><xsl:call-template name="xidml:config-designmap" /></xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <xsl:template name="xidml:config-designmap">
    <xsl:processing-instruction name="aid"
      select="'style=&quot;50&quot; type=&quot;document&quot; readerVersion=&quot;6.0&quot; featureSet=&quot;257&quot; product=&quot;'
              || $dom-version || '(370)&quot;'" />
    <Document DOMVersion="{$dom-version}" Self="d" StoryList="{string-join($stories/@id, ' ')}" ZeroPoint="0 0"
      ActiveLayer="uLayer" CMYKProfile="Coated FOGRA39 (ISO 12647-2:2004)" RGBProfile="sRGB IEC61966-2.1"
      SolidColorIntent="UseColorSettings" AfterBlendingIntent="UseColorSettings"
      DefaultImageIntent="UseColorSettings" RGBPolicy="PreserveEmbeddedProfiles"
      CMYKPolicy="CombinationOfPreserveAndSafeCmyk" AccurateLABSpots="false">
      <xsl:namespace name="idPkg" select="'http://ns.adobe.com/AdobeInDesign/idml/1.0/packaging'" />
      <xsl:if test="exists($index-instance)">
        <Properties><InstanceList><xsl:sequence select="$index-instance" /></InstanceList></Properties>
      </xsl:if>
      <idPkg:Graphic src="Resources/Graphic.xml" />
      <idPkg:Fonts src="Resources/Fonts.xml" />
      <idPkg:Styles src="Resources/Styles.xml" />
      <idPkg:Preferences src="Resources/Preferences.xml" />
      <idPkg:Tags src="XML/Tags.xml" />
      <Layer Self="uLayer" Name="Text" Visible="true" Locked="false" IgnoreWrap="false" ShowGuides="true"
        LockGuides="false" UI="true" Expendable="true" Printable="true">
        <Properties><LayerColor type="enumeration">LightBlue</LayerColor></Properties>
      </Layer>
      <xsl:for-each select="$masters">
        <idPkg:MasterSpread src="{idf:master-part(.)}" />
      </xsl:for-each>
      <xsl:for-each select="distinct-values($pages/@n ! idf:spread-no(xs:integer(.)))">
        <idPkg:Spread src="{idf:spread-part(.)}" />
      </xsl:for-each>
      <xsl:call-template name="xidml:section" />
      <!-- The index topics must precede the stories: InDesign drops index markers (PageReference)
           whose topic it has not read yet (see docs/gotchas.md). -->
      <xsl:call-template name="xidml:index-topics" />
      <idPkg:BackingStory src="XML/BackingStory.xml" />
      <xsl:for-each select="$stories">
        <idPkg:Story src="{idf:story-part(@id)}" />
      </xsl:for-each>
    </Document>
  </xsl:template>

  <xd:doc xml:lang="en"><xd:desc><xd:p>Marks the story of the placeholder index (the first section with
    <xd:i>@generate="index"</xd:i>) as the index InDesign generated (<xd:i>Document/Properties/InstanceList</xd:i>,
    as InDesign writes it), so that Generate Index can replace it the first time.</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Označí příběh zástupného rejstříku (prvního oddílu s
    <xd:i>@generate="index"</xd:i>) jako rejstřík vygenerovaný InDesignem
    (<xd:i>Document/Properties/InstanceList</xd:i>, jak ho zapisuje InDesign), aby ho Generovat rejstřík
    mohl nahradit hned napoprvé.</xd:p></xd:desc></xd:doc>
  <xsl:variable name="index-instance" as="element(IndexInstanceType)?">
    <xsl:variable name="section" select="($content/ict:section[@generate = 'index'])[1]" />
    <xsl:if test="$section and $config/idc:indexes">
      <IndexInstanceType Name="$ID/Index"
        Story="{idf:section-story-id(count($section/preceding-sibling::ict:section) + 1)}" />
    </xsl:if>
  </xsl:variable>

  <xd:doc xml:lang="en"><xd:desc><xd:p>The numbering section of the generated pages.</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Oddíl číslování vytvořených stránek.</xd:p></xd:desc></xd:doc>
  <xsl:template name="xidml:section">
    <Section Self="uSection1" Length="{count($pages)}" Name="" ContinueNumbering="false"
      IncludeSectionPrefix="false" PageNumberStart="1" Marker="" PageStart="uP1" SectionPrefix="">
      <Properties><PageNumberStyle type="enumeration">Arabic</PageNumberStyle></Properties>
    </Section>
  </xsl:template>

  <!-- ===== designmap.xml of an IDML template ===== -->

  <xd:doc xml:lang="en"><xd:desc><xd:p>Paths of the template stories that are kept (see
    <xd:i>$template-story-ids</xd:i>).</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Cesty příběhů šablony, které se ponechají (viz
    <xd:i>$template-story-ids</xd:i>).</xd:p></xd:desc></xd:doc>
  <xsl:variable name="template-story-parts" as="xs:string*"
    select="$idml/xidml:part[starts-with(@name, 'Stories/')][*/Story/@Self = $template-story-ids]/@name ! string()" />

  <xd:doc xml:lang="en"><xd:desc><xd:p>The element of the template designmap after which the generated
    stories are listed: the last story or backing story reference.</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Prvek designmap šablony, za nímž se uvedou vytvořené příběhy:
    poslední odkaz na příběh nebo na BackingStory.</xd:p></xd:desc></xd:doc>
  <xsl:variable name="story-anchor" as="element()?"
    select="($idml-designmap/(idPkg:Story | idPkg:BackingStory))[last()]" />

  <xd:doc xml:lang="en"><xd:desc>
    <xd:p>The designmap of an IDML template, adapted to the generated document:</xd:p>
    <xd:ul>
      <xd:li><xd:i>StoryList</xd:i> lists the kept template stories and the generated ones;</xd:li>
      <xd:li>document spreads, sections, the index and objects pointing into the dropped pages
        (hyperlinks, bookmarks) are removed;</xd:li>
      <xd:li>the generated spreads and their section follow the last master spread, the generated
        stories the last story; the index topics precede the first story.</xd:li>
    </xd:ul>
  </xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc>
    <xd:p>Designmap šablony IDML upravený pro vytvořený dokument:</xd:p>
    <xd:ul>
      <xd:li><xd:i>StoryList</xd:i> uvádí ponechané příběhy šablony a vytvořené příběhy;</xd:li>
      <xd:li>odstraní se dvojstrany dokumentu, oddíly, rejstřík a objekty odkazující do vynechaných
        stránek (hypertextové odkazy, záložky);</xd:li>
      <xd:li>vytvořené dvojstrany a jejich oddíl následují za poslední vzorovou dvojstranou, vytvořené
        příběhy za posledním příběhem; témata rejstříku předcházejí prvnímu příběhu.</xd:li>
    </xd:ul>
  </xd:desc></xd:doc>
  <xsl:template match="Document" mode="xidml:template-designmap">
    <xsl:copy copy-namespaces="no">
      <xsl:apply-templates select="@*" mode="#current" />
      <xsl:attribute name="StoryList"
        select="string-join((tokenize(@StoryList)[. = $template-story-ids], $stories/@id), ' ')" />
      <xsl:if test="exists($index-instance) and empty(Properties)">
        <Properties><InstanceList><xsl:sequence select="$index-instance" /></InstanceList></Properties>
      </xsl:if>
      <xsl:apply-templates select="node()" mode="#current" />
      <xsl:if test="empty($story-anchor)">
        <xsl:call-template name="xidml:index-topics" />
        <xsl:call-template name="xidml:story-references" />
      </xsl:if>
    </xsl:copy>
  </xsl:template>

  <xd:doc xml:lang="en"><xd:desc><xd:p>The index topics go before the first story reference of the
    template (InDesign drops index markers whose topic it has not read yet).</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Témata rejstříku se zapíší před první odkaz na příběh šablony
    (InDesign zahodí rejstříkové značky, jejichž téma ještě nenačetl).</xd:p></xd:desc></xd:doc>
  <xsl:template match="(idPkg:Story | idPkg:BackingStory)[empty(preceding-sibling::idPkg:Story
    | preceding-sibling::idPkg:BackingStory)]" mode="xidml:template-designmap" priority="1">
    <xsl:call-template name="xidml:index-topics" />
    <xsl:next-match />
  </xsl:template>

  <xd:doc xml:lang="en"><xd:desc><xd:p>The template's own index instance points to a story that is
    dropped; the placeholder index takes its place (<xd:i>$index-instance</xd:i>).</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Vlastní instance rejstříku šablony ukazuje na vynechaný příběh;
    nahradí ji zástupný rejstřík (<xd:i>$index-instance</xd:i>).</xd:p></xd:desc></xd:doc>
  <xsl:template match="Document/Properties" mode="xidml:template-designmap">
    <xsl:copy copy-namespaces="no">
      <xsl:apply-templates select="@*, node()" mode="#current" />
      <xsl:if test="exists($index-instance) and empty(InstanceList)">
        <InstanceList><xsl:sequence select="$index-instance" /></InstanceList>
      </xsl:if>
    </xsl:copy>
  </xsl:template>

  <xsl:template match="Document/Properties/InstanceList" mode="xidml:template-designmap">
    <xsl:copy copy-namespaces="no">
      <xsl:apply-templates select="@*, node() except IndexInstanceType" mode="#current" />
      <xsl:sequence select="$index-instance" />
    </xsl:copy>
  </xsl:template>

  <xsl:template match="idPkg:Spread | Section | Index | Hyperlink | HyperlinkTextDestination
    | HyperlinkPageDestination | ParagraphDestination | Bookmark" mode="xidml:template-designmap" />

  <xsl:template match="idPkg:MasterSpread[not(following-sibling::idPkg:MasterSpread)]" mode="xidml:template-designmap">
    <xsl:next-match />
    <xsl:for-each select="distinct-values($pages/@n ! idf:spread-no(xs:integer(.)))">
      <idPkg:Spread src="{idf:spread-part(.)}" />
    </xsl:for-each>
    <xsl:call-template name="xidml:section" />
  </xsl:template>

  <xsl:template match="idPkg:Story | idPkg:BackingStory" mode="xidml:template-designmap">
    <xsl:if test="self::idPkg:BackingStory or @src = $template-story-parts">
      <xsl:next-match />
    </xsl:if>
    <xsl:if test=". is $story-anchor"><xsl:call-template name="xidml:story-references" /></xsl:if>
  </xsl:template>

  <xsl:template name="xidml:story-references">
    <xsl:for-each select="$stories">
      <idPkg:Story src="{idf:story-part(@id)}" />
    </xsl:for-each>
  </xsl:template>

  <!-- témata: 1. úroveň = rejstřík (kategorie), 2. = heslo, 3. = podheslo -->
  <xsl:template name="xidml:index-topics">
    <xsl:variable name="ix" select="$config/idc:indexes" />
    <xsl:if test="$ix">
      <Index Self="uIndex">
        <xsl:for-each select="$ix/idc:index">
          <xsl:variable name="title" select="string(@title)" />
          <!-- names through idf:topic-name: two colons in a topic name crash InDesign -->
          <Topic Self="{idf:topic-id($title)}" SortOrder="{position()}" Name="{idf:topic-name($title)}">
            <xsl:for-each-group select="$content//ict:idx[@index = current()/@id]" group-by="@entry">
              <Topic Self="{idf:topic-id(($title, current-grouping-key()))}"
                SortOrder="{(current-group()/@sort-as)[1] ! idf:topic-name(.)}"
                Name="{idf:topic-name(current-grouping-key())}">
                <xsl:for-each-group select="current-group()[@sub]" group-by="@sub">
                  <Topic Self="{idf:topic-id(($title, @entry, current-grouping-key()))}" SortOrder=""
                    Name="{idf:topic-name(current-grouping-key())}" />
                </xsl:for-each-group>
              </Topic>
            </xsl:for-each-group>
          </Topic>
        </xsl:for-each>
      </Index>
    </xsl:if>
  </xsl:template>

</xsl:stylesheet>
