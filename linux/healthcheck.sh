#!/usr/bin/env bash
# Informe rápido del estado de un servidor Linux
# Uso: ./healthcheck.sh   (umbral de aviso configurable con UMBRAL=85)

UMBRAL="${UMBRAL:-85}"
ROJO='\033[0;31m'; VERDE='\033[0;32m'; AMARILLO='\033[1;33m'; NC='\033[0m'

ok()    { echo -e "  ${VERDE}✔${NC} $1"; }
aviso() { echo -e "  ${AMARILLO}!${NC} $1"; }
mal()   { echo -e "  ${ROJO}✘${NC} $1"; }

echo "== $(hostname) · $(date '+%F %T') =="
echo "Sistema: $(. /etc/os-release && echo "$PRETTY_NAME") · kernel $(uname -r)"
echo "Encendido: $(uptime -p)"

echo -e "\n[CPU]"
CARGA=$(cut -d' ' -f1 /proc/loadavg)
NUCLEOS=$(nproc)
echo "  Carga (1 min): $CARGA con $NUCLEOS núcleos"

echo -e "\n[Memoria]"
read -r TOTAL USADA <<<"$(free -m | awk '/^Mem:/ {print $2, $3}')"
PCT=$(( USADA * 100 / TOTAL ))
[ "$PCT" -ge "$UMBRAL" ] && mal "RAM al ${PCT}% (${USADA}/${TOTAL} MB)" || ok "RAM al ${PCT}% (${USADA}/${TOTAL} MB)"

echo -e "\n[Disco]"
df -hP -x tmpfs -x devtmpfs -x overlay | awk 'NR>1 {gsub("%","",$5); print $5, $6, $3"/"$2}' |
while read -r USO MONTAJE DETALLE; do
  if   [ "$USO" -ge "$UMBRAL" ]; then mal  "$MONTAJE al ${USO}% ($DETALLE)"
  elif [ "$USO" -ge 70 ];        then aviso "$MONTAJE al ${USO}% ($DETALLE)"
  else                                ok   "$MONTAJE al ${USO}% ($DETALLE)"; fi
done

echo -e "\n[Servicios]"
if command -v systemctl >/dev/null; then
  FALLIDOS=$(systemctl --failed --no-legend --plain | awk '{print $1}')
  [ -z "$FALLIDOS" ] && ok "Ningún servicio caído" || for s in $FALLIDOS; do mal "Caído: $s"; done
fi

echo -e "\n[Errores recientes del sistema]"
if command -v journalctl >/dev/null; then
  journalctl -p err -n 5 --no-pager -q --since "24 hours ago" 2>/dev/null | sed 's/^/  /' || true
fi
