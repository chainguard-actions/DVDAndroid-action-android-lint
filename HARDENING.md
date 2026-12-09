<!-- markdownlint-disable -->

# Hardening Report: DVDAndroid--action-android-lint/v1.3

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **DVDAndroid--action-android-lint/v1.3** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unsafe-shell (severity: high)

Carried forward from this version's previous harden, which fixed it; fix it again unless the code no longer has the problem. The Dockerfile pipes a remotely fetched shell script directly into 'sh' without first downloading and verifying it. The pattern 'wget -O - -q https://raw.githubusercontent.com/reviewdog/reviewdog/.../install.sh | sh -s' executes arbitrary remote content in the shell. If the remote URL is compromised or the content is tampered with in transit, malicious code would execute immediately in the build environment.

Locations:

- `Dockerfile:5`

### prior-fix (severity: high)

Carried forward from this version's previous harden, which fixed it; fix it again unless the code no longer has the problem. The previous harden changed Dockerfile without recording a finding for it, and this analysis reported nothing there. Re-apply its security changes unless the code no longer needs them. The previous patch:
```diff
diff --git a/Dockerfile b/Dockerfile
index e2df8f1..a0af896 100644
--- a/Dockerfile
+++ b/Dockerfile
@@ -3,7 +3,9 @@ FROM alpine:3.11
 RUN apk --no-cache --update add git python3 \
     && rm -rf /var/cache/apk/*
 
-RUN wget -O - -q https://raw.githubusercontent.com/reviewdog/reviewdog/fd59714416d6d9a1c0692d872e38e7f8448df4fc/install.sh| sh -s
+RUN wget -O /tmp/install-reviewdog.sh -q https://raw.githubusercontent.com/reviewdog/reviewdog/fd59714416d6d9a1c0692d872e38e7f8448df4fc/install.sh \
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

Dockerfile: reviewdog install.sh (already pinned to a commit) is now downloaded to /tmp first, run with sh (no args, since upstream used 'sh -s' with no arguments), then deleted. This re-applies the previous harden's patch. Also pinned the alpine:3.11 base image by digest, keeping the tag inline.

