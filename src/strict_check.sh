#!/bin/sh
# strict_check.sh – full CI-ready C11 check with JSON output

set -e
SRC_DIR="src"
INCLUDE_DIR="include"
REPORT="compliance_report.txt"
JSON="compliance_report.json"

# Choose compiler (Clang catches GNU extensions via -Wgnu, GCC doesn't)
if command -v clang >/dev/null; then
    CC="clang -std=c11 -pedantic-errors -Werror -Wall -Wextra -Wgnu"
else
    CC="gcc -std=c11 -pedantic-errors -Werror -Wall -Wextra"
    echo "⚠️  clang not found – using GCC. GNU extensions may not be caught."
fi

# Init report
echo "Strict C11 Compliance Report" > "$REPORT"
echo "============================" >> "$REPORT"
echo "" >> "$REPORT"

VIOLATIONS=0
FILES=0
FAILED_FILES=""

# Scan both .c and .h files
for file in $(find "$SRC_DIR" "$INCLUDE_DIR" -name "*.c" -o -name "*.h" 2>/dev/null); do
    FILES=$((FILES + 1))
    echo "Checking $file ..." >> "$REPORT"
    if $CC -c "$file" -o /dev/null 2>&1; then
        echo "✅ $file: OK" >> "$REPORT"
    else
        VIOLATIONS=$((VIOLATIONS + 1))
        FAILED_FILES="$FAILED_FILES\"$file\", "
        echo "❌ $file: FAILED" >> "$REPORT"
        $CC -c "$file" -o /dev/null 2>&1 >> "$REPORT" 2>&1
    fi
    echo "" >> "$REPORT"
done

# Status
STATUS=$([ $VIOLATIONS -eq 0 ] && echo "pass" || echo "fail")

echo "============================" >> "$REPORT"
echo "Total files: $FILES" >> "$REPORT"
echo "Violations: $VIOLATIONS" >> "$REPORT"
echo "Status: $STATUS" >> "$REPORT"

# Generate clean JSON (handles empty fail list correctly)
if [ $VIOLATIONS -eq 0 ]; then
    FAILED_JSON="[]"
else
    FAILED_JSON="[${FAILED_FILES%, }]"
fi

cat > "$JSON" << EOM
{
  "total_files": $FILES,
  "violations": $VIOLATIONS,
  "status": "$STATUS",
  "failed_files": $FAILED_JSON
}
EOM

echo ""
echo "📄 Text report: $REPORT"
echo "📊 JSON report: $JSON"
cat "$REPORT"
