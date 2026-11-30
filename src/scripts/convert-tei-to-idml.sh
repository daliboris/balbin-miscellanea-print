#!/usr/bin/env bash
# Converts a TEI (or other XML) document to IDML with xproc/create-idml-document.xpl.
# Same behaviour as convert-tei-to-idml.ps1 (PowerShell). Relative paths are resolved against the
# current directory.
#
# Usage: scripts/convert-tei-to-idml.sh [options] SOURCE [STYLESHEET]
#   SOURCE              the XML document to convert
#   STYLESHEET          XSLT producing ict:content (default: xslt/tei/balbin-to-content.xsl)
#   -t, --template F    configuration (.xml) or IDML template (.idml) (default: config/balbin-B5.xml)
#   -i, --idml F        IDML template added to the configuration
#   -o, --output F      resulting file (default: result/<name of the source>.idml, .xml with -f stories)
#   -f, --format X      idml (default): the whole IDML; stories: only the IDML Story elements of the
#                       text, wrapped in xidml:stories (XML)
#   -I, --indent        indent the stored XML (default: no indentation)
#   -N, --nbsp          no-break space after the one-letter words a, i, k, o, s, u, v, z in Czech text
#   -p, --param N=EXPR  XSLT parameter, EXPR is XPath ("index-mark-position='before'", index-marks='true()'); repeatable
#   -P, --processor X   morgana (default) or calabash
#   -d, --debug-path D  directory for the intermediate documents
#   -n, --no-validate   skip the Schematron validation
#   -m, --manifest      print the result port (manifest of the archive; URI of the stored stories)
#   -h, --help          this help
set -euo pipefail

usage() { sed -n '2,/^set -euo/p' "$0" | sed '$d' | sed 's/^# \{0,1\}//'; }

src_dir=$(cd "$(dirname "$0")/.." && pwd)   # src/ (this script is in src/scripts)
template="$src_dir/config/balbin-B5.xml"
idml=""
output=""
processor="morgana"
debug_path=""
validate="true"
manifest="false"
format="idml"
indent="false"
nbsp="false"
params=()
positional=()

while [ $# -gt 0 ]; do
  case "$1" in
    -t|--template) template="$2"; shift 2 ;;
    -i|--idml) idml="$2"; shift 2 ;;
    -o|--output) output="$2"; shift 2 ;;
    -p|--param) params+=("$2"); shift 2 ;;
    -P|--processor) processor="$2"; shift 2 ;;
    -d|--debug-path) debug_path="$2"; shift 2 ;;
    -n|--no-validate) validate="false"; shift ;;
    -m|--manifest) manifest="true"; shift ;;
    -f|--format) format="$2"; shift 2 ;;
    -I|--indent) indent="true"; shift ;;
    -N|--nbsp) nbsp="true"; shift ;;
    -h|--help) usage; exit 0 ;;
    -*) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
    *) positional+=("$1"); shift ;;
  esac
done

if [ ${#positional[@]} -lt 1 ] || [ ${#positional[@]} -gt 2 ]; then usage >&2; exit 2; fi
source="${positional[0]}"
stylesheet="${positional[1]:-$src_dir/xslt/tei/balbin-to-content.xsl}"
ext=idml; [ "$format" = "stories" ] && ext=xml
[ -n "$output" ] || output="$src_dir/result/$(basename "${source%.*}").$ext"
case "$processor" in morgana|calabash) ;; *) echo "Processor must be morgana or calabash" >&2; exit 2 ;; esac
case "$format" in idml|stories) ;; *) echo "Format must be idml or stories" >&2; exit 2 ;; esac

for f in "$source" "$stylesheet" "$template" ${idml:+"$idml"}; do
  [ -f "$f" ] || { echo "File not found: $f" >&2; exit 1; }
done

# absolute path (relative to the current directory) -> file URI
file_uri() {
  local p="$1" dir base
  dir=$(dirname "$p"); base=$(basename "$p")
  mkdir -p "$dir" 2>/dev/null || true
  dir=$(cd "$dir" && { pwd -W 2>/dev/null || pwd; })
  p="$dir/$base"
  case "$p" in
    /*) printf 'file://%s' "$p" ;;    # Linux: /home/... -> file:///home/...
    *) printf 'file:///%s' "$p" ;;    # Git Bash (pwd -W): C:/... -> file:///C:/...
  esac | sed 's/ /%20/g'
}

source_uri=$(file_uri "$source")
stylesheet_uri=$(file_uri "$stylesheet")
options=("template=$(file_uri "$template")" "output-path=$(file_uri "$output")" "format=$format")
[ -n "$idml" ] && options+=("idml=$(file_uri "$idml")")
[ -n "$debug_path" ] && options+=("debug-path=$(file_uri "$debug_path/x" | sed 's|/x$||')")

# options evaluated as XPath (prefix ?)
xpath_options=()
[ "$validate" = "false" ] && xpath_options+=("validate=false()")
[ "$indent" = "true" ] && xpath_options+=("indent=true()")
[ "$nbsp" = "true" ] && xpath_options+=("nonbreaking-spaces=true()")
if [ ${#params[@]} -gt 0 ]; then
  entries=""
  for p in "${params[@]}"; do
    name="${p%%=*}"; expr="${p#*=}"
    entries+="${entries:+,}xs:QName('$name'):($expr)"
  done
  xpath_options+=("parameters=map{$entries}")
fi

pipeline="$src_dir/xproc/create-idml-document.xpl"
if [ "$processor" = "morgana" ]; then
  exe=morgana
  args=("$pipeline" "-input:source=$source_uri" "-input:stylesheet=$stylesheet_uri")
  for o in "${options[@]}"; do args+=("-option:$o"); done
  for o in ${xpath_options[@]+"${xpath_options[@]}"}; do args+=("-option:${o%%=*}=?${o#*=}"); done
else
  exe=xmlcalabash
  args=("--input:source=$source_uri" "--input:stylesheet=$stylesheet_uri" "$pipeline")
  for o in "${options[@]}"; do args+=("$o"); done
  for o in ${xpath_options[@]+"${xpath_options[@]}"}; do args+=("${o%%=*}=?${o#*=}"); done
fi

echo "$exe ${args[*]}" >&2
if [ "$manifest" = "true" ]; then
  "$exe" "${args[@]}"
else
  "$exe" "${args[@]}" > /dev/null
fi
label=IDML; [ "$format" = "stories" ] && label=Stories
echo "$label: $output" >&2
