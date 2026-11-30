<#
.SYNOPSIS
  Converts a TEI (or other XML) document to IDML with xproc/create-idml-document.xpl.

.DESCRIPTION
  The source document is converted by an XSLT to ict:content and typeset into a new IDML.
  Relative paths are resolved against the current directory, so the script can be run from anywhere.
  The same behaviour is implemented in convert-tei-to-idml.sh (Git Bash, Linux/CI).

.PARAMETER Source
  The XML document to convert (required).

.PARAMETER Stylesheet
  The XSLT producing ict:content (default: xslt/tei/balbin-to-content.xsl in src/).

.PARAMETER Template
  Configuration (idc:template, .xml) or IDML template (.idml) (default: config/balbin-B5.xml).

.PARAMETER Idml
  Optional IDML template added to the configuration.

.PARAMETER Output
  The resulting file (default: result/<name of the source>.idml in src/, .xml with -Format stories).

.PARAMETER Format
  idml (default): the whole IDML; stories: only the IDML Story elements of the text, wrapped in
  xidml:stories (XML).

.PARAMETER Indent
  Indent the stored XML (the parts of the IDML, or the stories); default: no indentation.

.PARAMETER NonBreakingSpaces
  Put a no-break space after the one-letter words a, i, k, o, s, u, v, z in Czech text.

.PARAMETER Parameters
  XSLT parameters as a hashtable name -> XPath expression, e.g.
  @{ 'index-marks' = 'true()'; 'index-mark-position' = "'before'" } (strings in quotes, booleans as true()/false()).

.PARAMETER Processor
  morgana (default) or calabash.

.PARAMETER DebugPath
  Directory for the intermediate documents (ict-content.xml, xidml-input.xml, ...).

.PARAMETER NoValidate
  Skip the Schematron validation.

.PARAMETER ShowManifest
  Print the result port of the pipeline (the manifest of the archive; with -Format stories the URI of
  the stored file).

.EXAMPLE
  ./scripts/convert-tei-to-idml.ps1 -Source content/tei-balbin/miscellanea-decas-ii-liber-i-00-19.full.xml

.EXAMPLE
  ./scripts/convert-tei-to-idml.ps1 content/tei-balbin/miscellanea-decas-ii-liber-i-00-19.full.xml xslt/tei/balbin-to-content.xsl -Output result/kniha.idml -Parameters @{ 'index-marks' = 'true()' }

.EXAMPLE
  ./scripts/convert-tei-to-idml.ps1 content/tei-balbin/miscellanea-decas-ii-liber-i-00-19.full.xml -Format stories -Indent
#>
[CmdletBinding()]
param(
  [Parameter(Mandatory = $true, Position = 0)][string] $Source,
  [Parameter(Position = 1)][string] $Stylesheet,
  [string] $Template,
  [string] $Idml,
  [string] $Output,
  [ValidateSet('idml', 'stories')][string] $Format = 'idml',
  [switch] $Indent,
  [switch] $NonBreakingSpaces,
  [hashtable] $Parameters,
  [ValidateSet('morgana', 'calabash')][string] $Processor = 'morgana',
  [string] $DebugPath,
  [switch] $NoValidate,
  [switch] $ShowManifest
)

$ErrorActionPreference = 'Stop'

# absolute path (relative to the current directory) -> file URI
function ConvertTo-FileUri([string] $Path) {
  $full = [IO.Path]::GetFullPath($Path, (Get-Location).ProviderPath)
  ([Uri] $full).AbsoluteUri
}

$srcDir = Split-Path -Parent $PSScriptRoot   # src/ (this script is in src/scripts)
$pipeline = Join-Path $srcDir 'xproc/create-idml-document.xpl'
if (-not $Stylesheet) { $Stylesheet = Join-Path $srcDir 'xslt/tei/balbin-to-content.xsl' }
if (-not $Template) { $Template = Join-Path $srcDir 'config/balbin-B5.xml' }
if (-not $Output) {
  $extension = if ($Format -eq 'stories') { '.xml' } else { '.idml' }
  $Output = Join-Path $srcDir ('result/' + [IO.Path]::GetFileNameWithoutExtension($Source) + $extension)
}

foreach ($f in @($Source, $Stylesheet, $Template) + @($Idml | Where-Object { $_ })) {
  if (-not (Test-Path -LiteralPath $f -PathType Leaf)) { throw "File not found: $f" }
}

$sourceUri = ConvertTo-FileUri $Source
$stylesheetUri = ConvertTo-FileUri $Stylesheet
$options = [ordered]@{
  'template'    = ConvertTo-FileUri $Template
  'output-path' = ConvertTo-FileUri $Output
  'format'      = $Format
}
if ($Idml) { $options['idml'] = ConvertTo-FileUri $Idml }
if ($DebugPath) { $options['debug-path'] = ConvertTo-FileUri $DebugPath }

# options evaluated as XPath (prefix ?)
$xpathOptions = [ordered]@{}
if ($NoValidate) { $xpathOptions['validate'] = 'false()' }
if ($Indent) { $xpathOptions['indent'] = 'true()' }
if ($NonBreakingSpaces) { $xpathOptions['nonbreaking-spaces'] = 'true()' }
if ($Parameters -and $Parameters.Count) {
  $entries = foreach ($name in $Parameters.Keys) { "xs:QName('$name'):($($Parameters[$name]))" }
  $xpathOptions['parameters'] = 'map{' + ($entries -join ',') + '}'
}

if ($Processor -eq 'morgana') {
  $cmdArgs = @("-input:source=$sourceUri", "-input:stylesheet=$stylesheetUri")
  foreach ($k in $options.Keys) { $cmdArgs += "-option:$k=$($options[$k])" }
  foreach ($k in $xpathOptions.Keys) { $cmdArgs += "-option:$k=?$($xpathOptions[$k])" }
  $cmdArgs = @($pipeline) + $cmdArgs
  $exe = 'Morgana'
} else {
  $cmdArgs = @("--input:source=$sourceUri", "--input:stylesheet=$stylesheetUri", $pipeline)
  foreach ($k in $options.Keys) { $cmdArgs += "$k=$($options[$k])" }
  foreach ($k in $xpathOptions.Keys) { $cmdArgs += "$k=?$($xpathOptions[$k])" }
  $exe = 'xmlcalabash'
}

Write-Host "$exe $($cmdArgs -join ' ')"
if ($ShowManifest) {
  & $exe @cmdArgs
} else {
  & $exe @cmdArgs | Out-Null
}
if ($LASTEXITCODE) {
  Write-Error "Conversion failed (exit code $LASTEXITCODE)."
  exit $LASTEXITCODE
}
Write-Host "$(if ($Format -eq 'stories') { 'Stories' } else { 'IDML' }): $([IO.Path]::GetFullPath($Output, (Get-Location).ProviderPath))"
