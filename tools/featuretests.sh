#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
python3 -I "$root/tools/check_let.py"
fail=0
for m in 0 10; do
  out=$("$root/tools/headless.sh" 25 +g_dynamiclights 1 +letzterschutz_startmap "$m" +map Level +wolfmod_test smoke 2>&1 || true)
  if grep -q "WOLFMODTEST smoke PASS" <<< "$out"; then
    echo "PASS [$m]: $(grep 'WOLFMODTEST smoke PASS' <<< "$out" | tail -n1)"
  else
    echo "FAIL [$m]"
    fail=1
  fi
done
"$root/tools/headless.sh" 25 +letzterschutz_startmap "0" +map Level -cmdat "35=save featuretest" >/dev/null 2>&1 || true
out=$("$root/tools/headless.sh" 25 +letzterschutz_startmap "0" +map Level +wolfmod_test smoke -cmdat "10=load featuretest" 2>&1 || true)
if grep -q "WOLFMODTEST smoke PASS" <<< "$out"; then
  echo "PASS [save/load]: roundtrip verified"
else
  echo "FAIL [save/load]"
  fail=1
fi
exit $fail
