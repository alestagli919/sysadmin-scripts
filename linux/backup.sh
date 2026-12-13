#!/usr/bin/env bash
# Copia de seguridad comprimida con rotación
# Uso: sudo ./backup.sh /ruta1 [/ruta2 ...]
set -euo pipefail

DESTINO="${DESTINO:-/var/backups/auto}"   # dónde se guardan las copias
DIAS="${DIAS:-7}"                         # cuántos días se conservan
FECHA="$(date +%Y-%m-%d_%H-%M)"
HOST="$(hostname -s)"

if [ "$#" -eq 0 ]; then
  echo "Uso: $0 /carpeta1 [/carpeta2 ...]" >&2
  exit 1
fi

mkdir -p "$DESTINO"
ARCHIVO="$DESTINO/${HOST}_${FECHA}.tar.gz"

echo "[$(date '+%F %T')] Iniciando copia de: $*"
tar -czpf "$ARCHIVO" "$@" 2>/dev/null || { echo "ERROR: falló tar" >&2; exit 2; }

# Comprobar que el fichero se puede leer (copia íntegra)
if tar -tzf "$ARCHIVO" >/dev/null; then
  echo "Copia correcta: $ARCHIVO ($(du -h "$ARCHIVO" | cut -f1))"
else
  echo "ERROR: la copia está dañada" >&2
  exit 3
fi

# Rotación: borrar copias con más de $DIAS días
BORRADAS=$(find "$DESTINO" -name "${HOST}_*.tar.gz" -mtime +"$DIAS" -print -delete | wc -l)
echo "Copias antiguas eliminadas: $BORRADAS"
echo "[$(date '+%F %T')] Fin"
