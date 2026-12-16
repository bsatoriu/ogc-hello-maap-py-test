#!/bin/bash
check() {
  echo "token $(echo -n "$MAAP_PGT" | sha256sum | cut -c1-8): $(curl -s -o /dev/null -w '%{http_code}' \
    -H "proxy-ticket: $MAAP_PGT" https://api.uat.maap-project.org/api/members/self)"
}
check
sleep "${1:-0}"
check
