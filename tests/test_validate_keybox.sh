#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
VALIDATOR="$ROOT/module/validate_keybox.sh"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT INT TERM

make_valid_keybox() {
    out=$1
    {
        printf '%s\n' '<AndroidAttestation><Keybox DeviceID="test"><Key algorithm="ecdsa">'
        printf '%s\n' '<PrivateKey format="pem">-----BEGIN PRIVATE KEY-----'
        i=0
        while [ "$i" -lt 60 ]; do
            printf '%s\n' 'QUFBQUFBQUFBQUFBQUFBQUFBQUFBQUFBQUFBQUFBQUFBQUFBQUFBQUFBQUFBQUFB'
            i=$((i + 1))
        done
        printf '%s\n' '-----END PRIVATE KEY-----</PrivateKey>'
        printf '%s\n' '<CertificateChain><Certificate format="pem">'
        printf '%s\n' '-----BEGIN CERTIFICATE-----'
        printf '%s\n' 'QUFBQUFBQUFBQUFBQUFBQUFBQUFBQUFBQUFBQUFBQUFBQUFBQUFBQUFBQUFBQUFB'
        printf '%s\n' '-----END CERTIFICATE-----'
        printf '%s\n' '</Certificate></CertificateChain></Key></Keybox></AndroidAttestation>'
    } > "$out"
}

make_valid_keybox "$TMP/valid.xml"
sh "$VALIDATOR" "$TMP/valid.xml"

sed 's|</Keybox>||' "$TMP/valid.xml" > "$TMP/truncated.xml"
if sh "$VALIDATOR" "$TMP/truncated.xml"; then
    echo "truncated keybox unexpectedly accepted" >&2
    exit 1
fi

{
    printf '%s\n' '<!DOCTYPE Keybox [<!ENTITY external SYSTEM "file:///data/adb/ksu/.allowlist">]>'
    cat "$TMP/valid.xml"
} > "$TMP/entity.xml"
if sh "$VALIDATOR" "$TMP/entity.xml"; then
    echo "keybox with external entity unexpectedly accepted" >&2
    exit 1
fi

printf '%s\n' '<Keybox></Keybox>' > "$TMP/tiny.xml"
if sh "$VALIDATOR" "$TMP/tiny.xml"; then
    echo "undersized keybox unexpectedly accepted" >&2
    exit 1
fi

echo "keybox validator tests passed"
