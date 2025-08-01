#!/bin/bash

# NOTE: requites jq and curl

RESOURCE="https://graph.microsoft.com"
TOKEN_URL="http://localhost:40342/metadata/identity/oauth2/token?resource=$RESOURCE&api-version=2020-06-01"
AUTH_FILE=$(curl -s -D - -H "Metadata: True" $TOKEN_URL -o /dev/null | grep -i "Www-Authenticate: " | cut -f2 -d"=" | tr -d '\r')
#echo "debug: token file is $AUTH_FILE"
AUTH=$(cat $AUTH_FILE)
JSON_RESULT=$(curl -s -H "Authorization: Basic $AUTH" -H "Metadata: True" $TOKEN_URL)
ACCESS_TOKEN=$(echo -n $JSON_RESULT | jq .access_token | tr -d '"')
#echo "debug: access token is '$ACCESS_TOKEN'"
CLAIMS_JSON_B64=$(echo -n $ACCESS_TOKEN | cut -f2 -d"." | tr -- '-_' '+/')
#echo "debug: claims JSON BASE64: $CLAIMS_JSON_B64"
LEN=$(echo -n $CLAIMS_JSON_B64 | wc -c)
if [ "$(( $LEN % 4 ))" == "0" ]
then
	PADNO=0
else
	PADNO=$(( 4 - ( $LEN % 4 ) ))
fi
#echo "debug: len=$LEN"
#echo "debug: padding to add=$PADNO"
for i in $(seq 1 $PADNO )
do
	CLAIMS_JSON_B64=$(echo -n ${CLAIMS_JSON_B64}=)
done
#echo "debug: padded base64: '$CLAIMS_JSON_B64'"
CLAIMS_JSON=$(echo -n $CLAIMS_JSON_B64 | base64 -d)
echo $CLAIMS_JSON | jq
