#!/bin/bash
set -euo pipefail
version="${1:?missing iOS version}"
destination="${2:?missing simulator destination}"
out="build/ui-$version"
mkdir -p "$out"
if [[ "$destination" == generic/* ]]; then
  echo "::warning::iOS $version runtime unavailable, UI tests skipped" | tee "$out/skipped.txt"
  exit 0
fi

# xcodebuild boots the selected simulator and installs the app and test runner.
status=0
xcodebuild test -project HeySiri.xcodeproj -scheme HeySiri \
  -destination "$destination" -parallel-testing-enabled NO \
  -only-testing:HeySiriUITests -resultBundlePath "$out/Tests.xcresult" \
  IPHONEOS_DEPLOYMENT_TARGET="$version" 2>&1 | tee "$out/xcodebuild.log" || status=$?

if [[ -d "$out/Tests.xcresult" ]]; then
  xcrun xcresulttool export attachments --path "$out/Tests.xcresult" \
    --output-path "$out/attachments" || echo "::warning::Check attachments inside Tests.xcresult"
fi
exit "$status"
