#!/usr/bin/env bash
# Helper wrapper to run the build script from repo root
set -euo pipefail
cd "$(dirname "$0")"
chmod +x build_signed_apk.sh
./build_signed_apk.sh
