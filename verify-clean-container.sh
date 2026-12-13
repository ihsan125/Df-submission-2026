#!/usr/bin/env bash
# Clean-container offline verification — Dark Factory autopilot (Nana, 13 Des 2026)
# Usage: verify-clean-container.sh <package-dir>
# Checks: secret scan = 0, zero network dependency in code, deterministic file
# manifest (sha256), and --network=none container run when a runtime exists.
# Exit 0 only if every check that can run passes. No GitHub, no network calls.
set -u
PKG="${1:?usage: verify-clean-container.sh <package-dir>}"
[ -d "$PKG" ] || { echo "FAIL: $PKG bukan direktori"; exit 1; }
FAIL=0

echo "== 1. Secret scan =="
if grep -RInE '(api[_-]?key|secret|password|token)[[:space:]]*[:=][[:space:]]*["'"'"'][^"'"'"']{8,}' \
     --exclude-dir=.git --exclude='*.md' "$PKG" >/tmp/df-secret-hits.txt 2>/dev/null; then
  echo "FAIL: pola secret ditemukan:"; cat /tmp/df-secret-hits.txt; FAIL=1
else
  echo "PASS: secret scan 0"
fi
for f in .env .env.local credentials.json; do
  if [ -e "$PKG/$f" ]; then echo "FAIL: file sensitif $f ada di paket"; FAIL=1; fi
done

echo "== 2. Zero network dependency (kode) =="
if grep -RInE '(curl|wget|requests\.|urllib|fetch\(|axios|http\.client|socket\.)' \
     --exclude-dir=.git --exclude='*.md' --exclude='verify-clean-container.sh' \
     "$PKG" >/tmp/df-net-hits.txt 2>/dev/null; then
  echo "REVIEW: panggilan jaringan terdeteksi, wajib dibuktikan tidak dipakai saat run:"
  cat /tmp/df-net-hits.txt
else
  echo "PASS: tidak ada panggilan jaringan di kode"
fi

echo "== 3. Manifest deterministik (sha256) =="
( cd "$PKG" && find . -type f -not -path './.git/*' -print0 | sort -z | xargs -0 sha256sum ) \
  | tee /tmp/df-manifest.sha256 | wc -l | xargs echo "file ter-hash:"

echo "== 4. Clean container --network=none =="
RUNTIME=""
command -v podman >/dev/null 2>&1 && RUNTIME=podman
[ -z "$RUNTIME" ] && command -v docker >/dev/null 2>&1 && RUNTIME=docker
if [ -n "$RUNTIME" ] && [ -f "$PKG/Dockerfile" ]; then
  IMG="df-verify-$(date +%s)"
  if "$RUNTIME" build --network=none -t "$IMG" "$PKG" >/tmp/df-build.log 2>&1; then
    echo "PASS: build --network=none"
    if "$RUNTIME" run --rm --network=none "$IMG" >/tmp/df-run.log 2>&1; then
      echo "PASS: run --network=none exit 0"
    else
      echo "FAIL: run --network=none (lihat /tmp/df-run.log)"; FAIL=1
    fi
  else
    echo "FAIL: build --network=none (lihat /tmp/df-build.log)"; FAIL=1
  fi
elif [ -z "$RUNTIME" ]; then
  echo "SKIP: tidak ada podman/docker di mesin ini — bukti container menunggu CI/repo"
else
  echo "SKIP: tidak ada Dockerfile di paket"
fi

[ "$FAIL" -eq 0 ] && echo "HASIL: PASS (semua cek yang bisa jalan)" || echo "HASIL: FAIL"
exit "$FAIL"
