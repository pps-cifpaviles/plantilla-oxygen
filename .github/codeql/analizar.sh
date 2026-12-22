#!/usr/bin/env bash
# Analiza la API con CodeQL (estándar + consultas propias para express-async-handler).
# Lo usa el hook de pre-commit, pero también se puede lanzar a mano:
#   .github/codeql/analizar.sh
#
# Falla (exit 1) si hay alertas de nivel "error". Las de nivel "warning"/"note"
# solo se muestran.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

command -v codeql >/dev/null || { echo "CodeQL no está instalado (brew install codeql)"; exit 1; }
command -v jq     >/dev/null || { echo "jq no está instalado (brew install jq)"; exit 1; }

DB=db
SARIF=codeql.sarif

LOG=$(mktemp)
trap 'rm -f "$LOG"' EXIT
ejecutar() { "$@" >"$LOG" 2>&1 || { cat "$LOG"; exit 1; }; }

echo "CodeQL: analizando Oxygen8Service (tarda ~1 min)..."
ejecutar codeql pack install .github/codeql/oxygen-queries
ejecutar codeql database create "$DB" --language=javascript --source-root=Oxygen8Service \
  --overwrite --threads=0
ejecutar codeql database analyze "$DB" \
  codeql/javascript-queries:codeql-suites/javascript-security-extended.qls \
  .github/codeql/oxygen-queries/consultas \
  --format=sarif-latest --output="$SARIF" --threads=0

# El nivel (error/warning/note) está en la regla, no en cada resultado.
ALERTAS='.runs[] |
  ([.tool.driver, .tool.extensions[]?] | map(.rules[]?) |
    map({key: .id, value: (.defaultConfiguration.level // "warning")}) | from_entries) as $nivel |
  .results[] | {nivel: (.level // $nivel[.ruleId] // "warning"), regla: .ruleId,
    sitio: "Oxygen8Service/\(.locations[0].physicalLocation.artifactLocation.uri):\(.locations[0].physicalLocation.region.startLine)",
    texto: (.message.text | split("\n")[0])}'

jq -r "$ALERTAS | \"\(.nivel)\t\(.regla)\t\(.sitio)\t\(.texto)\"" "$SARIF" | sort

errores=$(jq "[$ALERTAS | select(.nivel == \"error\")] | length" "$SARIF")
total=$(jq "[$ALERTAS] | length" "$SARIF")
echo "CodeQL: $total alertas ($errores de nivel error). Informe completo en $SARIF"
[ "$errores" -eq 0 ]
