#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/android"
# Load key properties
if [ ! -f key.properties ]; then
  echo "key.properties not found!"
  exit 1
fi
source /dev/stdin <<'EOF'
$(sed -n '1,200p' simple_live_app/android/key.properties 2>/dev/null || true)
EOF

# Parse properties (simple parsing)
STORE_FILE=$(grep '^storeFile=' key.properties | cut -d'=' -f2-)
STORE_PASS=$(grep '^storePassword=' key.properties | cut -d'=' -f2-)
KEY_ALIAS=$(grep '^keyAlias=' key.properties | cut -d'=' -f2-)
KEY_PASS=$(grep '^keyPassword=' key.properties | cut -d'=' -f2-)

if [ -z "$STORE_FILE" ] || [ -z "$STORE_PASS" ] || [ -z "$KEY_ALIAS" ] || [ -z "$KEY_PASS" ]; then
  echo "key.properties is missing required fields (storeFile, storePassword, keyAlias, keyPassword)"
  exit 1
fi

# If keystore doesn't exist, generate one using keytool
if [ ! -f "$STORE_FILE" ]; then
  echo "Keystore $STORE_FILE not found — generating a temporary keystore."
  keytool -genkeypair -v \
    -keystore "$STORE_FILE" \
    -storepass "$STORE_PASS" \
    -keypass "$KEY_PASS" \
    -alias "$KEY_ALIAS" \
    -keyalg RSA -keysize 2048 -validity 10000 \
    -dname "CN=Simple Live, OU=Dev, O=ABfuns, L=Unknown, ST=Unknown, C=CN"
  echo "Generated keystore $STORE_FILE"
else
  echo "Using existing keystore $STORE_FILE"
fi

cd ..
# Ensure flutter dependencies
echo "Running flutter pub get..."
flutter pub get

echo "Building release APK..."
flutter build apk --release

APK_PATH="build/app/outputs/flutter-apk/app-release.apk"
if [ -f "$APK_PATH" ]; then
  echo "Build succeeded. APK located at: $APK_PATH"
else
  echo "Build finished but APK not found at $APK_PATH"
  exit 1
fi
