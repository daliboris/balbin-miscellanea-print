<p:library  xmlns:p="http://www.w3.org/ns/xproc"
 xmlns:xs="http://www.w3.org/2001/XMLSchema"
 xmlns:c="http://www.w3.org/ns/xproc-step"
 xmlns:xidml="https://www.daliboris.cz/ns/xproc/idml"
 xmlns:xhtml="http://www.w3.org/1999/xhtml"
 version="3.0">

 <p:documentation>
  <xhtml:section>
   <xhtml:h1>IDML Library</xhtml:h1>
   <xhtml:p>Kroky pro generování šablon Adobe InDesign ve formátu IDML z konfiguračního XML
    (rozměry, okraje, styly, vzorové strany, poznámky pod čarou, marginálie, rejstříky)
    a volitelného ukázkového obsahu.</xhtml:p>
   <xhtml:ul>
    <xhtml:li><xhtml:code>xidml:prepare-input</xhtml:code> – spojí konfiguraci a obsah, validuje je (Schematron)</xhtml:li>
    <xhtml:li><xhtml:code>xidml:create-parts</xhtml:code> – vytvoří balíček částí IDML (<xhtml:code>xidml:package</xhtml:code>)</xhtml:li>
    <xhtml:li><xhtml:code>xidml:package-parts</xhtml:code> – zabalí části do ZIP (IDML)</xhtml:li>
    <xhtml:li><xhtml:code>xidml:create-template</xhtml:code> – celý postup v jednom kroku</xhtml:li>
    <xhtml:li><xhtml:code>xidml:read-idml</xhtml:code> – reads an IDML template (zip) into <xhtml:code>xidml:idml</xhtml:code></xhtml:li>
    <xhtml:li><xhtml:code>xidml:convert-content</xhtml:code> – converts a source document (e.g. TEI) to
     <xhtml:code>ict:content</xhtml:code> with a given XSLT</xhtml:li>
    <xhtml:li><xhtml:code>xidml:create-document</xhtml:code> – source document + XSLT + template → IDML with the typeset text</xhtml:li>
    <xhtml:li><xhtml:code>xidml:create-stories</xhtml:code> – source document + XSLT + template → the IDML
     <xhtml:code>Story</xhtml:code> elements of the text (<xhtml:code>xidml:stories</xhtml:code>)</xhtml:li>
    <xhtml:li><xhtml:code>xidml:add-nonbreaking-spaces</xhtml:code> – IDML → IDML with no-break spaces after
     one-letter words (Czech a, i, k, o, s, u, v, z)</xhtml:li>
   </xhtml:ul>
  </xhtml:section>
 </p:documentation>

 <!--
      ×××××××××××××××××××××××××××
      ×××××  PIPELINE STEP  ×××××
      ×××××××××××××××××××××××××××
 -->
 <p:declare-step type="xidml:prepare-input" name="prepare-input">
  <p:documentation>
   <xhtml:section>
    <xhtml:h2>Příprava vstupu</xhtml:h2>
    <xhtml:p>Spojí konfiguraci (<xhtml:code>idc:template</xhtml:code>) a obsah (<xhtml:code>ict:content</xhtml:code>)
     do jednoho dokumentu <xhtml:code>xidml:input</xhtml:code>. Není-li obsah na portu <xhtml:code>content</xhtml:code>,
     načte se ze souboru v atributu <xhtml:code>idc:template/@content</xhtml:code>. Volitelně validuje Schematronem.</xhtml:p>
    <xhtml:p>If the configuration refers to an IDML template (<xhtml:code>idc:template/@idml</xhtml:code>) or
     the template is given on the port <xhtml:code>idml</xhtml:code>, its parts are added as
     <xhtml:code>xidml:idml</xhtml:code> (see <xhtml:code>xidml:read-idml</xhtml:code>).</xhtml:p>
   </xhtml:section>
  </p:documentation>

  <!--
   >>>>>>>>>>>>>>>>>
   >> INPUT PORTS >>
   >>>>>>>>>>>>>>>>>
  -->
  <p:input  port="source" primary="true" content-types="xml" />
  <p:input  port="content" sequence="true" content-types="xml">
   <p:empty />
  </p:input>
  <!-- IDML template (zip); when empty, idc:template/@idml is loaded, if present -->
  <p:input  port="idml" sequence="true" content-types="application/zip">
   <p:empty />
  </p:input>

  <!--
   <<<<<<<<<<<<<<<<<<
   << OUTPUT PORTS <<
   <<<<<<<<<<<<<<<<<<
  -->
  <p:output port="result" primary="true" />

  <!--
   +++++++++++++
   ++ OPTIONS ++
   +++++++++++++
  -->
  <p:option name="validate" as="xs:boolean" select="true()" />
  <p:option name="debug-path" as="xs:anyURI?" select="()" />
  <p:option name="base-uri" as="xs:anyURI" select="static-base-uri()" />

  <!--
   ÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
   ÷÷ VARIABLES ÷÷
   ÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
  -->
  <p:variable name="debug" as="xs:boolean" select="$debug-path || '' ne ''" />
  <p:variable name="debug-path-uri" as="xs:anyURI?" select="if(empty($debug-path))
   then ()
   else p:urify($debug-path, $base-uri)" />
  <p:variable name="content-count" as="xs:integer" select="count(collection())" collection="true"
   pipe="content@prepare-input" />
  <p:variable name="idml-uri" as="xs:string" pipe="source@prepare-input"
   select="if (/*/@idml) then string(resolve-uri(/*/@idml, base-uri(/*))) else ''" />
  <p:variable name="content-uri" as="xs:string" pipe="source@prepare-input"
   select="if (/*/@content) then string(resolve-uri(/*/@content, base-uri(/*))) else ''" />

  <!--
   *******************
   ** PIPELINE BODY **
   *******************
  -->
  <p:choose name="content">
   <p:when test="$content-count = 0 and $content-uri ne ''">
    <p:output port="result" sequence="true" />
    <p:load href="{$content-uri}" content-type="application/xml" message="   ... loading content {$content-uri}" />
   </p:when>
   <p:otherwise>
    <p:output port="result" sequence="true" />
    <p:identity>
     <p:with-input pipe="content@prepare-input" />
    </p:identity>
   </p:otherwise>
  </p:choose>

  <!-- the IDML template: from the port idml, else from idc:template/@idml -->
  <p:count>
   <p:with-input pipe="idml@prepare-input" />
  </p:count>
  <p:choose name="idml">
   <p:when test="xs:integer(/c:result) gt 0">
    <p:output port="result" sequence="true" />
    <xidml:read-idml>
     <p:with-input pipe="idml@prepare-input" />
    </xidml:read-idml>
   </p:when>
   <p:when test="$idml-uri ne ''">
    <p:output port="result" sequence="true" />
    <p:load href="{$idml-uri}" content-type="application/zip" message="   ... loading IDML template {$idml-uri}" />
    <xidml:read-idml />
   </p:when>
   <p:otherwise>
    <p:output port="result" sequence="true" />
    <p:identity>
     <p:with-input><p:empty /></p:with-input>
    </p:identity>
   </p:otherwise>
  </p:choose>

  <p:wrap-sequence wrapper="xidml:input">
   <p:with-input>
    <p:pipe step="prepare-input" port="source" />
    <p:pipe step="content" port="result" />
    <p:pipe step="idml" port="result" />
   </p:with-input>
  </p:wrap-sequence>

  <p:if test="$validate">
   <p:validate-with-schematron assert-valid="true">
    <p:with-input port="schema" href="../schematron/xidml-input.sch" />
   </p:validate-with-schematron>
  </p:if>

  <p:if test="$debug">
   <p:store href="{$debug-path-uri}/xidml-input.xml" serialization="map{'indent' : true()}" />
  </p:if>

 </p:declare-step>

 <!--
      ×××××××××××××××××××××××××××
      ×××××  PIPELINE STEP  ×××××
      ×××××××××××××××××××××××××××
 -->
 <p:declare-step type="xidml:create-parts" name="create-parts">
  <p:documentation>
   <xhtml:section>
    <xhtml:h2>Vytvoření částí IDML</xhtml:h2>
    <xhtml:p>Z dokumentu <xhtml:code>xidml:input</xhtml:code> vytvoří balíček
     <xhtml:code>xidml:package</xhtml:code> s jednotlivými soubory IDML
     (<xhtml:code>xidml:part/@name</xhtml:code> = cesta v archivu).</xhtml:p>
   </xhtml:section>
  </p:documentation>

  <!--
   >>>>>>>>>>>>>>>>>
   >> INPUT PORTS >>
   >>>>>>>>>>>>>>>>>
  -->
  <p:input  port="source" primary="true" content-types="xml" />

  <!--
   <<<<<<<<<<<<<<<<<<
   << OUTPUT PORTS <<
   <<<<<<<<<<<<<<<<<<
  -->
  <p:output port="result" primary="true" />

  <!--
   +++++++++++++
   ++ OPTIONS ++
   +++++++++++++
  -->
  <p:option name="debug-path" as="xs:anyURI?" select="()" />
  <p:option name="base-uri" as="xs:anyURI" select="static-base-uri()" />

  <!--
   ÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
   ÷÷ VARIABLES ÷÷
   ÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
  -->
  <p:variable name="debug" as="xs:boolean" select="$debug-path || '' ne ''" />
  <p:variable name="debug-path-uri" as="xs:anyURI?" select="if(empty($debug-path))
   then ()
   else p:urify($debug-path, $base-uri)" />

  <!--
   *******************
   ** PIPELINE BODY **
   *******************
  -->
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/idml-parts.xsl" />
  </p:xslt>

  <p:if test="$debug">
   <p:store href="{$debug-path-uri}/xidml-package.xml" serialization="map{'indent' : true()}" />
  </p:if>

 </p:declare-step>

 <!--
      ×××××××××××××××××××××××××××
      ×××××  PIPELINE STEP  ×××××
      ×××××××××××××××××××××××××××
 -->
 <p:declare-step type="xidml:package-parts" name="package-parts">
  <p:documentation>
   <xhtml:section>
    <xhtml:h2>Zabalení do IDML</xhtml:h2>
    <xhtml:p>Rozbalí části z <xhtml:code>xidml:package</xhtml:code>, nastaví jim base URI a serializaci
     a pomocí <xhtml:code>p:archive</xhtml:code> vytvoří ZIP. Soubor <xhtml:code>mimetype</xhtml:code>
     je v archivu první a bez komprese.</xhtml:p>
   </xhtml:section>
  </p:documentation>

  <!--
   >>>>>>>>>>>>>>>>>
   >> INPUT PORTS >>
   >>>>>>>>>>>>>>>>>
  -->
  <p:input  port="source" primary="true" content-types="xml" />

  <!--
   <<<<<<<<<<<<<<<<<<
   << OUTPUT PORTS <<
   <<<<<<<<<<<<<<<<<<
  -->
  <p:output port="result" primary="true" content-types="application/zip" />

  <!--
   +++++++++++++
   ++ OPTIONS ++
   +++++++++++++
  -->
  <p:option name="parts-base-uri" as="xs:string" select="'https://www.daliboris.cz/idml/parts/'" />
  <!-- indent the XML parts in the archive (Content elements stay unindented) -->
  <p:option name="indent" as="xs:boolean" select="false()" />
  <p:option name="debug-path" as="xs:anyURI?" select="()" />
  <p:option name="base-uri" as="xs:anyURI" select="static-base-uri()" />

  <!--
   ÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
   ÷÷ VARIABLES ÷÷
   ÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
  -->
  <p:variable name="debug" as="xs:boolean" select="$debug-path || '' ne ''" />
  <p:variable name="debug-path-uri" as="xs:anyURI?" select="if(empty($debug-path))
   then ()
   else p:urify($debug-path, $base-uri)" />

  <!--
   *******************
   ** PIPELINE BODY **
   *******************
  -->
  <p:xslt name="manifest">
   <p:with-input port="stylesheet" href="../xslt/idml-manifest.xsl" />
   <p:with-option name="parameters" select="map {'parts-base-uri' : $parts-base-uri }" />
  </p:xslt>

  <p:if test="$debug">
   <p:store href="{$debug-path-uri}/xidml-manifest.xml" serialization="map{'indent' : true()}" />
  </p:if>

  <p:for-each name="parts">
   <p:with-input select="/xidml:package/xidml:part" pipe="source@package-parts" />
   <p:output port="result" sequence="true" />
   <p:variable name="name" as="xs:string" select="string(/xidml:part/@name)" />
   <p:variable name="text" as="xs:string" select="string(/xidml:part)" />
   <p:choose>
    <p:when test="/xidml:part/@content-type = 'text/plain'">
     <p:identity>
      <p:with-input>
       <p:inline content-type="text/plain">{$text}</p:inline>
      </p:with-input>
     </p:identity>
    </p:when>
    <p:otherwise>
     <p:unwrap match="/xidml:part" />
     <!-- drop the unused xmlns:xidml inherited from the package wrapper -->
     <p:namespace-delete prefixes="xidml" />
     <!-- whitespace inside Content would become text (e.g. before <?ACE 4?>), so Content is never indented -->
     <p:set-properties merge="true">
      <p:with-option name="properties" select="map {
       'serialization' : map {
         'method' : 'xml', 'encoding' : 'UTF-8', 'indent' : $indent, 'omit-xml-declaration' : false(),
         'suppress-indentation' : QName('', 'Content')
       } }" />
     </p:set-properties>
    </p:otherwise>
   </p:choose>
   <p:set-properties merge="true">
    <p:with-option name="properties" select="map { 'base-uri' : xs:anyURI(resolve-uri($name, $parts-base-uri)) }" />
   </p:set-properties>
  </p:for-each>

  <p:archive format="zip">
   <p:with-input port="source" pipe="result@parts" />
   <p:with-input port="manifest" pipe="result@manifest" />
  </p:archive>

 </p:declare-step>

 <!--
      ×××××××××××××××××××××××××××
      ×××××  PIPELINE STEP  ×××××
      ×××××××××××××××××××××××××××
 -->
 <p:declare-step type="xidml:create-template" name="create-template">
  <p:documentation>
   <xhtml:section>
    <xhtml:h2>Vytvoření šablony IDML</xhtml:h2>
    <xhtml:p>Konfigurace (+ obsah) → IDML (ZIP) v jednom kroku:
     <xhtml:code>xidml:prepare-input</xhtml:code> → <xhtml:code>xidml:create-parts</xhtml:code>
     → <xhtml:code>xidml:package-parts</xhtml:code>.</xhtml:p>
    <xhtml:p>An IDML template can be given on the port <xhtml:code>idml</xhtml:code> or in
     <xhtml:code>idc:template/@idml</xhtml:code>.</xhtml:p>
   </xhtml:section>
  </p:documentation>

  <!--
   >>>>>>>>>>>>>>>>>
   >> INPUT PORTS >>
   >>>>>>>>>>>>>>>>>
  -->
  <p:input  port="source" primary="true" content-types="xml" />
  <p:input  port="content" sequence="true" content-types="xml">
   <p:empty />
  </p:input>
  <p:input  port="idml" sequence="true" content-types="application/zip">
   <p:empty />
  </p:input>

  <!--
   <<<<<<<<<<<<<<<<<<
   << OUTPUT PORTS <<
   <<<<<<<<<<<<<<<<<<
  -->
  <p:output port="result" primary="true" content-types="application/zip" />

  <!--
   +++++++++++++
   ++ OPTIONS ++
   +++++++++++++
  -->
  <p:option name="validate" as="xs:boolean" select="true()" />
  <!-- indent the XML parts of the IDML -->
  <p:option name="indent" as="xs:boolean" select="false()" />
  <!-- no-break spaces after one-letter words in Czech text (see xidml:add-nonbreaking-spaces) -->
  <p:option name="nonbreaking-spaces" as="xs:boolean" select="false()" />
  <p:option name="debug-path" as="xs:anyURI?" select="()" />
  <p:option name="base-uri" as="xs:anyURI" select="static-base-uri()" />

  <!--
   *******************
   ** PIPELINE BODY **
   *******************
  -->
  <xidml:prepare-input validate="{$validate}" base-uri="{$base-uri}">
   <p:with-option name="debug-path" select="$debug-path" />
   <p:with-input port="content" pipe="content@create-template" />
   <p:with-input port="idml" pipe="idml@create-template" />
  </xidml:prepare-input>

  <xidml:create-parts base-uri="{$base-uri}">
   <p:with-option name="debug-path" select="$debug-path" />
  </xidml:create-parts>

  <!-- the stylesheet works on the parts of xidml:package as well as on those of xidml:idml -->
  <p:if test="$nonbreaking-spaces">
   <p:xslt>
    <p:with-input port="stylesheet" href="../xslt/idml-nonbreaking-spaces.xsl" />
   </p:xslt>
  </p:if>

  <xidml:package-parts indent="{$indent}" base-uri="{$base-uri}">
   <p:with-option name="debug-path" select="$debug-path" />
  </xidml:package-parts>

 </p:declare-step>

 <!--
      ×××××××××××××××××××××××××××
      ×××××  PIPELINE STEP  ×××××
      ×××××××××××××××××××××××××××
 -->
 <p:declare-step type="xidml:read-idml">
  <p:documentation>
   <xhtml:section>
    <xhtml:h2>Reading an IDML template</xhtml:h2>
    <xhtml:p>Unpacks the XML parts of an IDML file (zip) into one document
     <xhtml:code>xidml:idml</xhtml:code> with an <xhtml:code>xidml:part name="…"</xhtml:code> per part
     (name = path in the archive), the same shape as the parts of <xhtml:code>xidml:package</xhtml:code>.
     Entries that are not XML (<xhtml:code>mimetype</xhtml:code>, previews) are skipped.</xhtml:p>
   </xhtml:section>
  </p:documentation>

  <!--
   >>>>>>>>>>>>>>>>>
   >> INPUT PORTS >>
   >>>>>>>>>>>>>>>>>
  -->
  <p:input  port="source" primary="true" content-types="application/zip" />

  <!--
   <<<<<<<<<<<<<<<<<<
   << OUTPUT PORTS <<
   <<<<<<<<<<<<<<<<<<
  -->
  <p:output port="result" primary="true" />

  <!--
   +++++++++++++
   ++ OPTIONS ++
   +++++++++++++
  -->
  <!-- base URI given to the unpacked parts; the part name is the rest of the URI -->
  <p:option name="parts-base-uri" as="xs:string" select="'https://www.daliboris.cz/idml/template/'" />

  <!--
   *******************
   ** PIPELINE BODY **
   *******************
  -->
  <p:unarchive format="zip" include-filter="\.xml$" relative-to="{$parts-base-uri}" />

  <p:for-each>
   <p:variable name="name" as="xs:string" select="substring-after(string(base-uri(/)), $parts-base-uri)" />
   <p:wrap-sequence wrapper="xidml:part" />
   <p:add-attribute attribute-name="name" attribute-value="{$name}" />
   <p:add-attribute attribute-name="content-type" attribute-value="application/xml" />
  </p:for-each>

  <p:wrap-sequence wrapper="xidml:idml" />

 </p:declare-step>

 <!--
      ×××××××××××××××××××××××××××
      ×××××  PIPELINE STEP  ×××××
      ×××××××××××××××××××××××××××
 -->
 <p:declare-step type="xidml:convert-content" name="convert-content">
  <p:documentation>
   <xhtml:section>
    <xhtml:h2>Converting a source document to content</xhtml:h2>
    <xhtml:p>Transforms a source document (e.g. TEI) with the XSLT on the port
     <xhtml:code>stylesheet</xhtml:code> into the content vocabulary <xhtml:code>ict:content</xhtml:code>
     (sections, paragraphs, footnotes, marginalia, index markers; see <xhtml:code>README.md</xhtml:code>).
     The default stylesheet converts the TEI of Balbín's <xhtml:i>Miscellanea</xhtml:i>
     (<xhtml:code>xslt/tei/balbin-to-content.xsl</xhtml:code>). Fails with
     <xhtml:code>xidml:not-content</xhtml:code> if the result is not <xhtml:code>ict:content</xhtml:code>.</xhtml:p>
   </xhtml:section>
  </p:documentation>

  <!--
   >>>>>>>>>>>>>>>>>
   >> INPUT PORTS >>
   >>>>>>>>>>>>>>>>>
  -->
  <p:input  port="source" primary="true" content-types="xml" />
  <p:input  port="stylesheet" content-types="xml">
   <p:document href="../xslt/tei/balbin-to-content.xsl" />
  </p:input>

  <!--
   <<<<<<<<<<<<<<<<<<
   << OUTPUT PORTS <<
   <<<<<<<<<<<<<<<<<<
  -->
  <p:output port="result" primary="true" />

  <!--
   +++++++++++++
   ++ OPTIONS ++
   +++++++++++++
  -->
  <!-- stylesheet parameters, e.g. map{xs:QName('index-marks') : true()} -->
  <p:option name="parameters" as="map(xs:QName, item()*)?" select="()" />
  <p:option name="debug-path" as="xs:anyURI?" select="()" />
  <p:option name="base-uri" as="xs:anyURI" select="static-base-uri()" />

  <!--
   ÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
   ÷÷ VARIABLES ÷÷
   ÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
  -->
  <p:variable name="debug" as="xs:boolean" select="$debug-path || '' ne ''" />
  <p:variable name="debug-path-uri" as="xs:anyURI?" select="if(empty($debug-path))
   then ()
   else p:urify($debug-path, $base-uri)" />

  <!--
   *******************
   ** PIPELINE BODY **
   *******************
  -->
  <p:xslt>
   <p:with-input port="stylesheet" pipe="stylesheet@convert-content" />
   <p:with-option name="parameters" select="$parameters" />
  </p:xslt>

  <p:if test="not(/*:content[namespace-uri() = 'https://www.daliboris.cz/ns/idml/content'])">
   <p:variable name="root" as="xs:string" select="string(node-name(/*))" />
   <p:error code="xidml:not-content">
    <p:with-input>
     <p:inline exclude-inline-prefixes="#all"><xidml:error root="{$root}"><xidml:message>The stylesheet did not produce ict:content (root element: {$root}).</xidml:message></xidml:error></p:inline>
    </p:with-input>
   </p:error>
  </p:if>

  <p:if test="$debug">
   <p:store href="{$debug-path-uri}/ict-content.xml" serialization="map{'indent' : true()}" />
  </p:if>

 </p:declare-step>

 <!--
      ×××××××××××××××××××××××××××
      ×××××  PIPELINE STEP  ×××××
      ×××××××××××××××××××××××××××
 -->
 <p:declare-step type="xidml:create-document" name="create-document">
  <p:documentation>
   <xhtml:section>
    <xhtml:h2>Creating an IDML document from a source document</xhtml:h2>
    <xhtml:p>Source document (e.g. TEI) + XSLT + template → IDML (zip) with the converted text typeset:
     <xhtml:code>xidml:convert-content</xhtml:code> → <xhtml:code>xidml:create-template</xhtml:code>.
     The template is a configuration <xhtml:code>idc:template</xhtml:code> (port
     <xhtml:code>template</xhtml:code>), optionally referring to an IDML template
     (<xhtml:code>@idml</xhtml:code>) or accompanied by one on the port <xhtml:code>idml</xhtml:code>.
     Sections without <xhtml:code>@pages</xhtml:code> get an estimated number of pages
     (<xhtml:code>idc:pagination</xhtml:code>).</xhtml:p>
   </xhtml:section>
  </p:documentation>

  <!--
   >>>>>>>>>>>>>>>>>
   >> INPUT PORTS >>
   >>>>>>>>>>>>>>>>>
  -->
  <p:input  port="source" primary="true" content-types="xml" />
  <p:input  port="stylesheet" content-types="xml">
   <p:document href="../xslt/tei/balbin-to-content.xsl" />
  </p:input>
  <p:input  port="template" content-types="xml">
   <p:document href="../config/balbin-B5.xml" />
  </p:input>
  <p:input  port="idml" sequence="true" content-types="application/zip">
   <p:empty />
  </p:input>

  <!--
   <<<<<<<<<<<<<<<<<<
   << OUTPUT PORTS <<
   <<<<<<<<<<<<<<<<<<
  -->
  <p:output port="result" primary="true" content-types="application/zip" />

  <!--
   +++++++++++++
   ++ OPTIONS ++
   +++++++++++++
  -->
  <p:option name="parameters" as="map(xs:QName, item()*)?" select="()" />
  <p:option name="validate" as="xs:boolean" select="true()" />
  <!-- indent the XML parts of the IDML -->
  <p:option name="indent" as="xs:boolean" select="false()" />
  <!-- no-break spaces after one-letter words in Czech text (see xidml:add-nonbreaking-spaces) -->
  <p:option name="nonbreaking-spaces" as="xs:boolean" select="false()" />
  <p:option name="debug-path" as="xs:anyURI?" select="()" />
  <p:option name="base-uri" as="xs:anyURI" select="static-base-uri()" />

  <!--
   *******************
   ** PIPELINE BODY **
   *******************
  -->
  <xidml:convert-content name="content" base-uri="{$base-uri}">
   <p:with-option name="debug-path" select="$debug-path" />
   <p:with-input port="stylesheet" pipe="stylesheet@create-document" />
   <p:with-option name="parameters" select="$parameters" />
  </xidml:convert-content>

  <xidml:create-template validate="{$validate}" indent="{$indent}" nonbreaking-spaces="{$nonbreaking-spaces}"
   base-uri="{$base-uri}">
   <p:with-option name="debug-path" select="$debug-path" />
   <p:with-input port="source" pipe="template@create-document" />
   <p:with-input port="content" pipe="result@content" />
   <p:with-input port="idml" pipe="idml@create-document" />
  </xidml:create-template>

 </p:declare-step>

 <!--
      ×××××××××××××××××××××××××××
      ×××××  PIPELINE STEP  ×××××
      ×××××××××××××××××××××××××××
 -->
 <p:declare-step type="xidml:create-stories" name="create-stories">
  <p:documentation>
   <xhtml:section>
    <xhtml:h2>Creating IDML stories from a source document</xhtml:h2>
    <xhtml:p>Source document (e.g. TEI) + XSLT + template → the IDML stories of the converted text, without
     the rest of the IDML: <xhtml:code>xidml:convert-content</xhtml:code> →
     <xhtml:code>xidml:prepare-input</xhtml:code> → <xhtml:code>xidml:create-parts</xhtml:code>, then the
     <xhtml:code>Story</xhtml:code> elements of the content sections (not of the generated table of contents
     and indexes, nor of the master spreads) and of the marginalia, in this order, wrapped in
     <xhtml:code>xidml:stories</xhtml:code>. The stories refer to styles, index topics and, for anchored
     marginal frames, to the marginal stories by their ids, as in the full IDML.</xhtml:p>
   </xhtml:section>
  </p:documentation>

  <!--
   >>>>>>>>>>>>>>>>>
   >> INPUT PORTS >>
   >>>>>>>>>>>>>>>>>
  -->
  <p:input  port="source" primary="true" content-types="xml" />
  <p:input  port="stylesheet" content-types="xml">
   <p:document href="../xslt/tei/balbin-to-content.xsl" />
  </p:input>
  <p:input  port="template" content-types="xml">
   <p:document href="../config/balbin-B5.xml" />
  </p:input>
  <p:input  port="idml" sequence="true" content-types="application/zip">
   <p:empty />
  </p:input>

  <!--
   <<<<<<<<<<<<<<<<<<
   << OUTPUT PORTS <<
   <<<<<<<<<<<<<<<<<<
  -->
  <p:output port="result" primary="true" content-types="xml" />

  <!--
   +++++++++++++
   ++ OPTIONS ++
   +++++++++++++
  -->
  <p:option name="parameters" as="map(xs:QName, item()*)?" select="()" />
  <p:option name="validate" as="xs:boolean" select="true()" />
  <!-- no-break spaces after one-letter words in Czech text (see xidml:add-nonbreaking-spaces) -->
  <p:option name="nonbreaking-spaces" as="xs:boolean" select="false()" />
  <p:option name="debug-path" as="xs:anyURI?" select="()" />
  <p:option name="base-uri" as="xs:anyURI" select="static-base-uri()" />

  <!--
   *******************
   ** PIPELINE BODY **
   *******************
  -->
  <xidml:convert-content name="content" base-uri="{$base-uri}">
   <p:with-option name="debug-path" select="$debug-path" />
   <p:with-input port="stylesheet" pipe="stylesheet@create-stories" />
   <p:with-option name="parameters" select="$parameters" />
  </xidml:convert-content>

  <!-- ids as in idml-functions.xsl: idf:section-story-id (position among all sections), idf:marg-story-id -->
  <p:variable name="story-ids" as="xs:string*" select="(
   /*:content/*:section ! (if (@generate) then () else 'uStSec' || count(preceding-sibling::*:section) + 1),
   (//*:marg) ! ('uStMarg' || position()))" />

  <xidml:prepare-input validate="{$validate}" base-uri="{$base-uri}">
   <p:with-option name="debug-path" select="$debug-path" />
   <p:with-input port="source" pipe="template@create-stories" />
   <p:with-input port="content" pipe="result@content" />
   <p:with-input port="idml" pipe="idml@create-stories" />
  </xidml:prepare-input>

  <xidml:create-parts base-uri="{$base-uri}">
   <p:with-option name="debug-path" select="$debug-path" />
  </xidml:create-parts>

  <p:if test="$nonbreaking-spaces">
   <p:xslt>
    <p:with-input port="stylesheet" href="../xslt/idml-nonbreaking-spaces.xsl" />
   </p:xslt>
  </p:if>

  <!-- the package holds the stories in this order: masters, sections, marginalia -->
  <p:identity>
   <p:with-input select="/xidml:package/xidml:part/*/Story[@Self = $story-ids]" />
  </p:identity>

  <p:wrap-sequence wrapper="xidml:stories" />

 </p:declare-step>

 <!--
      ×××××××××××××××××××××××××××
      ×××××  PIPELINE STEP  ×××××
      ×××××××××××××××××××××××××××
 -->
 <p:declare-step type="xidml:add-nonbreaking-spaces" name="add-nonbreaking-spaces">
  <p:documentation>
   <xhtml:section>
    <xhtml:h2>Adding no-break spaces after one-letter words</xhtml:h2>
    <xhtml:p>In the stories of an IDML file (zip), replaces the ordinary space after a one-letter word (by default
     the Czech prepositions and conjunctions a, i, k, o, s, u, v, z, in either case) with a no-break space
     (U+00A0), only in text whose language (<xhtml:code>AppliedLanguage</xhtml:code> of the style ranges or,
     inherited, of the styles in <xhtml:code>Resources/Styles.xml</xhtml:code>) is one of
     <xhtml:code>$languages</xhtml:code>. Works on any IDML, not only on one made by this library; see
     <xhtml:code>xslt/idml-nonbreaking-spaces.xsl</xhtml:code>.</xhtml:p>
    <xhtml:p>The archive is rebuilt with the manifest of the input (same order of entries and compression, so
     <xhtml:code>mimetype</xhtml:code> stays first and stored); the entries other than the stories are copied
     byte for byte.</xhtml:p>
   </xhtml:section>
  </p:documentation>

  <!--
   >>>>>>>>>>>>>>>>>
   >> INPUT PORTS >>
   >>>>>>>>>>>>>>>>>
  -->
  <p:input  port="source" primary="true" content-types="application/zip" />

  <!--
   <<<<<<<<<<<<<<<<<<
   << OUTPUT PORTS <<
   <<<<<<<<<<<<<<<<<<
  -->
  <p:output port="result" primary="true" content-types="application/zip" />

  <!--
   +++++++++++++
   ++ OPTIONS ++
   +++++++++++++
  -->
  <!-- InDesign languages (AppliedLanguage) whose text is changed -->
  <p:option name="languages" as="xs:string*" select="'$ID/Czech'" />
  <!-- language of text for which neither the style ranges nor the styles set one -->
  <p:option name="default-language" as="xs:string" select="'$ID/Czech'" />
  <!-- the one-letter words, as the content of a regular expression character class -->
  <p:option name="letters" as="xs:string" select="'aikosuvzAIKOSUVZ'" />
  <!-- base URI given to the unpacked entries; the entry name is the rest of the URI -->
  <p:option name="parts-base-uri" as="xs:string" select="'https://www.daliboris.cz/idml/nbsp/'" />

  <!--
   *******************
   ** PIPELINE BODY **
   *******************
  -->
  <!-- the manifest of the input, reduced to what p:archive needs (it would read the other attributes too) -->
  <p:archive-manifest relative-to="{$parts-base-uri}" />
  <p:delete name="manifest" match="c:entry/@*[not(name() = ('name', 'href', 'method'))]" />

  <!-- everything but the stories, unparsed -->
  <p:unarchive name="other-entries" format="zip" exclude-filter="^Stories/" relative-to="{$parts-base-uri}">
   <p:with-input pipe="source@add-nonbreaking-spaces" />
   <p:with-option name="override-content-types" select="[['.*', 'application/octet-stream']]" />
  </p:unarchive>

  <!-- the stories, and the styles for the languages -->
  <p:unarchive format="zip" relative-to="{$parts-base-uri}">
   <p:with-input pipe="source@add-nonbreaking-spaces" />
   <p:with-option name="include-filter" select="('^Stories/.*\.xml$', '^Resources/Styles\.xml$')" />
   <p:with-option name="override-content-types" select="[['\.xml$', 'application/xml']]" />
  </p:unarchive>
  <p:for-each>
   <p:variable name="name" as="xs:string" select="substring-after(string(base-uri(/)), $parts-base-uri)" />
   <p:wrap-sequence wrapper="xidml:part" />
   <p:add-attribute attribute-name="name" attribute-value="{$name}" />
  </p:for-each>
  <p:wrap-sequence wrapper="xidml:idml" />

  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/idml-nonbreaking-spaces.xsl" />
   <p:with-option name="parameters" select="map {
    'languages' : $languages, 'default-language' : $default-language, 'letters' : $letters }" />
  </p:xslt>

  <p:for-each name="stories">
   <p:with-input select="/xidml:idml/xidml:part[starts-with(@name, 'Stories/')]" />
   <p:output port="result" sequence="true" />
   <p:variable name="name" as="xs:string" select="string(/xidml:part/@name)" />
   <p:unwrap match="/xidml:part" />
   <p:namespace-delete prefixes="xidml" />
   <!-- as in xidml:package-parts: Content is never indented -->
   <p:set-properties merge="true">
    <p:with-option name="properties" select="map {
     'base-uri' : xs:anyURI(resolve-uri($name, $parts-base-uri)),
     'serialization' : map {
       'method' : 'xml', 'encoding' : 'UTF-8', 'indent' : false(), 'omit-xml-declaration' : false()
     } }" />
   </p:set-properties>
  </p:for-each>

  <p:archive format="zip">
   <p:with-input port="source">
    <p:pipe step="other-entries" port="result" />
    <p:pipe step="stories" port="result" />
   </p:with-input>
   <p:with-input port="manifest" pipe="result@manifest" />
  </p:archive>

 </p:declare-step>

</p:library>
