#!/bin/bash
set -e
P=lhf-alugueis
cd "$(dirname "$0")"
gcloud config set project $P >/dev/null
OWNER=$(gcloud config get-value account 2>/dev/null)
sed "s/__OWNER_EMAIL__/$OWNER/" firestore.rules > /tmp/rules.out && cp /tmp/rules.out firestore.rules
gcloud services enable firestore.googleapis.com firebasehosting.googleapis.com identitytoolkit.googleapis.com --project $P
gcloud firestore databases describe --project $P >/dev/null 2>&1 || gcloud firestore databases create --location=southamerica-east1 --project $P
APPID=$(firebase apps:list WEB --project $P --json | jq -r '.result[0].appId // empty')
if [ -z "$APPID" ]; then APPID=$(firebase apps:create WEB "LHF Alugueis" --project $P --json | jq -r '.result.appId'); fi
CFG=$(firebase apps:sdkconfig WEB "$APPID" --project $P --json | jq -c '.result.sdkConfig // .result')
echo "window.FIREBASE_CONFIG = $CFG;" > public/config.js
cat public/config.js | head -c 200; echo
firebase deploy --only hosting,firestore:rules --project $P --non-interactive
echo DEPLOY_OK
