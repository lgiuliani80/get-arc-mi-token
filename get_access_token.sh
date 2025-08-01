#!/bin/bash

if [ -z "$1" ]; then
  echo "Usage: $0 <resource>"
  echo ""
  echo "Example:"
  echo "$0 https://graph.microsoft.com"
  echo ""
  exit 1
fi

RESOURCE=$1
TOKEN_URL="http://localhost:40342/metadata/identity/oauth2/token?resource=${RESOURCE}&api-version=2020-06-01"
AUTH_FILE=$(curl -s -D - -H "Metadata: True" $TOKEN_URL -o /dev/null | grep -i "Www-Authenticate: " | cut -f2 -d"=" | tr -d '\r')
AUTH=$(cat $AUTH_FILE)

curl -s -H "Authorization: Basic $AUTH" -H "Metadata: True" $TOKEN_URL | jq
