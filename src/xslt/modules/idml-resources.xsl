<?xml version="1.0" encoding="UTF-8"?>
<!-- Zdroje IDML: Styles, Graphic, Fonts, Preferences, Tags, BackingStory, container. -->
<xsl:stylesheet version="3.0"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:idc="https://www.daliboris.cz/ns/idml/config"
  xmlns:xidml="https://www.daliboris.cz/ns/xproc/idml"
  xmlns:idf="https://www.daliboris.cz/ns/xslt/idml/functions"
  xmlns:xd="http://www.oxygenxml.com/ns/doc/xsl"
  xmlns:idPkg="http://ns.adobe.com/AdobeInDesign/idml/1.0/packaging"
  exclude-result-prefixes="#all">

  <!-- ===== container ===== -->
  <xsl:template name="xidml:container">
    <container xmlns="urn:oasis:names:tc:opendocument:xmlns:container" version="1.0">
      <rootfiles>
        <rootfile full-path="designmap.xml" media-type="text/xml" />
      </rootfiles>
    </container>
  </xsl:template>

  <!-- ===== Styles.xml ===== -->
  <xsl:template name="xidml:styles">
    <xsl:choose>
      <xsl:when test="$idml">
        <xsl:apply-templates select="idf:template-part('Resources/Styles.xml')" mode="xidml:template-styles" />
      </xsl:when>
      <xsl:otherwise><xsl:call-template name="xidml:config-styles" /></xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <xsl:template name="xidml:config-styles">
    <xsl:variable name="styles" select="$config/idc:styles" />
    <idPkg:Styles DOMVersion="{$dom-version}">
      <RootCharacterStyleGroup Self="uRootCharacterStyleGroup">
        <CharacterStyle Self="CharacterStyle/$ID/[No character style]" Name="$ID/[No character style]" />
        <xsl:apply-templates select="$styles/idc:character" mode="xidml:style" />
      </RootCharacterStyleGroup>
      <RootParagraphStyleGroup Self="uRootParagraphStyleGroup">
        <ParagraphStyle Self="ParagraphStyle/$ID/[No paragraph style]" Name="$ID/[No paragraph style]" />
        <xsl:if test="not($styles/idc:paragraph[@name = '$ID/NormalParagraphStyle'])">
          <xsl:variable name="default" as="element(idc:paragraph)">
            <idc:paragraph name="$ID/NormalParagraphStyle" PointSize="10" leading="12pt" />
          </xsl:variable>
          <xsl:apply-templates select="$default" mode="xidml:style" />
        </xsl:if>
        <xsl:apply-templates select="$styles/idc:paragraph" mode="xidml:style" />
      </RootParagraphStyleGroup>
      <RootObjectStyleGroup Self="uRootObjectStyleGroup">
        <ObjectStyle Self="ObjectStyle/$ID/[None]" Name="$ID/[None]" />
        <ObjectStyle Self="ObjectStyle/$ID/[Normal Graphics Frame]" Name="$ID/[Normal Graphics Frame]">
          <Properties><BasedOn type="string">$ID/[None]</BasedOn></Properties>
        </ObjectStyle>
        <ObjectStyle Self="ObjectStyle/$ID/[Normal Text Frame]" Name="$ID/[Normal Text Frame]"
          FillColor="Swatch/None" StrokeColor="Swatch/None" StrokeWeight="0">
          <Properties><BasedOn type="string">$ID/[None]</BasedOn></Properties>
        </ObjectStyle>
        <xsl:apply-templates select="$config/idc:marginalia" mode="xidml:object-style" />
      </RootObjectStyleGroup>
    </idPkg:Styles>
  </xsl:template>

  <!-- ===== Styles.xml of an IDML template ===== -->

  <xd:doc xml:lang="en"><xd:desc><xd:p>Identity transform of parts of the IDML template (modes
    <xd:i>xidml:template-styles</xd:i>, <xd:i>xidml:template-preferences</xd:i>,
    <xd:i>xidml:template-designmap</xd:i>) that does not copy namespaces inherited from the
    <xd:i>xidml:input</xd:i> wrapper.</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Identická transformace částí šablony IDML (režimy
    <xd:i>xidml:template-styles</xd:i>, <xd:i>xidml:template-preferences</xd:i>,
    <xd:i>xidml:template-designmap</xd:i>), která nekopíruje jmenné prostory zděděné z obalu
    <xd:i>xidml:input</xd:i>.</xd:p></xd:desc></xd:doc>
  <xsl:template match="node() | @*" mode="xidml:template-styles xidml:template-preferences xidml:template-designmap">
    <xsl:copy copy-namespaces="no">
      <xsl:apply-templates select="@*, node()" mode="#current" />
    </xsl:copy>
  </xsl:template>

  <xd:doc xml:lang="en"><xd:desc><xd:p>Styles defined in the configuration but missing in the IDML template
    are appended to the template's root style groups, so that configuration and template can be
    combined (e.g. the object style of marginalia).</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Styly definované v konfiguraci, které v šabloně IDML chybějí, se
    připojí na konec kořenových skupin stylů šablony, takže lze konfiguraci a šablonu kombinovat
    (např. styl objektu marginálií).</xd:p></xd:desc></xd:doc>
  <xsl:template match="RootParagraphStyleGroup | RootCharacterStyleGroup | RootObjectStyleGroup" mode="xidml:template-styles">
    <xsl:variable name="kind" select="replace(local-name(), '^Root(.*)Group$', '$1')" />
    <xsl:variable name="missing" select="(
      if ($kind = 'ParagraphStyle') then $config/idc:styles/idc:paragraph
      else if ($kind = 'CharacterStyle') then $config/idc:styles/idc:character
      else $config/idc:marginalia)[not(idf:has-style($kind, (@object-style, @name)[1]))]" />
    <xsl:copy copy-namespaces="no">
      <xsl:apply-templates select="@*, node()" mode="#current" />
      <xsl:apply-templates select="$missing[self::idc:paragraph or self::idc:character]" mode="xidml:style" />
      <xsl:apply-templates select="$missing[self::idc:marginalia]" mode="xidml:object-style" />
    </xsl:copy>
  </xsl:template>

  <xd:doc xml:lang="en"><xd:desc><xd:p>Does the IDML template define the style?</xd:p></xd:desc>
    <xd:param name="kind">ParagraphStyle, CharacterStyle or ObjectStyle.</xd:param>
    <xd:param name="name">Name of the style.</xd:param>
    <xd:return>True if the template has the style.</xd:return></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Definuje šablona IDML daný styl?</xd:p></xd:desc>
    <xd:param name="kind">ParagraphStyle, CharacterStyle nebo ObjectStyle.</xd:param>
    <xd:param name="name">Název stylu.</xd:param>
    <xd:return>Pravda, má-li šablona daný styl.</xd:return></xd:doc>
  <xsl:function name="idf:has-style" as="xs:boolean">
    <xsl:param name="kind" as="xs:string" />
    <xsl:param name="name" as="xs:string" />
    <xsl:variable name="defs" select="$style-defs[local-name() = $kind]" />
    <xsl:sequence select="exists($defs[@Self = ($kind || '/' || $name, $kind || '/' || replace($name, ':', '%3a')) or @Name = $name
      or replace(substring-after(@Self, $kind || '/'), '^.*%3a', '') = $name])" />
  </xsl:function>

  <xsl:template match="idc:paragraph" mode="xidml:style">
    <xsl:variable name="normal" select="@name = '$ID/NormalParagraphStyle'" />
    <ParagraphStyle Self="ParagraphStyle/{@name}" Name="{@name}">
      <xsl:if test="@next">
        <xsl:attribute name="NextStyle" select="'ParagraphStyle/' || @next" />
      </xsl:if>
      <xsl:if test="$normal and not(@AppliedLanguage)">
        <xsl:attribute name="AppliedLanguage" select="$language" />
      </xsl:if>
      <xsl:apply-templates select="@*[matches(local-name(), '^[A-Z]')]" mode="xidml:idml-attribute" />
      <Properties>
        <xsl:choose>
          <xsl:when test="$normal">
            <BasedOn type="string">$ID/[No paragraph style]</BasedOn>
          </xsl:when>
          <xsl:otherwise>
            <BasedOn type="object">ParagraphStyle/<xsl:value-of select="(@based-on, '$ID/NormalParagraphStyle')[1]" /></BasedOn>
          </xsl:otherwise>
        </xsl:choose>
        <xsl:apply-templates select="@leading" mode="xidml:properties" />
        <xsl:choose>
          <xsl:when test="@font"><AppliedFont type="string"><xsl:value-of select="@font" /></AppliedFont></xsl:when>
          <xsl:when test="$normal"><AppliedFont type="string"><xsl:value-of select="$font" /></AppliedFont></xsl:when>
        </xsl:choose>
        <xsl:if test="idc:tab">
          <TabList type="list">
            <xsl:for-each select="idc:tab">
              <ListItem type="record">
                <Alignment type="enumeration"><xsl:value-of select="(@align, 'LeftAlign')[1]" /></Alignment>
                <AlignmentCharacter type="string">.</AlignmentCharacter>
                <Leader type="string"><xsl:value-of select="@leader" /></Leader>
                <Position type="unit"><xsl:value-of
                  select="if (@position = 'text-width') then idf:n($TW) else idf:pt(@position)" /></Position>
              </ListItem>
            </xsl:for-each>
          </TabList>
        </xsl:if>
      </Properties>
    </ParagraphStyle>
  </xsl:template>

  <xsl:template match="idc:character" mode="xidml:style">
    <CharacterStyle Self="CharacterStyle/{@name}" Name="{@name}">
      <xsl:apply-templates select="@*[matches(local-name(), '^[A-Z]')]" mode="xidml:idml-attribute" />
      <Properties>
        <BasedOn type="string">$ID/[No character style]</BasedOn>
        <xsl:if test="@font"><AppliedFont type="string"><xsl:value-of select="@font" /></AppliedFont></xsl:if>
      </Properties>
    </CharacterStyle>
  </xsl:template>

  <xsl:template match="@leading" mode="xidml:properties">
    <xsl:choose>
      <xsl:when test=". = 'Auto'"><Leading type="enumeration">Auto</Leading></xsl:when>
      <xsl:otherwise><Leading type="unit"><xsl:value-of select="idf:pt(.)" /></Leading></xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <xsl:template match="@*" mode="xidml:idml-attribute">
    <xsl:attribute name="{local-name()}" select="idf:value(.)" />
  </xsl:template>

  <!-- ===== marginálie: styl objektu a ukotvení ===== -->
  <xsl:template match="idc:marginalia" mode="xidml:object-style">
    <ObjectStyle Self="ObjectStyle/{@object-style}" Name="{@object-style}" FillColor="Swatch/None"
      StrokeColor="Swatch/None" StrokeWeight="0" EnableFill="true" EnableStroke="true"
      EnableParagraphStyle="true" AppliedParagraphStyle="ParagraphStyle/{@paragraph-style}"
      EnableTextFrameGeneralOptions="true" EnableTextFrameAutoSizingOptions="true"
      EnableAnchoredObjectOptions="true">
      <Properties><BasedOn type="object">ObjectStyle/$ID/[Normal Text Frame]</BasedOn></Properties>
      <xsl:call-template name="xidml:marginal-frame-settings">
        <xsl:with-param name="m" select="." />
      </xsl:call-template>
    </ObjectStyle>
  </xsl:template>

  <xd:doc xml:lang="en"><xd:desc><xd:p>Frame options and anchoring of marginal frames, in the outside margin
    (<xd:i>@side="outside"</xd:i>, default) or in the inside margin (<xd:i>@side="inside"</xd:i>).</xd:p></xd:desc>
    <xd:param name="m">The marginalia definition.</xd:param></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Nastavení a ukotvení rámečků marginálií, na vnějším okraji
    (<xd:i>@side="outside"</xd:i>, výchozí), nebo na vnitřním okraji (<xd:i>@side="inside"</xd:i>).</xd:p></xd:desc>
    <xd:param name="m">Definice marginálií.</xd:param></xd:doc>
  <xsl:template name="xidml:marginal-frame-settings">
    <xsl:param name="m" as="element(idc:marginalia)" />
    <xsl:variable name="inside" select="$m/@side = 'inside'" />
    <xsl:variable name="fb" select="idf:pt(($m/@first-baseline, '7pt')[1])" />
    <TextFramePreference TextColumnCount="1" FirstBaselineOffset="FixedHeight"
      MinimumFirstBaselineOffset="{$fb}" AutoSizingType="HeightOnly"
      AutoSizingReferencePoint="TopCenterPoint" VerticalJustification="TopAlign" />
    <!-- With SpineRelative="true" InDesign applies the horizontal settings as written on a left (verso)
      page and mirrors them on a right (recto) page, and a positive AnchorXoffset moves the frame away
      from the margin it is aligned to (with LeftAlign to the left), not to the right (both observed in
      InDesign, 2026-11-28). So the frame's top-right corner sits the gap outside the left margin of the
      verso, and mirrored the gap outside the right margin of the recto: in the outside margin on both.
      In the inside margin the frame's top-left corner sits the gap outside the right margin of the verso
      (this was the first, wrong setting for the outside margin, which put the notes in the inside margin).
      PinPosition keeps the frame within the top/bottom column boundaries. -->
    <AnchoredObjectSetting AnchoredPosition="Anchored" SpineRelative="true" LockPosition="false"
      PinPosition="true"
      AnchorPoint="{if ($inside) then 'TopLeftAnchor' else 'TopRightAnchor'}"
      HorizontalAlignment="{if ($inside) then 'RightAlign' else 'LeftAlign'}" HorizontalReferencePoint="PageMargins"
      VerticalAlignment="TopAlign" VerticalReferencePoint="LineBaseline"
      AnchorXoffset="{idf:pt(($m/@gap, '5mm')[1])}" AnchorYoffset="{-$fb}" />
  </xsl:template>

  <!-- ===== Graphic.xml ===== -->
  <xsl:template name="xidml:graphic">
    <idPkg:Graphic DOMVersion="{$dom-version}">
      <Color Self="Color/Black" Model="Process" Space="CMYK" ColorValue="0 0 0 100" ColorOverride="Specialblack"
        AlternateSpace="NoAlternateColor" AlternateColorValue="" Name="Black" ColorEditable="false"
        ColorRemovable="false" Visible="true" SwatchCreatorID="7937" />
      <Color Self="Color/Paper" Model="Process" Space="CMYK" ColorValue="0 0 0 0" ColorOverride="Specialpaper"
        AlternateSpace="NoAlternateColor" AlternateColorValue="" Name="Paper" ColorEditable="true"
        ColorRemovable="false" Visible="true" SwatchCreatorID="7937" />
      <Color Self="Color/Registration" Model="Registration" Space="CMYK" ColorValue="100 100 100 100"
        ColorOverride="Specialregistration" AlternateSpace="NoAlternateColor" AlternateColorValue=""
        Name="Registration" ColorEditable="false" ColorRemovable="false" Visible="true" SwatchCreatorID="7937" />
      <!-- process colours of the configuration (idc:colors/idc:color), referred to as Color/<name> -->
      <xsl:for-each select="$config/idc:colors/idc:color">
        <Color Self="Color/{@name}" Model="Process" Space="CMYK" ColorValue="{normalize-space(@cmyk)}"
          ColorOverride="Normal" AlternateSpace="NoAlternateColor" AlternateColorValue="" Name="{@name}"
          ColorEditable="true" ColorRemovable="true" Visible="true" SwatchCreatorID="7937" />
      </xsl:for-each>
      <Swatch Self="Swatch/None" Name="None" ColorEditable="false" ColorRemovable="false" Visible="true"
        SwatchCreatorID="7937" />
      <StrokeStyle Self="StrokeStyle/$ID/Solid" Name="$ID/Solid" />
    </idPkg:Graphic>
  </xsl:template>

  <!-- ===== Fonts.xml (písma doplní InDesign) ===== -->
  <xsl:template name="xidml:fonts">
    <idPkg:Fonts DOMVersion="{$dom-version}" />
  </xsl:template>

  <!-- ===== Preferences.xml ===== -->
  <xsl:template name="xidml:preferences">
    <xsl:choose>
      <xsl:when test="$idml">
        <xsl:apply-templates select="$idml-prefs" mode="xidml:template-preferences" />
      </xsl:when>
      <xsl:otherwise><xsl:call-template name="xidml:config-preferences" /></xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <xd:doc xml:lang="en"><xd:desc><xd:p>Preferences of an IDML template: the page count is set to 1 and
    the smart text reflow settings of the configuration (<xd:i>idc:pagination/@smart-reflow</xd:i>) are
    applied. <xd:i>PagesPerDocument</xd:i> is not the number of pages of the document: InDesign first
    creates that many pages with the default master and appends the spreads of the IDML after them, so
    any value above 1 adds blank pages at the start (see docs/gotchas.md). InDesign itself writes 1.</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Předvolby šablony IDML: počet stran se nastaví na 1 a použije se
    nastavení inteligentního přeformátování textu z konfigurace (<xd:i>idc:pagination/@smart-reflow</xd:i>).
    <xd:i>PagesPerDocument</xd:i> není počet stran dokumentu: InDesign nejprve vytvoří tolik stran
    s výchozí vzorovou stranou a dvojstrany z IDML připojí za ně, takže každá hodnota nad 1 přidá na
    začátek prázdné strany (viz docs/gotchas.md). InDesign sám zapisuje 1.</xd:p></xd:desc></xd:doc>
  <xsl:template match="DocumentPreference/@PagesPerDocument" mode="xidml:template-preferences">
    <xsl:attribute name="PagesPerDocument" select="1" />
  </xsl:template>

  <xsl:template match="TextPreference" mode="xidml:template-preferences">
    <xsl:copy copy-namespaces="no">
      <xsl:apply-templates select="@*" mode="#current" />
      <xsl:sequence select="idf:smart-reflow-attributes()" />
      <xsl:apply-templates select="node()" mode="#current" />
    </xsl:copy>
  </xsl:template>

  <xsl:template match="idPkg:Preferences" mode="xidml:template-preferences">
    <xsl:copy copy-namespaces="no">
      <xsl:apply-templates select="@*, node()" mode="#current" />
      <xsl:if test="not(TextPreference) and exists(idf:smart-reflow-attributes())">
        <TextPreference><xsl:sequence select="idf:smart-reflow-attributes()" /></TextPreference>
      </xsl:if>
      <xsl:if test="not(IndexOptions) and exists(idf:index-options-attributes())">
        <IndexOptions><xsl:sequence select="idf:index-options-attributes()" /></IndexOptions>
      </xsl:if>
    </xsl:copy>
  </xsl:template>

  <xsl:template match="IndexOptions" mode="xidml:template-preferences">
    <xsl:copy copy-namespaces="no">
      <xsl:apply-templates select="@*" mode="#current" />
      <xsl:sequence select="idf:index-options-attributes()" />
      <xsl:apply-templates select="node()" mode="#current" />
    </xsl:copy>
  </xsl:template>

  <xd:doc xml:lang="en"><xd:desc><xd:p>Attributes of <xd:i>IndexOptions</xd:i>, the settings InDesign offers
    in Generate Index, when the configuration has <xd:i>idc:indexes</xd:i>: the same paragraph styles and
    separators as the placeholder index (level 1 = the index headings, <xd:i>@heading-style</xd:i>;
    level 2 = <xd:i>@level1-style</xd:i>; levels 3 and 4 = <xd:i>@level2-style</xd:i>; page numbers in
    <xd:i>@page-number-style</xd:i>), no title, no index
    section headings (the placeholder has none either). Without them InDesign proposes its own styles
    "Index Level 1" etc.</xd:p></xd:desc>
    <xd:return>The attributes, or nothing.</xd:return></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Atributy <xd:i>IndexOptions</xd:i>, nastavení, které InDesign nabídne
    v dialogu Generovat rejstřík, má-li konfigurace <xd:i>idc:indexes</xd:i>: stejné odstavcové styly
    a oddělovače jako zástupný rejstřík (úroveň 1 = nadpisy rejstříků, <xd:i>@heading-style</xd:i>;
    úroveň 2 = <xd:i>@level1-style</xd:i>; úrovně 3 a 4 = <xd:i>@level2-style</xd:i>; čísla stran
    v <xd:i>@page-number-style</xd:i>), bez nadpisu, bez
    nadpisů oddílů rejstříku (zástupná sazba je také nemá). Bez nich InDesign nabídne vlastní styly
    „Úroveň rejstříku 1“ atd.</xd:p></xd:desc>
    <xd:return>Atributy, nebo nic.</xd:return></xd:doc>
  <xsl:function name="idf:index-options-attributes" as="attribute()*">
    <xsl:variable name="ix" select="$config/idc:indexes" />
    <xsl:if test="$ix">
      <xsl:variable name="level2" select="($ix/@level2-style, $ix/@level1-style)[1]" />
      <xsl:attribute name="Title" select="''" />
      <xsl:attribute name="ReplaceExistingIndex" select="'true'" />
      <xsl:attribute name="IncludeBookDocuments" select="'false'" />
      <xsl:attribute name="IncludeHiddenEntries" select="'false'" />
      <xsl:attribute name="IndexFormat" select="'NestedFormat'" />
      <xsl:attribute name="IncludeSectionHeadings" select="'false'" />
      <xsl:attribute name="IncludeEmptyIndexSections" select="'false'" />
      <xsl:attribute name="Level1Style" select="idf:style-ref('ParagraphStyle', $ix/@heading-style)" />
      <xsl:attribute name="Level2Style" select="idf:style-ref('ParagraphStyle', $ix/@level1-style)" />
      <xsl:attribute name="Level3Style" select="idf:style-ref('ParagraphStyle', $level2)" />
      <xsl:attribute name="Level4Style" select="idf:style-ref('ParagraphStyle', $level2)" />
      <xsl:if test="$ix/@page-number-style">
        <xsl:attribute name="PageNumberStyle" select="idf:style-ref('CharacterStyle', $ix/@page-number-style)" />
      </xsl:if>
      <!-- as in the placeholder (idf:page-list): "entry, 12, 15" -->
      <xsl:attribute name="FollowingTopicSeparator" select="', '" />
      <xsl:attribute name="BetweenPageNumbersSeparator" select="', '" />
    </xsl:if>
  </xsl:function>

  <xd:doc xml:lang="en"><xd:desc><xd:p>Attributes of <xd:i>TextPreference</xd:i> for smart text reflow
    when <xd:i>idc:pagination/@smart-reflow="true"</xd:i>: pages are added at the end of a story that
    overflows and empty pages are deleted, which corrects the estimated page count in InDesign.</xd:p></xd:desc>
    <xd:return>The attributes, or nothing.</xd:return></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Atributy <xd:i>TextPreference</xd:i> pro inteligentní přeformátování
    textu při <xd:i>idc:pagination/@smart-reflow="true"</xd:i>: na konec přetékajícího příběhu se přidají
    stránky a prázdné stránky se odstraní, čímž InDesign opraví odhadnutý počet stran.</xd:p></xd:desc>
    <xd:return>Atributy, nebo nic.</xd:return></xd:doc>
  <xsl:function name="idf:smart-reflow-attributes" as="attribute()*">
    <xsl:if test="$config/idc:pagination/@smart-reflow = 'true'">
      <xsl:attribute name="SmartTextReflow" select="'true'" />
      <xsl:attribute name="AddPages" select="'EndOfStory'" />
      <xsl:attribute name="LimitToMasterTextFrames" select="'true'" />
      <xsl:attribute name="PreserveFacingPageSpreads" select="'false'" />
      <xsl:attribute name="DeleteEmptyPages" select="'true'" />
    </xsl:if>
  </xsl:function>

  <xsl:template name="xidml:config-preferences">
    <xsl:variable name="d" select="$config/idc:document" />
    <xsl:variable name="fn" select="$config/idc:footnotes" />
    <xsl:variable name="bleed" select="idf:pt(($d/@bleed, '0')[1])" />
    <idPkg:Preferences DOMVersion="{$dom-version}">
      <!-- PagesPerDocument="1": InDesign adds that many blank pages before the spreads of the IDML -->
      <DocumentPreference PageHeight="{$PH}" PageWidth="{$PW}" PagesPerDocument="1"
        FacingPages="{($d/@facing-pages, 'true')[1]}" DocumentBleedTopOffset="{$bleed}"
        DocumentBleedBottomOffset="{$bleed}" DocumentBleedInsideOrLeftOffset="0"
        DocumentBleedOutsideOrRightOffset="{$bleed}" DocumentBleedUniformSize="false"
        PageBinding="LeftToRight" ColumnDirection="Horizontal" Intent="PrintIntent" />
      <xsl:if test="$fn">
        <FootnoteOption FootnoteMarkerStyle="CharacterStyle/{$fn/@marker-style}"
          FootnoteTextStyle="ParagraphStyle/{$fn/@text-style}" RuleOn="{($fn/@rule, 'true')[1]}"
          RuleLineWeight="{idf:pt(($fn/@rule-weight, '0.5pt')[1])}"
          RuleWidth="{idf:pt(($fn/@rule-length, '20mm')[1])}"
          SpaceBetween="{idf:pt(($fn/@space-between, '0')[1])}" Spacer="{idf:pt(($fn/@spacer, '0')[1])}">
          <!-- the reference in the text is superscript (InDesign's "Apply Superscript"); written out,
               since a missing value need not mean the default when InDesign reads an IDML -->
          <Properties>
            <MarkerPositioning type="enumeration">SuperscriptMarker</MarkerPositioning>
          </Properties>
        </FootnoteOption>
      </xsl:if>
      <ViewPreference HorizontalMeasurementUnits="{($d/@units, 'Millimeters')[1]}"
        VerticalMeasurementUnits="{($d/@units, 'Millimeters')[1]}" />
      <xsl:sequence select="idf:margin-preference(1)" />
      <xsl:if test="$config/idc:baseline-grid">
        <GridPreference BaselineStart="{idf:pt($config/idc:baseline-grid/@start)}"
          BaselineDivision="{idf:pt($config/idc:baseline-grid/@increment)}" BaselineShown="false"
          BaselineGridRelativeOption="TopOfMarginOfBaselineGridRelativeOption" />
      </xsl:if>
      <xsl:if test="exists(idf:smart-reflow-attributes())">
        <TextPreference><xsl:sequence select="idf:smart-reflow-attributes()" /></TextPreference>
      </xsl:if>
      <xsl:if test="exists(idf:index-options-attributes())">
        <IndexOptions><xsl:sequence select="idf:index-options-attributes()" /></IndexOptions>
      </xsl:if>
    </idPkg:Preferences>
  </xsl:template>

  <!-- MarginPreference: Left = vnitřní, Right = vnější okraj (protilehlé strany) -->
  <xsl:function name="idf:margin-preference" as="element(MarginPreference)">
    <xsl:param name="cols" as="xs:integer" />
    <xsl:sequence select="idf:margin-preference($cols, idf:margins(()))" />
  </xsl:function>

  <xd:doc xml:lang="en"><xd:desc><xd:p>Margins and columns of a page.</xd:p></xd:desc>
    <xd:param name="cols">Number of columns.</xd:param>
    <xd:param name="m">Margins (see <xd:i>idf:margins</xd:i>).</xd:param></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Okraje a sloupce stránky.</xd:p></xd:desc>
    <xd:param name="cols">Počet sloupců.</xd:param>
    <xd:param name="m">Okraje (viz <xd:i>idf:margins</xd:i>).</xd:param></xd:doc>
  <xsl:function name="idf:margin-preference" as="element(MarginPreference)">
    <xsl:param name="cols" as="xs:integer" />
    <xsl:param name="m" as="map(*)" />
    <xsl:variable name="cw" select="($m?width - ($cols - 1) * $m?gutter) div $cols" />
    <xsl:variable name="positions" as="xs:decimal*"
      select="for $i in 0 to $cols - 1 return ($i * ($cw + $m?gutter), $i * ($cw + $m?gutter) + $cw)" />
    <MarginPreference ColumnCount="{$cols}" ColumnGutter="{$m?gutter}" Top="{$m?top}" Bottom="{$m?bottom}"
      Left="{$m?inside}" Right="{$m?outside}" ColumnDirection="Horizontal"
      ColumnsPositions="{string-join($positions ! idf:n(.), ' ')}" />
  </xsl:function>

  <!-- ===== XML ===== -->
  <xsl:template name="xidml:tags">
    <idPkg:Tags DOMVersion="{$dom-version}">
      <XMLTag Self="XMLTag/Root" Name="Root">
        <Properties><TagColor type="enumeration">LightBlue</TagColor></Properties>
      </XMLTag>
    </idPkg:Tags>
  </xsl:template>

  <xsl:template name="xidml:backing-story">
    <idPkg:BackingStory DOMVersion="{$dom-version}">
      <XmlStory Self="uBackingStory" AppliedTOCStyle="n" TrackChanges="false">
        <ParagraphStyleRange AppliedParagraphStyle="ParagraphStyle/$ID/NormalParagraphStyle">
          <CharacterStyleRange AppliedCharacterStyle="{$NOCS}" />
        </ParagraphStyleRange>
      </XmlStory>
    </idPkg:BackingStory>
  </xsl:template>

</xsl:stylesheet>
