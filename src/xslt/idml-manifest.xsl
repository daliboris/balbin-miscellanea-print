<?xml version="1.0" encoding="UTF-8"?>
<!-- Balíček částí → manifest pro p:archive (mimetype první a bez komprese). -->
<xsl:stylesheet version="3.0"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:c="http://www.w3.org/ns/xproc-step"
  xmlns:xidml="https://www.daliboris.cz/ns/xproc/idml"
  exclude-result-prefixes="#all">

  <xsl:param name="parts-base-uri" as="xs:string" />

  <xsl:template match="/xidml:package">
    <c:archive>
      <xsl:for-each select="xidml:part[@name = 'mimetype'], xidml:part[@name != 'mimetype']">
        <c:entry name="{@name}" href="{resolve-uri(@name, $parts-base-uri)}"
          method="{if (@name = 'mimetype') then 'none' else 'deflated'}" />
      </xsl:for-each>
    </c:archive>
  </xsl:template>

</xsl:stylesheet>
