#!/usr/bin/env bash
# Generates a release keystore for RealMotion AI Mobile.
# Run once, then keep the .jks file and its passwords safe and offline.
set -euo pipefail

KEYSTORE="${1:-realmotion-release.jks}"
ALIAS="${2:-realmotion}"

if [ -f "$KEYSTORE" ]; then
  echo "Refusing to overwrite existing $KEYSTORE"
  exit 1
fi

echo "Creating $KEYSTORE (alias: $ALIAS)."
echo "You will be asked for a store password and a key password."
echo

keytool -genkeypair -v \
  -keystore "$KEYSTORE" \
  -alias "$ALIAS" \
  -keyalg RSA \
  -keysize 2048 \
  -validity 10000 \
  -dname "CN=RealMotion AI, OU=Mobile, O=RealMotion, L=, ST=, C="

echo
echo "Done. Now create keystore.properties:"
echo "  cp keystore.properties.example keystore.properties"
echo "and fill in storeFile=$KEYSTORE, keyAlias=$ALIAS and your passwords."
echo
echo "Back up $KEYSTORE offline. Never commit it. Never share its passwords."
