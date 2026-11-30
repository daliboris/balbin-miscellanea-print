<p:declare-step
 xmlns:p="http://www.w3.org/ns/xproc"
 xmlns:xs="http://www.w3.org/2001/XMLSchema"
 xmlns:xidml="https://www.daliboris.cz/ns/xproc/idml"
 xmlns:xhtml="http://www.w3.org/1999/xhtml"
 version="3.0">

 <p:import href="idml-library.xpl" />

 <p:documentation>
  <xhtml:section>
   <xhtml:h2>No-break spaces after one-letter words in an IDML file</xhtml:h2>
   <xhtml:p>Reads the IDML file <xhtml:code>$input-path</xhtml:code>, replaces the ordinary space after the
    one-letter words <xhtml:code>$letters</xhtml:code> (Czech a, i, k, o, s, u, v, z) with a no-break space in
    text of the languages <xhtml:code>$languages</xhtml:code> (<xhtml:code>xidml:add-nonbreaking-spaces</xhtml:code>)
    and stores the result to <xhtml:code>$output-path</xhtml:code>. The output is the manifest of the stored
    archive (<xhtml:code>c:archive</xhtml:code>).</xhtml:p>
  </xhtml:section>
 </p:documentation>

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
 <p:option name="input-path" as="xs:string" select="'../result/balbin-miscellanea.idml'" />
 <p:option name="output-path" as="xs:string" select="'../result/balbin-miscellanea-nbsp.idml'" />
 <p:option name="languages" as="xs:string*" select="'$ID/Czech'" />
 <p:option name="default-language" as="xs:string" select="'$ID/Czech'" />
 <p:option name="letters" as="xs:string" select="'aikosuvzAIKOSUVZ'" />
 <p:option name="base-uri" as="xs:anyURI" select="static-base-uri()" />

 <!--
   ÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
   ÷÷ VARIABLES ÷÷
   ÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
  -->
 <p:variable name="input-uri" as="xs:anyURI" select="p:urify($input-path, $base-uri)" />
 <p:variable name="output-uri" as="xs:anyURI" select="p:urify($output-path, $base-uri)" />

 <!--
   *******************
   ** PIPELINE BODY **
   *******************
  -->
 <p:load href="{$input-uri}" content-type="application/zip" message="   ... loading {$input-uri}" />

 <xidml:add-nonbreaking-spaces default-language="{$default-language}" letters="{$letters}">
  <p:with-option name="languages" select="$languages" />
 </xidml:add-nonbreaking-spaces>

 <p:store href="{$output-uri}" message="   ... storing result to {$output-uri}" />

 <!-- The zip from p:archive has no base URI; entry hrefs are resolved against the stored file. -->
 <p:archive-manifest relative-to="{$output-uri}" />

</p:declare-step>
