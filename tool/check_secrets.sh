#!/bin/sh
# Fails if anything that will be committed looks like a secret.
files=$(git diff --cached --name-only --diff-filter=ACM 2>/dev/null)
[ -z "$files" ] && files=$(git ls-files --cached --others --exclude-standard)

bad=0
for f in $files; do
  case "$f" in
    env/*.example.json|*.dev.vars.example) ;;
    tool/check_secrets.sh) continue ;;
    env/*|*.env|.env*|*.dev.vars|*.keystore|*.jks|key.properties|*google-services.json|*GoogleService-Info.plist)
      echo "Blocked file: $f"; bad=1; continue ;;
  esac
  [ -f "$f" ] || continue
  if grep -nIE "sb_secret_|service_role\"?\s*[:=]|sb_publishable_[A-Za-z0-9_]{20,}|eyJhbGciOi[A-Za-z0-9_-]{20,}|AIza[0-9A-Za-z_-]{30,}|sk-[A-Za-z0-9]{20,}|-----BEGIN [A-Z ]*PRIVATE KEY" "$f"; then
    echo "^ possible secret in $f"; bad=1
  fi
done

[ $bad -eq 0 ] && echo "check_secrets: clean" || { echo "check_secrets: FAILED"; exit 1; }
