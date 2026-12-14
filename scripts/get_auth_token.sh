#!/bin/bash
# $1 - stage - prod, test or dev

# define endpoints
case $1 in
prod)
  auth_endpoint="${AUTH_URL_PROD:?set AUTH_URL_PROD}/realms/kontur/protocol/openid-connect/token"
  ;;
test)
  auth_endpoint="${AUTH_URL_TEST:?set AUTH_URL_TEST}/realms/test/protocol/openid-connect/token"
  ;;
dev)
  auth_endpoint="${AUTH_URL_DEV:?set AUTH_URL_DEV}/realms/dev/protocol/openid-connect/token"
  ;;
*)
  echo "Error. Unsupported realm"
  exit 1
  ;;
esac

# Get token
if [[ "$1" == "prod" ]]; then
  token_request_content=$(curl -s -d "client_id=kontur_platform&username=$DN_USERNAME&grant_type=password" \
                        --data-urlencode "password=$DN_PROD_PASSWORD" \
                        -H "Content-Type: application/x-www-form-urlencoded" \
                        -X POST ${auth_endpoint})
else
  token_request_content=$(curl -s -d "client_id=kontur_platform&username=$DN_USERNAME&grant_type=password" \
                        --data-urlencode "password=$DN_PASSWORD" \
                        -H "Content-Type: application/x-www-form-urlencoded" \
                        -X POST ${auth_endpoint})
fi

token=$(jq -r '.access_token // empty' <<<"$token_request_content")
if [[ -z "$token" ]]; then
  echo "Error. Impossible to get auth token"
  exit 1
fi

echo "$token"

exit 0