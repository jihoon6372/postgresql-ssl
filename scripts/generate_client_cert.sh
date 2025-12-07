#!/usr/bin/env bash
set -euo pipefail

if [ $# -lt 1 ]; then
  echo "Usage: $0 <CLIENT_CN> [DAYS]"
  exit 2
fi

CLIENT_CN="$1"
DAYS="${2:-365}"
OUTDIR="$(dirname "$0")/../certs"
mkdir -p "$OUTDIR"
cd "$OUTDIR"

if [ ! -f ca.key ] || [ ! -f ca.crt ]; then
  echo "ca.key / ca.crt not found in $OUTDIR — run generate_ca_and_server.sh first"
  exit 1
fi

echo "▶ Generating client key for: $CLIENT_CN"
openssl genrsa -out "${CLIENT_CN}.key" 4096
openssl req -new -key "${CLIENT_CN}.key" -subj "/CN=${CLIENT_CN}" -out "${CLIENT_CN}.csr"
openssl x509 -req -in "${CLIENT_CN}.csr" -CA ca.crt -CAkey ca.key -CAcreateserial -out "${CLIENT_CN}.crt" -days "${DAYS}"

chmod 600 "${CLIENT_CN}.key"
echo "Client cert/key generated: ${CLIENT_CN}.crt, ${CLIENT_CN}.key"


# chmod +x scripts/generate_ca_and_server.sh scripts/generate_client_cert.sh
# ./scripts/generate_ca_and_server.sh
# ./scripts/generate_client_cert.sh myapp_user 365