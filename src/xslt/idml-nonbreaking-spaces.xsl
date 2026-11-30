<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="3.0"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:map="http://www.w3.org/2005/xpath-functions/map"
  xmlns:xidml="https://www.daliboris.cz/ns/xproc/idml"
  xmlns:nbsp="https://www.daliboris.cz/ns/xslt/idml/nbsp"
  xmlns:xd="http://www.oxygenxml.com/ns/doc/xsl"
  exclude-result-prefixes="#all">

  <xd:doc scope="stylesheet" xml:lang="en">
    <xd:desc>
      <xd:p>Replaces the ordinary space (U+0020) after a one-letter word (by default the Czech prepositions and
        conjunctions a, i, k, o, s, u, v, z, in either case) with a no-break space (U+00A0) in the stories of an
        IDML document, so that the word is not left at the end of a line.</xd:p>
      <xd:p>Input: a document whose root (<xd:i>xidml:idml</xd:i>, <xd:i>xidml:package</xd:i>) holds the IDML parts
        as <xd:i>xidml:part name="path in the zip"</xd:i>. Only the parts <xd:i>Stories/*.xml</xd:i> are changed;
        <xd:i>Resources/Styles.xml</xd:i>, if present, gives the languages of the styles. Everything else is
        copied.</xd:p>
      <xd:p>Only text in one of <xd:i>$languages</xd:i> is changed. The language of a text is that of its
        character style range (local <xd:i>AppliedLanguage</xd:i>, then its character style), then of its paragraph
        style range (local, then its paragraph style); styles inherit it along <xd:i>BasedOn</xd:i>. When none of them
        sets a language, <xd:i>$default-language</xd:i> applies.</xd:p>
      <xd:p>Words are recognised across the elements of a paragraph: style ranges, <xd:i>Content</xd:i> elements and
        index markers (<xd:i>PageReference</xd:i>) do not break a word; a paragraph end (<xd:i>Br</xd:i>), a processing
        instruction (special characters such as <xd:i>&lt;?ACE 4?&gt;</xd:i>), a footnote, an anchored frame or a table
        count as a non-letter. The text of footnotes and table cells is processed on its own.</xd:p>
    </xd:desc>
  </xd:doc>
  <xd:doc scope="stylesheet" xml:lang="cs">
    <xd:desc>
      <xd:p>Nahradí v příbězích dokumentu IDML obyčejnou mezeru (U+0020) za jednopísmenným slovem (výchozí jsou české
        předložky a spojky a, i, k, o, s, u, v, z, malé i velké) pevnou mezerou (U+00A0), aby slovo nezůstalo na konci
        řádku.</xd:p>
      <xd:p>Vstup: dokument, jehož kořen (<xd:i>xidml:idml</xd:i>, <xd:i>xidml:package</xd:i>) obsahuje části IDML jako
        <xd:i>xidml:part name="cesta v zipu"</xd:i>. Mění se jen části <xd:i>Stories/*.xml</xd:i>; z části
        <xd:i>Resources/Styles.xml</xd:i>, je-li přítomna, se zjišťuje jazyk stylů. Vše ostatní se kopíruje.</xd:p>
      <xd:p>Mění se jen text v některém z jazyků <xd:i>$languages</xd:i>. Jazyk textu určuje úsek znakového stylu
        (místní <xd:i>AppliedLanguage</xd:i>, pak jeho znakový styl), potom úsek odstavcového stylu (místní, pak jeho
        odstavcový styl); styly jazyk dědí přes <xd:i>BasedOn</xd:i>. Neurčí-li jazyk nic z toho, platí
        <xd:i>$default-language</xd:i>.</xd:p>
      <xd:p>Slova se rozpoznávají přes hranice prvků odstavce: úseky stylů, prvky <xd:i>Content</xd:i> a rejstříkové
        značky (<xd:i>PageReference</xd:i>) slovo nepřerušují; konec odstavce (<xd:i>Br</xd:i>), instrukce pro
        zpracování (zvláštní znaky jako <xd:i>&lt;?ACE 4?&gt;</xd:i>), poznámka pod čarou, ukotvený rámeček nebo
        tabulka se počítají jako nepísmeno. Text poznámek pod čarou a buněk tabulek se zpracovává samostatně.</xd:p>
    </xd:desc>
  </xd:doc>

  <xsl:mode on-no-match="shallow-copy" />

  <xd:doc xml:lang="en"><xd:desc><xd:p>InDesign languages (values of <xd:i>AppliedLanguage</xd:i>) whose text is
    changed.</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Jazyky InDesignu (hodnoty <xd:i>AppliedLanguage</xd:i>), jejichž text se
    mění.</xd:p></xd:desc></xd:doc>
  <xsl:param name="languages" as="xs:string*" select="'$ID/Czech'" />

  <xd:doc xml:lang="en"><xd:desc><xd:p>Language of a text for which neither the style ranges nor the styles set one
    (e.g. without <xd:i>Resources/Styles.xml</xd:i>).</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Jazyk textu, u něhož ho neurčují úseky ani styly (např. bez
    <xd:i>Resources/Styles.xml</xd:i>).</xd:p></xd:desc></xd:doc>
  <xsl:param name="default-language" as="xs:string" select="'$ID/Czech'" />

  <xd:doc xml:lang="en"><xd:desc><xd:p>The one-letter words, as the content of a regular expression character class
    (e.g. <xd:i>aikosuvzAIKOSUVZ</xd:i>).</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Jednopísmenná slova jako obsah třídy znaků regulárního výrazu (např.
    <xd:i>aikosuvzAIKOSUVZ</xd:i>).</xd:p></xd:desc></xd:doc>
  <xsl:param name="letters" as="xs:string" select="'aikosuvzAIKOSUVZ'" />

  <xd:doc xml:lang="en"><xd:desc><xd:p>A one-letter word at the start of the string or after a character that is
    not a letter, combining mark or digit, followed by a space.</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Jednopísmenné slovo na začátku řetězce nebo za znakem, který není písmeno,
    kombinující znaménko ani číslice, následované mezerou.</xd:p></xd:desc></xd:doc>
  <xsl:variable name="pattern" as="xs:string" select="'(^|[^\p{L}\p{M}\p{N}])([' || $letters || ']) '" />

  <xd:doc xml:lang="en"><xd:desc><xd:p>Style definitions (empty without <xd:i>Resources/Styles.xml</xd:i>).</xd:p>
    </xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Definice stylů (bez <xd:i>Resources/Styles.xml</xd:i> prázdné).</xd:p>
    </xd:desc></xd:doc>
  <xsl:variable name="styles" as="element()*"
    select="/*/xidml:part[@name = 'Resources/Styles.xml']//(ParagraphStyle | CharacterStyle)" />

  <xd:doc xml:lang="en"><xd:desc><xd:p>The text containers whose text runs on: stories, footnotes, notes, table
    cells.</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Kontejnery souvislého textu: příběhy, poznámky pod čarou, poznámky, buňky
    tabulek.</xd:p></xd:desc></xd:doc>
  <xsl:variable name="containers" as="element()*"
    select="/*/xidml:part[starts-with(@name, 'Stories/')]//(Story | Footnote | Note | Cell)" />

  <xd:doc xml:lang="en"><xd:desc><xd:p>New values of the changed text nodes of <xd:i>Content</xd:i>, keyed by
    <xd:i>generate-id()</xd:i>. Each container is walked in document order, carrying the last two characters of the
    preceding text, so that a word split between elements is recognised.</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Nové hodnoty změněných textových uzlů <xd:i>Content</xd:i> podle
    <xd:i>generate-id()</xd:i>. Každý kontejner se prochází v pořadí dokumentu a nese si poslední dva znaky
    předchozího textu, aby se rozpoznalo i slovo rozdělené mezi prvky.</xd:p></xd:desc></xd:doc>
  <xsl:variable name="changes" as="map(xs:string, xs:string)">
    <xsl:map>
      <xsl:for-each select="$containers">
        <xsl:variable name="container" select="." />
        <!-- items of this container only: text, and the elements that break a word; text of nested containers is left to them -->
        <xsl:iterate select="descendant::node()[self::text()[parent::Content] or self::processing-instruction()
          or self::Br or self::Footnote or self::Note or self::Table or self::TextFrame or self::Rectangle
          or self::Oval or self::Polygon or self::GraphicLine or self::Group or self::TextVariableInstance]
          [ancestor::*[self::Story or self::Footnote or self::Note or self::Cell][1] is $container]">
          <xsl:param name="previous" as="xs:string" select="''" />
          <xsl:choose>
            <xsl:when test="self::text()">
              <xsl:variable name="text" as="xs:string" select="$previous || ." />
              <xsl:if test="nbsp:language(parent::Content) = $languages">
                <!-- the space keeps its length, so the prefix taken from the previous text can be cut off again -->
                <xsl:variable name="new" as="xs:string"
                  select="substring(nbsp:replace($text), string-length($previous) + 1)" />
                <xsl:if test="$new ne string(.)">
                  <xsl:map-entry key="generate-id(.)" select="$new" />
                </xsl:if>
              </xsl:if>
              <xsl:next-iteration>
                <xsl:with-param name="previous" select="substring($text, string-length($text) - 1)" />
              </xsl:next-iteration>
            </xsl:when>
            <xsl:otherwise>
              <!-- a break: the next text starts as at the beginning of a paragraph -->
              <xsl:next-iteration>
                <xsl:with-param name="previous" select="''" />
              </xsl:next-iteration>
            </xsl:otherwise>
          </xsl:choose>
        </xsl:iterate>
      </xsl:for-each>
    </xsl:map>
  </xsl:variable>

  <xd:doc xml:lang="en"><xd:desc><xd:p>Text of a <xd:i>Content</xd:i> element: the changed value, if
    any.</xd:p></xd:desc></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Text prvku <xd:i>Content</xd:i>: změněná hodnota, pokud
    existuje.</xd:p></xd:desc></xd:doc>
  <xsl:template match="Content/text()">
    <xsl:value-of select="($changes(generate-id(.)), .)[1]" />
  </xsl:template>

  <xd:doc xml:lang="en"><xd:desc><xd:p>Replaces the space after each one-letter word with a no-break space. Two
    passes: a match consumes the space that a following one-letter word needs as its left boundary
    (<xd:i>a v Praze</xd:i>).</xd:p></xd:desc>
    <xd:param name="text">The text.</xd:param>
    <xd:return>The text with no-break spaces.</xd:return></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Nahradí mezeru za každým jednopísmenným slovem pevnou mezerou. Ve dvou
    průchodech: shoda spotřebuje mezeru, kterou následující jednopísmenné slovo potřebuje jako levou hranici
    (<xd:i>a v Praze</xd:i>).</xd:p></xd:desc>
    <xd:param name="text">Text.</xd:param>
    <xd:return>Text s pevnými mezerami.</xd:return></xd:doc>
  <xsl:function name="nbsp:replace" as="xs:string">
    <xsl:param name="text" as="xs:string" />
    <xsl:sequence select="$text => replace($pattern, '$1$2&#xA0;') => replace($pattern, '$1$2&#xA0;')" />
  </xsl:function>

  <xd:doc xml:lang="en"><xd:desc><xd:p>Language of the text of a <xd:i>Content</xd:i> element.</xd:p></xd:desc>
    <xd:param name="content">The Content element.</xd:param>
    <xd:return>The value of <xd:i>AppliedLanguage</xd:i> that applies, else
      <xd:i>$default-language</xd:i>.</xd:return></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Jazyk textu prvku <xd:i>Content</xd:i>.</xd:p></xd:desc>
    <xd:param name="content">Prvek Content.</xd:param>
    <xd:return>Platná hodnota <xd:i>AppliedLanguage</xd:i>, jinak
      <xd:i>$default-language</xd:i>.</xd:return></xd:doc>
  <xsl:function name="nbsp:language" as="xs:string">
    <xsl:param name="content" as="element(Content)" />
    <xsl:variable name="csr" select="$content/ancestor::CharacterStyleRange[1]" />
    <xsl:variable name="psr" select="$content/ancestor::ParagraphStyleRange[1]" />
    <xsl:sequence select="string((
      $csr/@AppliedLanguage,
      nbsp:style-language('CharacterStyle', $csr/@AppliedCharacterStyle),
      $psr/@AppliedLanguage,
      nbsp:style-language('ParagraphStyle', ($psr/@AppliedParagraphStyle, 'ParagraphStyle/$ID/NormalParagraphStyle')[1]),
      $default-language)[1])" />
  </xsl:function>

  <xd:doc xml:lang="en"><xd:desc><xd:p>Language of a style, inherited along <xd:i>BasedOn</xd:i>.</xd:p></xd:desc>
    <xd:param name="kind">ParagraphStyle or CharacterStyle.</xd:param>
    <xd:param name="self">The id of the style (<xd:i>Self</xd:i>), may be empty.</xd:param>
    <xd:return>The value of <xd:i>AppliedLanguage</xd:i>, or empty if neither the style nor its ancestors set it
      or the style is unknown.</xd:return></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Jazyk stylu, zděděný přes <xd:i>BasedOn</xd:i>.</xd:p></xd:desc>
    <xd:param name="kind">ParagraphStyle nebo CharacterStyle.</xd:param>
    <xd:param name="self">Identifikátor stylu (<xd:i>Self</xd:i>), může být prázdný.</xd:param>
    <xd:return>Hodnota <xd:i>AppliedLanguage</xd:i>, nebo prázdná, neurčuje-li ji styl ani jeho předkové nebo
      je-li styl neznámý.</xd:return></xd:doc>
  <xsl:function name="nbsp:style-language" as="xs:string?" cache="yes">
    <xsl:param name="kind" as="xs:string" />
    <xsl:param name="self" as="xs:string?" />
    <xsl:sequence select="nbsp:style-language($kind, $self, 0)" />
  </xsl:function>

  <xd:doc xml:lang="en"><xd:desc><xd:p>Language of a style; the depth guards against cycles of
    <xd:i>BasedOn</xd:i>.</xd:p></xd:desc>
    <xd:param name="kind">ParagraphStyle or CharacterStyle.</xd:param>
    <xd:param name="self">The id of the style.</xd:param>
    <xd:param name="depth">Number of BasedOn steps taken so far.</xd:param>
    <xd:return>The value of <xd:i>AppliedLanguage</xd:i>, or empty.</xd:return></xd:doc>
  <xd:doc xml:lang="cs"><xd:desc><xd:p>Jazyk stylu; hloubka chrání před cyklem
    <xd:i>BasedOn</xd:i>.</xd:p></xd:desc>
    <xd:param name="kind">ParagraphStyle nebo CharacterStyle.</xd:param>
    <xd:param name="self">Identifikátor stylu.</xd:param>
    <xd:param name="depth">Počet dosud provedených kroků BasedOn.</xd:param>
    <xd:return>Hodnota <xd:i>AppliedLanguage</xd:i>, nebo prázdná.</xd:return></xd:doc>
  <xsl:function name="nbsp:style-language" as="xs:string?">
    <xsl:param name="kind" as="xs:string" />
    <xsl:param name="self" as="xs:string?" />
    <xsl:param name="depth" as="xs:integer" />
    <xsl:variable name="style" select="$styles[local-name() = $kind][@Self = $self][1]" />
    <!-- BasedOn: type="object" holds the Self of the parent, type="string" its name (e.g. $ID/[No paragraph style]) -->
    <xsl:variable name="based-on" select="$style/Properties/BasedOn" />
    <xsl:sequence select="
      if (empty($style) or $depth gt 50) then ()
      else if ($style/@AppliedLanguage) then string($style/@AppliedLanguage)
      else if ($based-on/@type = 'string') then nbsp:style-language($kind, $kind || '/' || $based-on, $depth + 1)
      else if ($based-on) then nbsp:style-language($kind, string($based-on), $depth + 1)
      else ()" />
  </xsl:function>

</xsl:stylesheet>
