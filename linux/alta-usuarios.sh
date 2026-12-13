#!/usr/bin/env bash
# Alta masiva de usuarios desde un CSV
# Formato CSV: usuario,nombre completo,grupo
# Uso: sudo ./alta-usuarios.sh usuarios.csv
set -euo pipefail

CSV="${1:?Uso: $0 usuarios.csv}"
[ "$(id -u)" -eq 0 ] || { echo "Ejecuta como root (sudo)" >&2; exit 1; }
SALIDA="credenciales_$(date +%F).txt"
: > "$SALIDA"; chmod 600 "$SALIDA"

tail -n +2 "$CSV" | while IFS=, read -r USUARIO NOMBRE GRUPO; do
  [ -z "$USUARIO" ] && continue
  getent group "$GRUPO" >/dev/null || { groupadd "$GRUPO"; echo "Grupo creado: $GRUPO"; }

  if id "$USUARIO" &>/dev/null; then
    echo "Ya existe, se omite: $USUARIO"
    continue
  fi

  CLAVE=$(openssl rand -base64 12)
  useradd -m -s /bin/bash -c "$NOMBRE" -g "$GRUPO" "$USUARIO"
  echo "$USUARIO:$CLAVE" | chpasswd
  chage -d 0 "$USUARIO"            # obliga a cambiarla en el primer inicio
  echo "$USUARIO,$CLAVE" >> "$SALIDA"
  echo "Usuario creado: $USUARIO ($NOMBRE) en $GRUPO"
done

echo "Contraseñas temporales guardadas en $SALIDA (solo legible por root)"
