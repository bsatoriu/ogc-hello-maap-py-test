#!/bin/bash
# Reports whether this job's MAAP_PGT authenticates against the MAAP API.
# Prints a hash prefix of the token (it matches personal_access_token.token_hash),
# never the token itself. Optional numeric argument: seconds to sleep between
# the two checks.

mkdir -p output   # the OGC wrapper requires the job to produce ./output*

API_HOST="${MAAP_API_HOST:-api.uat.maap-project.org}"
PYTHON="$(command -v python3 || command -v python)"

SLEEP_SECONDS=0
for arg in "$@"; do
  [[ "$arg" =~ ^[0-9]+$ ]] && SLEEP_SECONDS="$arg"
done

check() {
  "$PYTHON" - "$API_HOST" <<'EOF'
import hashlib, os, sys, urllib.error, urllib.request

token = os.environ.get("MAAP_PGT", "")
url = "https://{}/api/members/self".format(sys.argv[1])
try:
    request = urllib.request.Request(url, headers={"proxy-ticket": token})
    with urllib.request.urlopen(request, timeout=30) as response:
        result = response.status
except urllib.error.HTTPError as e:
    result = e.code
except Exception as e:
    result = "error: {}".format(e)
print("token {}: {}".format(hashlib.sha256(token.encode()).hexdigest()[:8], result))
EOF
}

{
  echo "api host: $API_HOST"
  check
  sleep "$SLEEP_SECONDS"
  check
} 2>&1 | tee output/result.txt
