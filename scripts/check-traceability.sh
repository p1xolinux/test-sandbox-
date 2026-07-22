#!/usr/bin/env bash
# @req SCI-TRACE-001
# Scan charts/ and ansible/ for @req annotations and validate IDs against requirements.yaml.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REQ_FILE="${ROOT}/requirements.yaml"
SCAN_DIRS=("${ROOT}/charts" "${ROOT}/ansible")

if [[ ! -f "${REQ_FILE}" ]]; then
  echo "ERROR: requirements.yaml not found at ${REQ_FILE}" >&2
  exit 1
fi

# Parse valid requirement IDs from requirements.yaml (lines like: - id: SCI-HELM-001)
mapfile -t VALID_IDS < <(
  awk '
    /^[[:space:]]*-[[:space:]]*id:[[:space:]]*SCI-[A-Z0-9]+-[0-9]+/ {
      line = $0
      sub(/^[[:space:]]*-[[:space:]]*id:[[:space:]]*/, "", line)
      gsub(/[[:space:]]+$/, "", line)
      print line
    }
  ' "${REQ_FILE}" | sort -u
)

if [[ ${#VALID_IDS[@]} -eq 0 ]]; then
  echo "ERROR: no requirement IDs found in ${REQ_FILE}" >&2
  exit 1
fi

declare -A VALID_SET=()
for id in "${VALID_IDS[@]}"; do
  VALID_SET["${id}"]=1
done

echo "Loaded ${#VALID_IDS[@]} requirement IDs from requirements.yaml"
echo "Scanning: charts/ ansible/ (*.yaml, *.yml, *.tpl)"
echo

unannotated=0
orphan_count=0
checked=0

declare -a UNANNOTATED_FILES=()
declare -a ORPHAN_REPORTS=()

# Collect files portably (handles spaces; skips missing dirs)
tmp_list="$(mktemp)"
trap 'rm -f "${tmp_list}"' EXIT

for dir in "${SCAN_DIRS[@]}"; do
  if [[ ! -d "${dir}" ]]; then
    echo "WARNING: scan directory missing: ${dir}" >&2
    continue
  fi
  find "${dir}" \( -name '*.yaml' -o -name '*.yml' -o -name '*.tpl' \) -type f -print >> "${tmp_list}"
done

if [[ ! -s "${tmp_list}" ]]; then
  echo "ERROR: no .yaml/.yml/.tpl files found under charts/ or ansible/" >&2
  exit 1
fi

while IFS= read -r file; do
  [[ -z "${file}" ]] && continue
  checked=$((checked + 1))
  rel="${file#"${ROOT}"/}"
  rel="${rel//\\//}"

  if ! grep -qE '#[[:space:]]*@req[[:space:]]+SCI-' "${file}"; then
    unannotated=$((unannotated + 1))
    UNANNOTATED_FILES+=("${rel}")
    continue
  fi

  # Extract all SCI-* IDs referenced on @req lines (supports comma-separated lists)
  mapfile -t found_ids < <(
    grep -E '#[[:space:]]*@req[[:space:]]+SCI-' "${file}" \
      | grep -oE 'SCI-[A-Z0-9]+-[0-9]+' \
      | sort -u
  )

  if [[ ${#found_ids[@]} -eq 0 ]]; then
    unannotated=$((unannotated + 1))
    UNANNOTATED_FILES+=("${rel}")
    continue
  fi

  for id in "${found_ids[@]}"; do
    if [[ -z "${VALID_SET[${id}]+x}" ]]; then
      orphan_count=$((orphan_count + 1))
      ORPHAN_REPORTS+=("${rel}: ${id}")
    fi
  done
done < "${tmp_list}"

echo "Checked ${checked} file(s)."
echo

if [[ ${unannotated} -gt 0 ]]; then
  echo "FAIL: ${unannotated} file(s) missing '# @req SCI-' annotation:"
  for f in "${UNANNOTATED_FILES[@]}"; do
    echo "  - ${f}"
  done
  echo
fi

if [[ ${orphan_count} -gt 0 ]]; then
  echo "FAIL: ${orphan_count} orphan @req annotation(s) (ID not in requirements.yaml):"
  for entry in "${ORPHAN_REPORTS[@]}"; do
    echo "  - ${entry}"
  done
  echo
fi

if [[ ${unannotated} -gt 0 || ${orphan_count} -gt 0 ]]; then
  echo "Traceability check FAILED."
  exit 1
fi

echo "Traceability check PASSED: all files annotated with valid requirement IDs."
exit 0
