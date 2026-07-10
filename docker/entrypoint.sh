#!/usr/bin/env bash

set -euo pipefail

RED='\033[0;31m'
GREEN="\e[32m"
YELLOW="\e[33m"
ENDCOLOR="\e[0m"

# Function helpers
function create_new_user(){
    groupadd -g "${DEMO_API_MAIN_SYSTEM_USER_ID}" "${DEMO_API_MAIN_SYSTEM_USER_NAME}"
    useradd -u "${DEMO_API_MAIN_SYSTEM_USER_ID}" -g "${DEMO_API_MAIN_SYSTEM_USER_ID}" -s /bin/bash -m "${DEMO_API_MAIN_SYSTEM_USER_NAME}"
    usermod -aG sudo "${DEMO_API_MAIN_SYSTEM_USER_NAME}"
    echo "${DEMO_API_MAIN_SYSTEM_USER_NAME}:${DEMO_API_MAIN_SYSTEM_USER_PASSWORD}" | chpasswd
}

MISSING_VARS=()

[ -z "${DEMO_API_MAIN_SYSTEM_USER_ID}" ] && \
    MISSING_VARS+=("DEMO_API_MAIN_SYSTEM_USER_ID")

[ -z "${DEMO_API_MAIN_SYSTEM_USER_NAME}" ] && \
    MISSING_VARS+=("DEMO_API_MAIN_SYSTEM_USER_NAME")

[ -z "${DEMO_API_MAIN_SYSTEM_USER_PASSWORD}" ] && \
    MISSING_VARS+=("DEMO_API_MAIN_SYSTEM_USER_PASSWORD")

if [ ${#MISSING_VARS[@]} -gt 0 ]; then
    echo -e "${RED}+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++${ENDCOLOR}"
    echo -e "${RED}+                    CONFIG ERROR                             +${ENDCOLOR}"
    echo -e "${RED}+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++${ENDCOLOR}"

    echo -e "${RED}The following required variables are not set:${ENDCOLOR}"

    for VAR in "${MISSING_VARS[@]}"; do
        echo -e "${RED}- ${VAR}${ENDCOLOR}"
    done

    exit 1
fi

# Create user and group for unifying file access rights on the host and in the container
if ! getent passwd "$DEMO_API_MAIN_SYSTEM_USER_NAME" > /dev/null ; then
    create_new_user
fi
#unify_access_rights

cd /app || exit 1

echo -e "${YELLOW}Waiting for PostgreSQL...${ENDCOLOR}"

until pg_isready \
  -h "${DB_HOST:-postgres}" \
  -p "${DB_PORT:-5432}" \
  -U "${DB_USER:-app}" >/dev/null 2>&1
do
  sleep 1
done

if find /app/migrations -name '*.up.sql' | grep -q .; then
    migrate \
        -path=/app/migrations \
        -database="$DB_DSN" \
        up
else
    echo "No migrations found. Skipping."
fi

echo -e "${GREEN}+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++${ENDCOLOR}"
echo -e "${GREEN}+                     DONE (dev vesion)                       +${ENDCOLOR}"
echo -e "${GREEN}+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++${ENDCOLOR}"

echo -e "${GREEN}+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++${ENDCOLOR}"
echo -e "${GREEN}+                     Have a nice job :)                      +${ENDCOLOR}"
echo -e "${GREEN}+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++${ENDCOLOR}"


exec gosu "${DEMO_API_MAIN_SYSTEM_USER_NAME}" air