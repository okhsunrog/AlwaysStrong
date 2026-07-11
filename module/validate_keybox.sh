#!/system/bin/sh

# Conservative structural validation for a downloaded Android attestation
# keybox. This does not claim that Google currently trusts the certificates;
# it only rejects truncated, malformed-looking, or unexpectedly large input
# before TEESimulator parses it inside keystore2.

FILE=$1
[ -n "$FILE" ] && [ -s "$FILE" ] || exit 1

SIZE=$(wc -c < "$FILE" 2>/dev/null)
case "$SIZE" in
    ''|*[!0-9]*) exit 1 ;;
esac
[ "$SIZE" -ge 1024 ] && [ "$SIZE" -le 262144 ] || exit 1

# Do not accept external entity declarations in remotely supplied XML.
grep -qiE '<!DOCTYPE|<!ENTITY' "$FILE" && exit 1

grep -q '<Keybox' "$FILE" || exit 1
grep -q '</Keybox>' "$FILE" || exit 1
grep -q '<Key[ >]' "$FILE" || exit 1
grep -q '<PrivateKey[ >]' "$FILE" || exit 1
grep -q -- '-----BEGIN .*PRIVATE KEY-----' "$FILE" || exit 1
grep -q -- '-----END .*PRIVATE KEY-----' "$FILE" || exit 1
grep -q '<CertificateChain' "$FILE" || exit 1
grep -q -- '-----BEGIN CERTIFICATE-----' "$FILE" || exit 1
grep -q -- '-----END CERTIFICATE-----' "$FILE" || exit 1

exit 0
