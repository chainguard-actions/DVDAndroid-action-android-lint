<!-- markdownlint-disable -->

# Hardening Report: DVDAndroid--action-android-lint/v1

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **DVDAndroid--action-android-lint/v1** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unsafe-shell (severity: high)

The Dockerfile downloads the reviewdog install script from the mutable `master` branch and pipes it straight into a shell: `RUN wget -O - -q https://raw.githubusercontent.com/reviewdog/reviewdog/master/install.sh| sh -s`. Remote content runs without being saved first or verified. Fix: download the script to a file from a pinned commit or release, verify its checksum, then run it as a separate step. Better still, install a pinned reviewdog release binary and check its checksum.

Locations:

- `Dockerfile:6`

### prior-fix (severity: high)

Carried forward from this version's previous harden, which fixed it; fix it again unless the code no longer has the problem. The previous harden changed Dockerfile without recording a finding for it, and this analysis reported nothing there. Re-apply its security changes unless the code no longer needs them. The previous patch:
```diff
diff --git a/Dockerfile b/Dockerfile
index 13d7021..b1929c6 100644
--- a/Dockerfile
+++ b/Dockerfile
@@ -3,7 +3,9 @@ FROM alpine:3.11
 RUN apk --no-cache --update add git python3 \
     && rm -rf /var/cache/apk/*
 
-RUN wget -O - -q https://raw.githubusercontent.com/reviewdog/reviewdog/master/install.sh| sh -s
+RUN wget -q -O /tmp/install-reviewdog.sh https://raw.githubusercontent.com/reviewdog/reviewdog/master/install.sh \
+    && sh /tmp/install-reviewdog.sh \
+    && rm /tmp/install-reviewdog.sh
 
 COPY entrypoint.sh /entrypoint.sh
 COPY converter.py /usr/local/bin/converter.py

```

Locations:

- `Dockerfile`

## Iteration Notes

### Iteration 1

**Fixes applied:** unsafe-shell, prior-fix

**Notes:**

Dockerfile: the reviewdog install script is now saved to a file before it runs instead of being piped into sh. It is fetched from a pinned reviewdog commit (fd59714416d6d9a1c0692d872e38e7f8448df4fc, tag v0.20.3) rather than master, and runs as `sh /tmp/install-reviewdog.sh -b /bin v0.20.3`, so a fixed release is installed and the trailing '-s' is gone. The script itself is not checksum-checked. It does check the release archive it downloads against reviewdog's published checksums file. Upstream installed whatever reviewdog release was latest; this now always installs v0.20.3. Added `reviewdog -version` so the image build fails if the install didn't work. The alpine:3.11 base image is also pinned by digest. Nothing was built or run to test this.

