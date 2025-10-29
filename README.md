# Solution Azure API Management + Event Hub avec Connectivité Privée

Cette solution azd provisionne une infrastructure Azure complète avec **API Management v2 Standard** et **Event Hub Premium** intégrés dans un réseau virtuel privé.

## 🏗️ Architecture

### Services provisionnés
- **API Management v2 Standard** avec identité managée système
- **Event Hub Premium namespace** avec zone redundance
- **Réseau Virtuel** avec subnets dédiés
- **Private Endpoints** pour Event Hub
- **Zones DNS privées** pour la résolution de noms
- **Configuration RBAC** automatique

### Composants réseau
- **VNet** : `10.0.0.0/16` (configurable)
- **Subnet API Management** : `10.0.1.0/24` avec NSG intégré
- **Subnet Private Endpoints** : `10.0.2.0/24`
- **Gateway Subnet** : `10.0.0.0/24` (pour VPN/ExpressRoute)

### Zones DNS privées
- `privatelink.servicebus.windows.net` (Event Hub)
- `privatelink.azure-api.net` (API Management)

## Prérequis

- [Azure Developer CLI (azd)](https://docs.microsoft.com/azure/developer/azure-developer-cli/install-azd)
- [Azure CLI](https://docs.microsoft.com/cli/azure/install-azure-cli)
- Abonnement Azure avec les permissions nécessaires

## Déploiement

1. **Cloner et initialiser le projet** :
   ```bash
   cd eventhub
   azd auth login
   azd init
   ```

2. **Configurer l'environnement** (optionnel) :
   ```bash
   azd env set AZURE_LOCATION "France Central"
   azd env set APIM_PUBLISHER_NAME "Votre Entreprise"
   azd env set APIM_PUBLISHER_EMAIL "admin@votreentreprise.com"
   ```

3. **Prévisualiser le déploiement** :
   ```bash
   azd provision --preview
   ```

4. **Déployer l'infrastructure** :
   ```bash
   azd provision
   ```

## Configuration de la policy log-to-eventhub

Après le déploiement, vous pouvez configurer la policy dans API Management :

```xml
<log-to-eventhub logger-id="logger-name" partition-id="0">
@{
    return new {
        EventTime = DateTime.UtcNow.ToString(),
        ServiceName = context.Deployment.ServiceName,
        RequestId = context.RequestId,
        RequestIp = context.Request.IpAddress,
        OperationName = context.Operation.Name
    };
}
</log-to-eventhub>
```

## Ressources créées

- Resource Group
- API Management v2 Standard avec identité managée système
- Event Hub Premium namespace
- Event Hub pour les logs (`apim-logs`)
- Role assignments pour l'accès Event Hub

## Variables d'environnement

| Variable | Description | Valeur par défaut |
|----------|-------------|-------------------|
| `AZURE_LOCATION` | Région Azure | `East US` |
| `APIM_PUBLISHER_NAME` | Nom de l'éditeur API Management | `Contoso` |
| `APIM_PUBLISHER_EMAIL` | Email de l'éditeur API Management | `admin@contoso.com` |
| `EVENTHUB_NAME` | Nom de l'Event Hub | `apim-logs` |

## Nettoyage

Pour supprimer toutes les ressources :

```bash
azd down
```