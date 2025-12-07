#!/usr/bin/env bash
set -euo pipefail

OUTDIR="$(dirname "$0")/../certs"

echo "▶ Creating certs directory: $OUTDIR"
mkdir -p "$OUTDIR"
cd "$OUTDIR"

echo "▶ Generating CA (ca.key / ca.crt)"
openssl genrsa -out ca.key 4096
openssl req -x509 -new -nodes -key ca.key -days 3650 -subj "/CN=Postgres-CA" -out ca.crt

echo "▶ Generating server key/csr and signing with CA"
openssl genrsa -out server.key 4096
openssl req -new -key server.key -subj "/CN=localhost" -out server.csr

# SAN (Subject Alternative Name) 설정 파일 생성
cat > server_ext.cnf <<EOF
subjectAltName = @alt_names

[alt_names]
DNS.1 = localhost
DNS.2 = postgres-server
DNS.3 = postgres
IP.1 = 127.0.0.1
IP.2 = ::1
EOF

openssl x509 -req -in server.csr -CA ca.crt -CAkey ca.key -CAcreateserial \
  -out server.crt -days 730 -extfile server_ext.cnf

# 권한 제한
# chmod 600 server.key

echo "Generated files in: $OUTDIR"
ls -l