#!/bin/bash
set -euo pipefail

DESTINATION="${1:-}"
ZONE_ID="${CLOUDFLARE_ZONE_ID:-}"
API_TOKEN="${CLOUDFLARE_API_TOKEN:-}"
ZONE_NAME="${CLOUDFLARE_ZONE_NAME:-sksenthilmk11.online}"
API="https://api.cloudflare.com/client/v4"

if [ -z "$DESTINATION" ]; then
  echo "Usage: CLOUDFLARE_API_TOKEN=... CLOUDFLARE_ZONE_ID=... ./configure-email-routing.sh DESTINATION_EMAIL" >&2
  exit 1
fi

if [[ ! "$DESTINATION" =~ ^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$ ]]; then
  echo "Invalid destination email address: $DESTINATION" >&2
  exit 1
fi

if [ -z "$API_TOKEN" ]; then
  echo "CLOUDFLARE_API_TOKEN is required." >&2
  exit 1
fi

if [ -z "$ZONE_ID" ]; then
  echo "Looking up zone $ZONE_NAME..."
  ZONE_RESPONSE="$(curl -fsS -H "Authorization: Bearer $API_TOKEN" \
    "$API/zones?name=$ZONE_NAME")"
  ZONE_ID="$(printf '%s' "$ZONE_RESPONSE" | python3 -c '
import json, sys
data = json.load(sys.stdin)
zones = data.get("result", [])
print(zones[0]["id"] if zones else "")
')"
  if [ -z "$ZONE_ID" ]; then
    echo "Cloudflare zone $ZONE_NAME was not found for this API token." >&2
    exit 1
  fi
fi

echo "Creating destination address..."
curl -fsS -X POST "$API/zones/$ZONE_ID/email/routing/addresses" \
  -H "Authorization: Bearer $API_TOKEN" \
  -H "Content-Type: application/json" \
  --data "{\"email\":\"$DESTINATION\"}" >/dev/null

echo "Enabling Email Routing..."
curl -fsS -X PUT "$API/zones/$ZONE_ID/email/routing/settings" \
  -H "Authorization: Bearer $API_TOKEN" \
  -H "Content-Type: application/json" \
  --data '{"enabled":true}' >/dev/null

echo "Provisioning Email Routing DNS records..."
curl -fsS -X POST "$API/zones/$ZONE_ID/email/routing/dns" \
  -H "Authorization: Bearer $API_TOKEN" >/dev/null

echo "Creating catch-all Gmail forwarding rule..."
curl -fsS -X POST "$API/zones/$ZONE_ID/email/routing/rules" \
  -H "Authorization: Bearer $API_TOKEN" \
  -H "Content-Type: application/json" \
  --data "{
    \"name\":\"Catch-all Gmail forwarding\",
    \"enabled\":true,
    \"matchers\":[{\"type\":\"all\"}],
    \"actions\":[{\"type\":\"forward\",\"value\":[\"$DESTINATION\"]}]
  }" >/dev/null

echo "Email Routing configured. Verify $DESTINATION from Cloudflare's email."
