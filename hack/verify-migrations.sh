#!/usr/bin/env bash
# Copyright 2026 Google LLC
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

set -euo pipefail
dir=internal/store/postgres/migrations
mapfile -t files < <(find "$dir" -maxdepth 1 -type f -name '*.sql' -printf '%f\n' | sort)
[[ ${#files[@]} -gt 0 ]] || { echo "no PostgreSQL migrations" >&2; exit 1; }
expected=1
for file in "${files[@]}"; do
  [[ "$file" =~ ^[0-9]{6}_[a-z0-9_]+\.sql$ ]] || { echo "invalid migration filename: $file" >&2; exit 1; }
  number=$((10#${file:0:6}))
  (( number == expected )) || { echo "migration numbering gap: expected $(printf '%06d' "$expected"), got $file" >&2; exit 1; }
  content=$(<"$dir/$file")
  grep -q '^-- +goose Up[[:space:]]*$' <<<"$content" || { echo "$file has no goose Up marker" >&2; exit 1; }
  ! grep -Eiq '^--[[:space:]]*\+goose[[:space:]]+Down|^--[[:space:]]*\+goose[[:space:]]+NO TRANSACTION|no transaction|IF[[:space:]]+NOT[[:space:]]+EXISTS|ENVSUB|^[[:space:]]*(BEGIN|COMMIT)([[:space:]]|;|$)' <<<"$content" || { echo "forbidden migration syntax in $file" >&2; exit 1; }
  expected=$((expected + 1))
done

base_ref=${MIGRATION_BASE_REF:-origin/main}
if git rev-parse --verify "$base_ref" >/dev/null 2>&1; then
  base=$(git merge-base HEAD "$base_ref")
  while IFS= read -r old; do
    [[ -n "$old" ]] || continue
    status=$(git diff --name-status "$base"...HEAD -- "$old" | awk 'NR==1 {print $1}')
    [[ "$status" != M && "$status" != D && "$status" != R ]] || { echo "merged migration modified or deleted: $old" >&2; exit 1; }
  done < <(git ls-tree -r --name-only "$base" -- "$dir")
fi
