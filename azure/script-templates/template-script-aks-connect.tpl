#!/usr/bin/env bash

az aks get-credentials --resource-group ${resource_group} --name ${aks_cluster}

# az aks enable-addons --addons azure-keyvault-secrets-provider --name ${aks_cluster} --resource-group ${resource_group}
