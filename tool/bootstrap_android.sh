#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
export PATH="/opt/flutter/bin:$PATH"

flutter create . --project-name hg_bac_5min --org dz.hg5min --platforms android --overwrite

# applicationId already dz.hg5min.hg_bac_5min from org+name — force dz.hg5min.app
APP_GRADLE="android/app/build.gradle.kts"
if [[ -f "$APP_GRADLE" ]]; then
  sed -i 's/namespace = ".*"/namespace = "dz.hg5min.app"/' "$APP_GRADLE"
  sed -i 's/applicationId = ".*"/applicationId = "dz.hg5min.app"/' "$APP_GRADLE"
  sed -i 's/minSdk = flutter.minSdkVersion/minSdk = 23/' "$APP_GRADLE"
fi

MANIFEST="android/app/src/main/AndroidManifest.xml"
python3 - <<'PY'
from pathlib import Path
p = Path("android/app/src/main/AndroidManifest.xml")
t = p.read_text()
if "com.google.android.gms.ads.APPLICATION_ID" not in t:
    needle = "<application"
    # insert after <application ...>
    idx = t.find("<application")
    end = t.find(">", idx)
    insert = '''
        android:supportsRtl="true">
        <meta-data
            android:name="com.google.android.gms.ads.APPLICATION_ID"
            android:value="ca-app-pub-3940256099942544~3347511713"/>
'''
    # If application tag already closed on same line, handle both
    if t[end-1] == "/":
        pass
    # Replace first `>` of application with extra attrs if needed
    head, rest = t[:end], t[end:]
    if "supportsRtl" not in head:
        head = head.replace("<application", '<application android:supportsRtl="true"', 1)
    if rest.startswith(">"):
        rest = ">" + """
        <meta-data
            android:name="com.google.android.gms.ads.APPLICATION_ID"
            android:value="ca-app-pub-3940256099942544~3347511713"/>
""" + rest[1:]
    p.write_text(head + rest)
print("manifest patched")
PY

# Label
for xml in android/app/src/main/res/values/strings.xml android/app/src/main/AndroidManifest.xml; do
  [[ -f "$xml" ]] || continue
  sed -i 's/android:label="[^"]*"/android:label="HG 5 دقائق"/' "$xml" || true
done
if [[ -f android/app/src/main/res/values/strings.xml ]]; then
  sed -i 's/<string name="app_name">.*<\/string>/<string name="app_name">HG 5 دقائق<\/string>/' android/app/src/main/res/values/strings.xml || true
fi

cat > android/key.properties.example <<'EOF'
storePassword=change-me
keyPassword=change-me
keyAlias=upload
storeFile=upload.jks
EOF

echo "bootstrap android done"
