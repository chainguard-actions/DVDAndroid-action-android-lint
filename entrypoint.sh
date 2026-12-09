#!/bin/sh

export REVIEWDOG_GITHUB_API_TOKEN="${INPUT_GITHUB_TOKEN}"

python3 /usr/local/bin/converter.py "$GITHUB_WORKSPACE/${INPUT_LINT_XML_FILE}"
# INPUT_REVIEWDOG_FLAGS is a whitespace-separated list of flags; it is intentionally
# left unquoted so it splits into separate arguments as upstream did. An unquoted
# expansion only word-splits; it does not evaluate ;, |, $(...) or backticks.
# shellcheck disable=SC2086
reviewdog -f=checkstyle -name="Android Lint" -reporter="${INPUT_REPORTER}" -level="${INPUT_LEVEL}" ${INPUT_REVIEWDOG_FLAGS} < output_checkstyle.xml
