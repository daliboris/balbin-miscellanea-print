<?xml version="1.0" encoding="UTF-8"?>
<!--
  Konfigurace (+ obsah) → balíček částí IDML (xidml:package).
  Vstup:  /xidml:input (idc:template + ict:content) z kroku xidml:prepare-input,
          nebo samotný /idc:template (obsah se načte z @content).
  Výstup: <xidml:package><xidml:part name="…" content-type="…">…</xidml:part>…</xidml:package>
-->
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

  <xsl:include href="modules/idml-functions.xsl" />
  <xsl:include href="modules/idml-resources.xsl" />
  <xsl:include href="modules/idml-stories.xsl" />
  <xsl:include href="modules/idml-spreads.xsl" />
  <xsl:include href="modules/idml-designmap.xsl" />

  <xsl:output method="xml" encoding="UTF-8" indent="no" />

  <!-- ===== vstupy ===== -->
  <xsl:variable name="config" as="element(idc:template)"
    select="(/xidml:input/idc:template, /idc:template)[1]" />
  <xsl:variable name="content" as="element(ict:content)?"
    select="(/xidml:input/ict:content,
             if ($config/@content) then doc(resolve-uri($config/@content, base-uri($config)))/ict:content else ())[1]" />

  <xd:doc xml:lang="en">
    <xd:desc><xd:p>Parts of the IDML template (<xd:i>xidml:idml</xd:i> made by the step
      <xd:i>xidml:read-idml</xd:i>), empty when the template is defined by the configuration alone.
      With a template, styles, masters, page geometry and preferences come from it.</xd:p></xd:desc>
  </xd:doc>
  <xd:doc xml:lang="cs">
    <xd:desc><xd:p>Části šablony IDML (<xd:i>xidml:idml</xd:i> z kroku <xd:i>xidml:read-idml</xd:i>);
      prázdné, je-li šablona určena jen konfigurací. Se šablonou se z ní berou styly, vzorové strany,
      geometrie stránky a předvolby.</xd:p></xd:desc>
  </xd:doc>
  <xsl:variable name="idml" as="element(xidml:idml)?" select="/xidml:input/xidml:idml" />

  <xd:doc xml:lang="en"><xd:desc><xd:p>Root element of a template part given by its path in the archive.</xd:p></xd:desc>
    <xd:param name="name">Path of the part, e.g. <xd:i>Resources/Styles.xml</xd:i>.</xd:param>
    <xd:return>The root element of the part, if the template has it.</xd:return></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Kořenový prvek části šablony podle cesty v archivu.</xd:p></xd:desc>
    <xd:param name="name">Cesta části, např. <xd:i>Resources/Styles.xml</xd:i>.</xd:param>
    <xd:return>Kořenový prvek části, má-li ji šablona.</xd:return></xd:doc>
  <xsl:function name="idf:template-part" as="element()?">
    <xsl:param name="name" as="xs:string" />
    <xsl:sequence select="$idml/xidml:part[@name = $name]/*" />
  </xsl:function>

  <xsl:variable name="idml-prefs" as="element()?" select="idf:template-part('Resources/Preferences.xml')" />
  <xsl:variable name="idml-designmap" as="element()?" select="idf:template-part('designmap.xml')" />

  <xd:doc xml:lang="en"><xd:desc><xd:p>Style definitions of the IDML template, looked up by
    <xd:i>idf:style-ref</xd:i>.</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Definice stylů šablony IDML, v nichž hledá
    <xd:i>idf:style-ref</xd:i>.</xd:p></xd:desc></xd:doc>
  <xsl:variable name="style-defs" as="element()*"
    select="idf:template-part('Resources/Styles.xml')//(ParagraphStyle | CharacterStyle | ObjectStyle)" />

  <!-- ===== dokument ===== -->
  <xsl:param name="dom-version" as="xs:string"
    select="string(($config/idc:document/@dom-version, $idml-designmap/@DOMVersion, '8.0')[1])" />
  <xsl:variable name="language" as="xs:string" select="string(($config/idc:document/@language, '$ID/Czech')[1])" />
  <xsl:variable name="font" as="xs:string" select="string(($config/idc:document/@font, 'Libertinus Serif')[1])" />
  <xsl:variable name="NOCS" as="xs:string" select="'CharacterStyle/$ID/[No character style]'" />

  <!-- ===== geometrie (body) ===== -->
  <!-- with an IDML template the geometry comes from its document preferences (values in points) -->
  <xsl:variable name="idml-margins" as="element()?" select="$idml-prefs/MarginPreference" />
  <xsl:variable name="PW" select="idf:pt(if ($idml) then $idml-prefs/DocumentPreference/@PageWidth else $config/idc:document/@width)" />
  <xsl:variable name="PH" select="idf:pt(if ($idml) then $idml-prefs/DocumentPreference/@PageHeight else $config/idc:document/@height)" />
  <xsl:variable name="HY" select="$PH div 2" />
  <xsl:variable name="M-top" select="idf:pt(if ($idml) then $idml-margins/@Top else $config/idc:margins/@top)" />
  <xsl:variable name="M-bottom" select="idf:pt(if ($idml) then $idml-margins/@Bottom else $config/idc:margins/@bottom)" />
  <xsl:variable name="M-inside" select="idf:pt(if ($idml) then $idml-margins/@Left else $config/idc:margins/@inside)" />
  <xsl:variable name="M-outside" select="idf:pt(if ($idml) then $idml-margins/@Right else $config/idc:margins/@outside)" />
  <xsl:variable name="gutter" select="idf:pt(if ($idml) then ($idml-margins/@ColumnGutter, '12')[1] else ($config/idc:margins/@gutter, '5mm')[1])" />
  <xsl:variable name="TW" select="$PW - $M-inside - $M-outside" />
  <xsl:variable name="TH" select="$PH - $M-top - $M-bottom" />
  <xsl:variable name="T-top" select="-$HY + $M-top" />
  <xsl:variable name="T-bottom" select="-$HY + $M-top + $TH" />

  <!-- ===== stránky a oddíly ===== -->
  <!-- masters defined by the configuration; with an IDML template its masters are used instead -->
  <xsl:variable name="masters" as="element(idc:master)*" select="if ($idml) then () else $config/idc:masters/idc:master" />

  <xd:doc xml:lang="en"><xd:desc><xd:p>Master spread parts generated from the configuration
    (<xd:i>idPkg:MasterSpread</xd:i>).</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Části vzorových dvojstran vytvořené z konfigurace
    (<xd:i>idPkg:MasterSpread</xd:i>).</xd:p></xd:desc></xd:doc>
  <xsl:variable name="config-master-spreads" as="element()*">
    <xsl:apply-templates select="$masters" mode="xidml:master-spread" />
  </xsl:variable>

  <xd:doc xml:lang="en"><xd:desc><xd:p>All master spreads (<xd:i>MasterSpread</xd:i>), from the IDML
    template or generated from the configuration. Document pages and their text frames are derived
    from them (see <xd:i>idml-spreads.xsl</xd:i>).</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Všechny vzorové dvojstrany (<xd:i>MasterSpread</xd:i>) ze šablony
    IDML nebo vytvořené z konfigurace. Odvozují se z nich stránky dokumentu a jejich textové rámečky
    (viz <xd:i>idml-spreads.xsl</xd:i>).</xd:p></xd:desc></xd:doc>
  <xsl:variable name="master-spreads" as="element(MasterSpread)*" select="
    if ($idml)
    then $idml/xidml:part[starts-with(@name, 'MasterSpreads/')]/*/MasterSpread
    else $config-master-spreads/MasterSpread" />

  <xd:doc xml:lang="en"><xd:desc><xd:p>Layer for generated page items: the active (else the first) layer
    of the IDML template, or the layer generated from the configuration.</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Vrstva pro vytvořené objekty: aktivní (jinak první) vrstva šablony
    IDML, nebo vrstva vytvořená z konfigurace.</xd:p></xd:desc></xd:doc>
  <xsl:variable name="layer-id" as="xs:string" select="string(if ($idml)
    then ($idml-designmap/@ActiveLayer[. = $idml-designmap/Layer/@Self], $idml-designmap/Layer[1]/@Self, 'uLayer')[1]
    else 'uLayer')" />

  <!-- <page n side section k master blank/> -->
  <xsl:variable name="pages" as="element(page)*">
    <xsl:iterate select="$content/ict:section">
      <xsl:param name="next" as="xs:integer" select="1" />
      <xsl:variable name="section" select="." />
      <xsl:variable name="sec-no" select="count(preceding-sibling::ict:section) + 1" />
      <xsl:variable name="pad" as="xs:integer"
        select="if ((@start, 'recto')[1] = 'recto' and $next mod 2 = 0) then 1 else 0" />
      <xsl:variable name="master" as="xs:string" select="string(($section/@master, $master-spreads[1]/@NamePrefix)[1])" />
      <!-- without @pages the number of pages is estimated from the amount of text -->
      <xsl:variable name="count" as="xs:integer"
        select="if (@pages) then xs:integer(@pages) else idf:estimate-pages(., $master)" />
      <xsl:if test="$pad = 1">
        <page n="{$next}" side="L" section="0" k="0" master="" blank="true" />
      </xsl:if>
      <xsl:for-each select="1 to $count">
        <xsl:variable name="n" select="$next + $pad + . - 1" />
        <page n="{$n}" side="{if ($n mod 2 = 1) then 'R' else 'L'}" section="{$sec-no}" k="{.}"
          master="{$master}" />
      </xsl:for-each>
      <xsl:next-iteration>
        <xsl:with-param name="next" select="$next + $pad + $count" />
      </xsl:next-iteration>
    </xsl:iterate>
  </xsl:variable>

  <!-- ===== hlavní šablona ===== -->
  <xsl:template match="/">
    <xidml:package dom-version="{$dom-version}" pages="{count($pages)}">
      <xidml:part name="mimetype" content-type="text/plain">application/vnd.adobe.indesign-idml-package</xidml:part>
      <xsl:choose>
        <xsl:when test="$idml"><xsl:call-template name="xidml:template-parts" /></xsl:when>
        <xsl:otherwise><xsl:call-template name="xidml:config-parts" /></xsl:otherwise>
      </xsl:choose>
      <xsl:for-each-group select="$pages" group-by="idf:spread-no(xs:integer(@n))">
        <xsl:call-template name="xidml:part">
          <xsl:with-param name="name" select="idf:spread-part(current-grouping-key())" />
          <xsl:with-param name="nodes">
            <xsl:call-template name="xidml:spread">
              <xsl:with-param name="no" select="current-grouping-key()" />
              <xsl:with-param name="spread-pages" select="current-group()" />
            </xsl:call-template>
          </xsl:with-param>
        </xsl:call-template>
      </xsl:for-each-group>
      <xsl:for-each select="$stories">
        <xsl:call-template name="xidml:part">
          <xsl:with-param name="name" select="idf:story-part(@id)" />
          <xsl:with-param name="nodes"><xsl:apply-templates select="." mode="xidml:story-part" /></xsl:with-param>
        </xsl:call-template>
      </xsl:for-each>
    </xidml:package>
  </xsl:template>

  <xd:doc xml:lang="en"><xd:desc><xd:p>Parts of a package whose template is defined by the configuration
    alone: everything is generated.</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Části balíčku, jehož šablonu určuje jen konfigurace: vše se
    vytváří.</xd:p></xd:desc></xd:doc>
  <xsl:template name="xidml:config-parts">
      <xsl:call-template name="xidml:part">
        <xsl:with-param name="name" select="'META-INF/container.xml'" />
        <xsl:with-param name="nodes"><xsl:call-template name="xidml:container" /></xsl:with-param>
      </xsl:call-template>
      <xsl:call-template name="xidml:part">
        <xsl:with-param name="name" select="'designmap.xml'" />
        <xsl:with-param name="nodes"><xsl:call-template name="xidml:designmap" /></xsl:with-param>
      </xsl:call-template>
      <xsl:call-template name="xidml:part">
        <xsl:with-param name="name" select="'Resources/Graphic.xml'" />
        <xsl:with-param name="nodes"><xsl:call-template name="xidml:graphic" /></xsl:with-param>
      </xsl:call-template>
      <xsl:call-template name="xidml:part">
        <xsl:with-param name="name" select="'Resources/Fonts.xml'" />
        <xsl:with-param name="nodes"><xsl:call-template name="xidml:fonts" /></xsl:with-param>
      </xsl:call-template>
      <xsl:call-template name="xidml:part">
        <xsl:with-param name="name" select="'Resources/Styles.xml'" />
        <xsl:with-param name="nodes"><xsl:call-template name="xidml:styles" /></xsl:with-param>
      </xsl:call-template>
      <xsl:call-template name="xidml:part">
        <xsl:with-param name="name" select="'Resources/Preferences.xml'" />
        <xsl:with-param name="nodes"><xsl:call-template name="xidml:preferences" /></xsl:with-param>
      </xsl:call-template>
      <xsl:call-template name="xidml:part">
        <xsl:with-param name="name" select="'XML/Tags.xml'" />
        <xsl:with-param name="nodes"><xsl:call-template name="xidml:tags" /></xsl:with-param>
      </xsl:call-template>
      <xsl:call-template name="xidml:part">
        <xsl:with-param name="name" select="'XML/BackingStory.xml'" />
        <xsl:with-param name="nodes"><xsl:call-template name="xidml:backing-story" /></xsl:with-param>
      </xsl:call-template>
      <xsl:for-each select="$masters">
        <xsl:variable name="pos" select="position()" />
        <xsl:call-template name="xidml:part">
          <xsl:with-param name="name" select="idf:master-part(.)" />
          <xsl:with-param name="nodes" select="$config-master-spreads[$pos]" />
        </xsl:call-template>
      </xsl:for-each>
  </xsl:template>

  <xd:doc xml:lang="en"><xd:desc>
    <xd:p>Parts of a package built on an IDML template:</xd:p>
    <xd:ul>
      <xd:li><xd:i>designmap.xml</xd:i>, <xd:i>Resources/Styles.xml</xd:i> and
        <xd:i>Resources/Preferences.xml</xd:i> are the template's, adapted
        (<xd:i>idml-designmap.xsl</xd:i>, <xd:i>idml-resources.xsl</xd:i>);</xd:li>
      <xd:li>document spreads (<xd:i>Spreads/</xd:i>) and stories not placed on master spreads are
        dropped: they are replaced by the generated ones;</xd:li>
      <xd:li>all other parts (master spreads and their stories, graphics, fonts, XML, META-INF) are
        copied unchanged.</xd:li>
    </xd:ul>
  </xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc>
    <xd:p>Části balíčku postaveného na šabloně IDML:</xd:p>
    <xd:ul>
      <xd:li><xd:i>designmap.xml</xd:i>, <xd:i>Resources/Styles.xml</xd:i> a
        <xd:i>Resources/Preferences.xml</xd:i> se převezmou ze šablony a upraví
        (<xd:i>idml-designmap.xsl</xd:i>, <xd:i>idml-resources.xsl</xd:i>);</xd:li>
      <xd:li>dvojstrany dokumentu (<xd:i>Spreads/</xd:i>) a příběhy, které nejsou na vzorových
        dvojstranách, se vynechají: nahradí je vytvořené;</xd:li>
      <xd:li>ostatní části (vzorové dvojstrany a jejich příběhy, grafika, písma, XML, META-INF) se
        zkopírují beze změny.</xd:li>
    </xd:ul>
  </xd:desc></xd:doc>
  <xsl:template name="xidml:template-parts">
    <xsl:call-template name="xidml:part">
      <xsl:with-param name="name" select="'designmap.xml'" />
      <xsl:with-param name="nodes"><xsl:call-template name="xidml:designmap" /></xsl:with-param>
    </xsl:call-template>
    <xsl:call-template name="xidml:part">
      <xsl:with-param name="name" select="'Resources/Styles.xml'" />
      <xsl:with-param name="nodes"><xsl:call-template name="xidml:styles" /></xsl:with-param>
    </xsl:call-template>
    <xsl:call-template name="xidml:part">
      <xsl:with-param name="name" select="'Resources/Preferences.xml'" />
      <xsl:with-param name="nodes"><xsl:call-template name="xidml:preferences" /></xsl:with-param>
    </xsl:call-template>
    <xsl:for-each select="$idml/xidml:part[not(@name = ('mimetype', 'designmap.xml', 'Resources/Styles.xml',
      'Resources/Preferences.xml'))][not(starts-with(@name, 'Spreads/'))]
      [not(starts-with(@name, 'Stories/')) or */Story/@Self = $template-story-ids]">
      <xsl:call-template name="xidml:part">
        <xsl:with-param name="name" select="string(@name)" />
        <!-- copy-namespaces="no" drops xmlns:xidml inherited from the xidml:input wrapper -->
        <xsl:with-param name="nodes"><xsl:copy-of select="node()" copy-namespaces="no" /></xsl:with-param>
      </xsl:call-template>
    </xsl:for-each>
  </xsl:template>

  <xd:doc xml:lang="en"><xd:desc><xd:p>Stories of the IDML template that are kept: those placed in text
    frames of master spreads (running heads, folios, primary text frames).</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Příběhy šablony IDML, které se ponechají: ty, které jsou
    v textových rámečcích vzorových dvojstran (živá záhlaví, folia, primární textové rámečky).</xd:p></xd:desc></xd:doc>
  <xsl:variable name="template-story-ids" as="xs:string*"
    select="distinct-values($master-spreads//TextFrame/@ParentStory)" />

  <xsl:template name="xidml:part">
    <xsl:param name="name" as="xs:string" />
    <xsl:param name="nodes" as="node()*" />
    <xidml:part name="{$name}" content-type="application/xml" xsl:inherit-namespaces="no">
      <xsl:sequence select="$nodes" />
    </xidml:part>
  </xsl:template>

</xsl:stylesheet>
