<p:declare-step
	xmlns:p="http://www.w3.org/ns/xproc"
	xmlns:xs="http://www.w3.org/2001/XMLSchema"
	xmlns:xidml="https://www.daliboris.cz/ns/xproc/idml"
	xmlns:xhtml="http://www.w3.org/1999/xhtml"
	version="3.0" name="create-idml-template">

	<p:import href="idml-library.xpl" />

	<p:documentation>
		<xhtml:section>
			<xhtml:h2>Vytvoření šablony InDesignu (IDML)</xhtml:h2>
			<xhtml:p>Z konfigurace (výchozí <xhtml:code>../config/edice-B5.xml</xhtml:code>) a ukázkového obsahu
				vytvoří šablonu IDML a uloží ji do <xhtml:code>$output-path</xhtml:code>.
				Výstupem je manifest vytvořeného archivu (<xhtml:code>c:archive</xhtml:code>).</xhtml:p>
		</xhtml:section>
	</p:documentation>

	<!--
   >>>>>>>>>>>>>>>>>
   >> INPUT PORTS >>
   >>>>>>>>>>>>>>>>>
  -->
  <p:input port="source" primary="true">
		<p:document href="../config/edice-B5.xml" />
  </p:input>
	<p:input port="content" sequence="true">
		<p:empty />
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
	<p:option name="output-path" as="xs:string" select="'../result/sablona_edice_B5.idml'" />
	<p:option name="validate" as="xs:boolean" select="true()" />
	<!-- indent the XML parts of the IDML -->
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
	<p:variable name="output-uri" as="xs:anyURI" select="p:urify($output-path, $base-uri)" />

	<!--
   *******************
   ** PIPELINE BODY **
   *******************
  -->
	<xidml:create-template validate="{$validate}" indent="{$indent}" base-uri="{$base-uri}">
		<p:with-option name="debug-path" select="$debug-path" />
		<p:with-input port="content" pipe="content@create-idml-template" />
	</xidml:create-template>

 <p:store href="{$output-uri}" message="   ... storing result to {$output-uri}" serialization="map{'indent' : true()}" />

	<!-- The zip from p:archive has no base URI; entry hrefs are resolved against the stored file. -->
	<p:archive-manifest relative-to="{$output-uri}" />

</p:declare-step>
