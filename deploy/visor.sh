#!/usr/bin/env bash
# Publica el visor como sitio estático en un host con nginx.
#
# Uso:
#   ./visor.sh                  # toma ~/visor-index.html
#   ./visor.sh /ruta/index.html # otro archivo
#
# Pide la contraseña de sudo una vez y hace el resto como root.
# Cambiar DOMAIN y GROUP (o pasarlos por entorno) antes de usarlo.

set -euo pipefail

DOMAIN="${DOMAIN:-visor.example.org}"
ROOT="/var/www/${DOMAIN}"
GROUP="${GROUP:-deploy-web}"
CONF="/etc/nginx/sites-available/${DOMAIN}"
ENABLED="/etc/nginx/sites-enabled/${DOMAIN}"

USER_HOME="$HOME"
if [ -n "${SUDO_USER:-}" ]; then
  USER_HOME="$(getent passwd "$SUDO_USER" | cut -d: -f6)"
fi
SOURCE="${1:-${USER_HOME}/visor-index.html}"

if [ "$(id -u)" -ne 0 ]; then
  exec sudo -E bash "$0" "$SOURCE"
fi

# --- comprobaciones -------------------------------------------------------
[ -f "$SOURCE" ] || { echo "no encuentro el archivo: $SOURCE" >&2; exit 1; }
[ "$(stat -c %s "$SOURCE")" -gt 10000 ] || { echo "sospechoso: $SOURCE pesa muy poco" >&2; exit 1; }
grep -qi "</html>" "$SOURCE" || { echo "sospechoso: $SOURCE no parece HTML completo" >&2; exit 1; }
command -v nginx >/dev/null || { echo "nginx no está instalado" >&2; exit 1; }

CERT_NAME=""
for name in "$DOMAIN" "acuare.org"; do
  if [ -f "/etc/letsencrypt/live/${name}/fullchain.pem" ]; then
    CERT_NAME="$name"
    break
  fi
done
if [ -z "$CERT_NAME" ]; then
  CERT_NAME="$(find /etc/letsencrypt/live -mindepth 1 -maxdepth 1 -type d -printf '%f\n' 2>/dev/null | head -1)"
fi
[ -n "$CERT_NAME" ] || { echo "no hay certificados en /etc/letsencrypt/live" >&2; exit 1; }

OWNER="${SUDO_USER:-root}"
getent group "$GROUP" >/dev/null || GROUP="$(id -gn "$OWNER")"

# --- contenido ------------------------------------------------------------
install -d -o root -g "$GROUP" -m 2775 "$ROOT"
install -o "$OWNER" -g "$GROUP" -m 644 "$SOURCE" "${ROOT}/index.html"

# --- vhost ----------------------------------------------------------------
cat > "$CONF" <<EOF
server {
    listen 80;
    listen [::]:80;
    server_name ${DOMAIN};
    return 301 https://\$host\$request_uri;
}

server {
    listen 443 ssl http2;
    listen [::]:443 ssl http2;
    server_name ${DOMAIN};

    root ${ROOT};
    index index.html;
    charset utf-8;

    ssl_certificate     /etc/letsencrypt/live/${CERT_NAME}/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/${CERT_NAME}/privkey.pem;
    ssl_protocols TLSv1.2 TLSv1.3;

    location / {
        try_files \$uri \$uri/ =404;
    }
}
EOF

ln -sfn "$CONF" "$ENABLED"

# --- recarga --------------------------------------------------------------
nginx -t
systemctl reload nginx

# --- comprobación ---------------------------------------------------------
CODE="$(curl -s -o /dev/null -w '%{http_code}' "https://${DOMAIN}/" || echo 000)"
SIZE="$(curl -s "https://${DOMAIN}/" | wc -c || true)"

echo
echo "publicado: https://${DOMAIN}/"
echo "  archivo:  ${ROOT}/index.html ($(stat -c %s "${ROOT}/index.html") bytes)"
echo "  cert:     ${CERT_NAME}"
echo "  http:     ${CODE}"
echo "  servido:  ${SIZE} bytes"
[ "$CODE" = "200" ] || echo "  aviso: esperaba 200" >&2
