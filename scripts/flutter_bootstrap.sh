#!/bin/bash
set -eu
if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then exit 0; fi
export PATH="/opt/flutter/bin:$PATH"
node scripts/prepare-web.mjs
flutter pub get
