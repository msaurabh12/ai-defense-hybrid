#!/usr/bin/env bash

sudo openssl req -x509 -nodes \
  -days 365 \
  -newkey rsa:4096 \
  -keyout ./key-files/aid-rte-onprem.key \
  -out ./key-files/aid-rte-onprem.crt \
  -subj "/OU=AI-Def-LAB/CN=${ai-def-hostname}.${ai-def-domain}"  \
  -addext "subjectAltName=IP:${ai-def-service-ip},DNS:${ai-def-hostname}.${ai-def-domain}"
