#!/usr/bin/env bash
# Formats a Java file after Claude edits it, using the Spotless Maven plugin.
# Runs only when: the edited file is .java, jq is installed, and pom.xml configures Spotless.
# Otherwise it does nothing, so it never blocks Claude.

INPUT=$(cat)

command -v jq >/dev/null 2>&1 || exit 0

FILE_PATH=$(printf '%s' "$INPUT" | jq -r '.tool_input.file_path // ""')
case "$FILE_PATH" in
  *.java) ;;
  *) exit 0 ;;
esac

cd "$CLAUDE_PROJECT_DIR" || exit 0
grep -q "spotless-maven-plugin" pom.xml 2>/dev/null || exit 0

MVN="./mvnw"
[ -x "$MVN" ] || MVN="mvn"

# Spotless takes a regex of file paths; format only the edited file.
"$MVN" -q spotless:apply -DspotlessFiles="$(basename "$FILE_PATH")\$" >/dev/null 2>&1 || true
exit 0
