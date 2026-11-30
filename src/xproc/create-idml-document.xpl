<p:declare-step
	xmlns:p="http://www.w3.org/ns/xproc"
	xmlns:xs="http://www.w3.org/2001/XMLSchema"
	xmlns:idc="https://www.daliboris.cz/ns/idml/config"
	xmlns:xidml="https://www.daliboris.cz/ns/xproc/idml"
	xmlns:xhtml="http://www.w3.org/1999/xhtml"
	version="3.0" name="create-idml-document">

	<p:import href="idml-library.xpl" />

	<p:documentation>
		<xhtml:section>
			<xhtml:h2>Creating an InDesign document (IDML) from TEI</xhtml:h2>
			<xhtml:p>Converts a source document (default: the TEI sample of Balbín's <xhtml:i>Miscellanea</xhtml:i>)
				with an XSLT (port <xhtml:code>stylesheet</xhtml:code>, default
				<xhtml:code>../xslt/tei/balbin-to-content.xsl</xhtml:code>) into <xhtml:code>ict:content</xhtml:code>
				and typesets it into a new IDML stored at <xhtml:code>$output-path</xhtml:code>.
				The result is the manifest of the archive (<xhtml:code>c:archive</xhtml:code>).</xhtml:p>
			<xhtml:p>The template (<xhtml:code>$template</xhtml:code>) is either a configuration
				<xhtml:code>idc:template</xhtml:code> (default <xhtml:code>../config/balbin-B5.xml</xhtml:code>)
				or an IDML file; <xhtml:code>$idml</xhtml:code> adds an IDML template to a configuration
				(styles, masters and geometry are then taken from the IDML, the rest from the configuration).</xhtml:p>
			<xhtml:p>With <xhtml:code>$nonbreaking-spaces</xhtml:code> the space after the one-letter words a, i, k,
				o, s, u, v, z in Czech text becomes a no-break space (as in
				<xhtml:code>xidml:add-nonbreaking-spaces</xhtml:code>).</xhtml:p>
		</xhtml:section>
	</p:documentation>

	<!--
   >>>>>>>>>>>>>>>>>
   >> INPUT PORTS >>
   >>>>>>>>>>>>>>>>>
  -->
	<p:input port="source" primary="true">
		<p:document href="../content/tei-balbin/local.miscellanea-decas-ii-liber-i-08-09.xml" />
	</p:input>
	<p:input port="stylesheet">
		<p:document href="../xslt/tei/balbin-to-content.xsl" />
	</p:input>

	<!--
   <<<<<<<<<<<<<<<<<<
   << OUTPUT PORTS <<
   <<<<<<<<<<<<<<<<<<
  -->
	<p:output port="result" primary="true" serialization="map{'indent' : true()}" />

	<!--
   +++++++++++++
   ++ OPTIONS ++
   +++++++++++++
  -->
	<!-- configuration (idc:template, .xml) or IDML template (.idml) -->
	<p:option name="template" as="xs:string" select="'../config/balbin-B5.xml'" />
	<!-- optional IDML template added to the configuration (overrides idc:template/@idml) -->
	<p:option name="idml" as="xs:string?" select="()" />
	<!-- parameters of the stylesheet, e.g. map{xs:QName('index-marks') : true()} -->
	<p:option name="parameters" as="map(xs:QName, item()*)?" select="()" />
	<p:option name="output-path" as="xs:string" select="'../result/balbin-miscellanea.idml'" />
	<p:option name="validate" as="xs:boolean" select="true()" />
	<!-- indent the stored XML (the parts of the IDML, or the stories) -->
	<p:option name="indent" as="xs:boolean" select="false()" />
	<!-- idml: the whole IDML (zip); stories: only the Story elements of the text (xidml:stories, XML) -->
	<p:option name="format" as="xs:string" select="'idml'" values="('idml', 'stories')" />
	<!-- no-break spaces after one-letter words (a, i, k, o, s, u, v, z) in Czech text -->
	<p:option name="nonbreaking-spaces" as="xs:boolean" select="false()" />
	<p:option name="debug-path" as="xs:anyURI?" select="()" />
	<p:option name="base-uri" as="xs:anyURI" select="static-base-uri()" />

	<!--
   ÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
   ÷÷ VARIABLES ÷÷
   ÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
  -->
	<p:variable name="output-uri" as="xs:anyURI" select="p:urify($output-path, $base-uri)" />
	<p:variable name="template-uri" as="xs:anyURI" select="p:urify($template, $base-uri)" />
	<p:variable name="idml-uri" as="xs:string" select="if ($idml || '' eq '') then '' else string(p:urify($idml, $base-uri))" />

	<!--
   *******************
   ** PIPELINE BODY **
   *******************
  -->
	<!-- the template: a configuration, or a minimal one referring to the IDML file -->
	<p:choose>
		<p:when test="matches($template-uri, '\.idml$', 'i')">
			<p:output port="result" />
			<p:identity>
				<p:with-input>
					<p:inline exclude-inline-prefixes="#all"><idc:template name="IDML" idml="{$template-uri}" /></p:inline>
				</p:with-input>
			</p:identity>
		</p:when>
		<p:otherwise>
			<p:output port="result" />
			<p:load href="{$template-uri}" content-type="application/xml" />
		</p:otherwise>
	</p:choose>

	<p:if test="$idml-uri ne ''" name="template">
		<p:output port="result" />
		<p:add-attribute attribute-name="idml" attribute-value="{$idml-uri}" />
	</p:if>

	<p:choose>
		<p:when test="$format = 'stories'">
			<p:output port="result" />
			<xidml:create-stories validate="{$validate}" nonbreaking-spaces="{$nonbreaking-spaces}" base-uri="{$base-uri}">
				<p:with-option name="debug-path" select="$debug-path" />
				<p:with-input port="source" pipe="source@create-idml-document" />
				<p:with-input port="stylesheet" pipe="stylesheet@create-idml-document" />
				<p:with-input port="template" pipe="result@template" />
				<p:with-option name="parameters" select="$parameters" />
			</xidml:create-stories>
			<!-- the result is the URI of the stored file (c:result) -->
			<p:store href="{$output-uri}" message="   ... storing result to {$output-uri}">
				<p:with-option name="serialization" select="map { 'indent' : $indent, 'suppress-indentation' : QName('', 'Content') }" />
			</p:store>
		</p:when>
		<p:otherwise>
			<p:output port="result" />
			<xidml:create-document validate="{$validate}" indent="{$indent}" nonbreaking-spaces="{$nonbreaking-spaces}"
				base-uri="{$base-uri}">
				<p:with-option name="debug-path" select="$debug-path" />
				<p:with-input port="source" pipe="source@create-idml-document" />
				<p:with-input port="stylesheet" pipe="stylesheet@create-idml-document" />
				<p:with-input port="template" pipe="result@template" />
				<p:with-option name="parameters" select="$parameters" />
			</xidml:create-document>

			<p:store href="{$output-uri}" message="   ... storing result to {$output-uri}" serialization="map {'indent' : true()}" />

			<!-- The zip from p:archive has no base URI; entry hrefs are resolved against the stored file. -->
			<p:archive-manifest relative-to="{$output-uri}" />
		</p:otherwise>
	</p:choose>

</p:declare-step>
