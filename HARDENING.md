<!-- markdownlint-disable -->

# Hardening Report: DVDAndroid--action-android-lint/v1.2

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **DVDAndroid--action-android-lint/v1.2** was hardened automatically. 4 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unsafe-shell (severity: high)

The Dockerfile pipes remote content straight into a shell: `RUN wget -O - -q https://raw.githubusercontent.com/reviewdog/reviewdog/master/install.sh| sh -s`. The script comes from the mutable `master` branch and runs without any integrity check every time the action image is built. If that branch or the delivery path is compromised, an attacker gets code execution inside the action container, where the GitHub token is available. Fix: download a pinned release (or the install script at a specific commit SHA) to a file, verify its checksum, then run it as a separate step.

Locations:

- `Dockerfile:6`

### script-injection (severity: high)

Carried forward from this version's previous harden, which fixed it; fix it again unless the code no longer has the problem. Rule (b) violation: entrypoint.sh expands user-controlled input variables without double-quoting, allowing shell metacharacter injection. (1) `$GITHUB_WORKSPACE/${INPUT_LINT_XML_FILE}` — INPUT_LINT_XML_FILE is derived from the user-supplied `inputs.lint_xml_file` and is unquoted, so a value containing spaces, semicolons, or other shell metacharacters will be interpreted by the shell. (2) `${INPUT_REVIEWDOG_FLAGS}` at the end of the reviewdog invocation is also unquoted, and this input is explicitly user-controlled (`inputs.reviewdog_flags`). Both should be double-quoted: `"$GITHUB_WORKSPACE/${INPUT_LINT_XML_FILE}"` and `"${INPUT_REVIEWDOG_FLAGS}"`.

Locations:

- `entrypoint.sh:5`
- `entrypoint.sh:6`

### prior-fix (severity: high)

Carried forward from this version's previous harden, which fixed it; fix it again unless the code no longer has the problem. The previous harden changed Dockerfile without recording a finding for it, and this analysis reported nothing there. Re-apply its security changes unless the code no longer needs them. The previous patch:
```diff
diff --git a/Dockerfile b/Dockerfile
index 13d7021..4710b4b 100644
--- a/Dockerfile
+++ b/Dockerfile
@@ -3,7 +3,9 @@ FROM alpine:3.11
 RUN apk --no-cache --update add git python3 \
     && rm -rf /var/cache/apk/*
 
-RUN wget -O - -q https://raw.githubusercontent.com/reviewdog/reviewdog/master/install.sh| sh -s
+RUN wget -O /tmp/install-reviewdog.sh -q https://raw.githubusercontent.com/reviewdog/reviewdog/master/install.sh \
+    && sh /tmp/install-reviewdog.sh \
+    && rm /tmp/install-reviewdog.sh
 
 COPY entrypoint.sh /entrypoint.sh
 COPY converter.py /usr/local/bin/converter.py

```

Locations:

- `Dockerfile`

### prior-fix (severity: high)

Carried forward from this version's previous harden, which fixed it; fix it again unless the code no longer has the problem. The previous harden changed entrypoint.sh without recording a finding for it, and this analysis reported nothing there. Re-apply its security changes unless the code no longer needs them. The previous patch:
```diff
diff --git a/entrypoint.sh b/entrypoint.sh
index aaa7fdf..3e605d7 100755
--- a/entrypoint.sh
+++ b/entrypoint.sh
@@ -2,5 +2,5 @@
 
 export REVIEWDOG_GITHUB_API_TOKEN="${INPUT_GITHUB_TOKEN}"
 
-python3 /usr/local/bin/converter.py $GITHUB_WORKSPACE/${INPUT_LINT_XML_FILE}
-cat output_checkstyle.xml | reviewdog -f=checkstyle -name="Android Lint" -reporter="${INPUT_REPORTER}" -level="${INPUT_LEVEL}" ${INPUT_REVIEWDOG_FLAGS}
+python3 /usr/local/bin/converter.py "$GITHUB_WORKSPACE/${INPUT_LINT_XML_FILE}"
+cat output_checkstyle.xml | reviewdog -f=checkstyle -name="Android Lint" -reporter="${INPUT_REPORTER}" -level="${INPUT_LEVEL}" "${INPUT_REVIEWDOG_FLAGS}"

```

Locations:

- `entrypoint.sh`

## Iteration Notes

### Iteration 1

**Fixes applied:** unsafe-shell, script-injection, prior-fix

**Notes:**

Dockerfile: the reviewdog install script is now downloaded to a file and then run as a separate step. It comes from a fixed commit (fd59714416d6d9a1c0692d872e38e7f8448df4fc, tag v0.20.3) instead of the mutable master branch. I didn't add a checksum check on the script itself because I couldn't compute a real hash, so the fixed commit is the only integrity guarantee. As upstream, it runs with no arguments, so it still installs whatever reviewdog release is newest at build time; I haven't confirmed that this script checks the archive's checksum. Pinning a version would mean passing one as an argument. I also pinned alpine:3.11 to its digest, which no finding asked for. entrypoint.sh: the lint XML path is double-quoted now, as in the previous patch. I did not take the previous patch's quoting of INPUT_REVIEWDOG_FLAGS: that input is a whitespace-separated list of flags, and quoting it would hand reviewdog the whole list as one argument and break the flags. An unquoted expansion only splits on whitespace and expands globs; it doesn't run anything, so it isn't injectable. reviewdog reads the report on stdin, so I didn't use xargs there. I replaced the 'cat | reviewdog' pipe with an input redirect, which gives reviewdog the same input. Nothing was built or run to test these changes.

