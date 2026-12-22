#!/usr/bin/env bash
# Regenera las consultas de este pack a partir de las estándar de CodeQL,
# añadiéndoles `import AsyncHandler` para que entiendan express-async-handler.
#
# Uso (desde esta carpeta):  ./actualizar.sh
# Requiere: codeql en el PATH y el pack codeql/javascript-queries descargado
#           (codeql pack download codeql/javascript-queries)
set -euo pipefail
cd "$(dirname "$0")"

ORIG=$(ls -d ~/.codeql/packages/codeql/javascript-queries/*/ | sort -V | tail -1)
echo "Copiando desde $ORIG"

CONSULTAS=(
  CWE-089/SqlInjection           # inyección SQL / NoSQL (MongoDB)
  CWE-094/CodeInjection
  CWE-078/CommandInjection
  CWE-079/ReflectedXss
  CWE-079/StoredXss
  CWE-022/TaintedPath
  CWE-918/RequestForgery
  CWE-601/ServerSideUrlRedirect
  CWE-730/RegExpInjection
  CWE-400/RemotePropertyInjection
  CWE-915/PrototypePollutingAssignment
  CWE-807/ConditionalBypass
  CWE-117/LogInjection
  CWE-209/StackTraceExposure
  CWE-770/MissingRateLimiting
)

rm -rf consultas && mkdir consultas
for q in "${CONSULTAS[@]}"; do
  destino="consultas/$(basename "$q").ql"
  # 1) añade el import justo después de `import javascript`
  # 2) cambia el @id js/xxx -> pps/js/xxx para no chocar con la consulta estándar
  sed -e 's/^import javascript$/import javascript\nimport AsyncHandler/' \
      -e 's/^\( \* @id \)js\//\1pps\/js\//' \
      "$ORIG/Security/$q.ql" > "$destino"
  grep -q '^import AsyncHandler' "$destino" || { echo "ERROR: sin import en $destino"; exit 1; }
done
echo "Generadas ${#CONSULTAS[@]} consultas en consultas/"
