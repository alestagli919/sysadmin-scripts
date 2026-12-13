#!/usr/bin/env bash
# Diagnóstico de red paso a paso: dice en qué punto falla la conexión
# Uso: ./diagnostico-red.sh [dominio_de_prueba]

DOMINIO="${1:-google.com}"
ok()  { echo -e "\033[0;32m✔\033[0m $1"; }
mal() { echo -e "\033[0;31m✘\033[0m $1"; echo "   → $2"; exit 1; }

# 1. Interfaz e IP
IFACE=$(ip route show default 2>/dev/null | awk '{print $5; exit}')
IP=$(ip -4 -o addr show "${IFACE:-lo}" 2>/dev/null | awk '{print $4}')
[ -n "$IP" ] && ok "Interfaz $IFACE con IP $IP" \
  || mal "No hay IP" "Revisa el cable/WiFi o el DHCP (sudo dhclient -v)"

# 2. Puerta de enlace
GW=$(ip route show default | awk '{print $3; exit}')
ping -c2 -W2 "$GW" &>/dev/null && ok "Puerta de enlace $GW responde" \
  || mal "La puerta de enlace $GW no responde" "Problema en la red local: router, switch o VLAN"

# 3. Salida a Internet por IP
ping -c2 -W2 1.1.1.1 &>/dev/null && ok "Hay salida a Internet (1.1.1.1)" \
  || mal "Sin salida a Internet" "El router no tiene conexión o un firewall la bloquea"

# 4. DNS
DNS=$(grep -m1 '^nameserver' /etc/resolv.conf | awk '{print $2}')
getent hosts "$DOMINIO" &>/dev/null && ok "DNS resuelve $DOMINIO (servidor $DNS)" \
  || mal "El DNS no resuelve $DOMINIO" "Prueba otro DNS en /etc/resolv.conf o netplan (p. ej. 1.1.1.1)"

# 5. HTTPS
curl -s -o /dev/null -m5 "https://$DOMINIO" && ok "HTTPS a $DOMINIO correcto" \
  || mal "No conecta por HTTPS" "Revisa proxy, firewall (puerto 443) o la hora del sistema"

echo "Todo correcto: la red funciona."
