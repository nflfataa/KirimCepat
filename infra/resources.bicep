targetScope = 'resourceGroup'

@description('Lokasi region Azure')
param location string

@description('Prefix penamaan resource sesuai pola k<no>-<startup>[-<kota>]')
param resourcePrefix string

@description('Runtime stack Web App')
param phpRuntimeVersion string = 'PHP|8.4'

@description('Versi MySQL Flexible Server')
param mysqlVersion string = '8.4'

@description('Username administrator MySQL Flexible Server')
param dbAdminUsername string

@secure()
@description('Password administrator MySQL Flexible Server')
param dbAdminPassword string

@secure()
@description('Laravel APP_KEY')
param appKey string

@description('Tag wajib tata kelola')
param tags object

var aspName = 'asp-${resourcePrefix}'
var webAppName = 'web-${resourcePrefix}'
var dbServerName = 'db-${resourcePrefix}'
var dbName = 'kirimcepat'

// 1. App Service Plan Linux F1 (Free)
resource appServicePlan 'Microsoft.Web/serverfarms@2023-12-01' = {
  name: aspName
  location: location
  tags: tags
  kind: 'linux'
  sku: {
    name: 'F1'
    tier: 'Free'
  }
  properties: {
    reserved: true
  }
}

// 2. Azure Database for MySQL Flexible Server (Burstable B1ms, storage minimum 20 GB)
resource mysqlServer 'Microsoft.DBforMySQL/flexibleServers@2023-12-30' = {
  name: dbServerName
  location: location
  tags: tags
  sku: {
    name: 'Standard_B1ms'
    tier: 'Burstable'
  }
  properties: {
    createMode: 'Default'
    administratorLogin: dbAdminUsername
    administratorLoginPassword: dbAdminPassword
    version: mysqlVersion
    storage: {
      storageSizeGB: 20
      autoGrow: 'Disabled'
    }
    backup: {
      backupRetentionDays: 7
      geoRedundantBackup: 'Disabled'
    }
    highAvailability: {
      mode: 'Disabled'
    }
    network: {
      publicNetworkAccess: 'Enabled'
    }
  }
}

// Firewall: hanya izinkan layanan Azure (0.0.0.0 -> 0.0.0.0)
resource mysqlAllowAzureServices 'Microsoft.DBforMySQL/flexibleServers/firewallRules@2023-12-30' = {
  parent: mysqlServer
  name: 'AllowAllAzureServicesAndResourcesWithinAzureIps'
  properties: {
    startIpAddress: '0.0.0.0'
    endIpAddress: '0.0.0.0'
  }
}

// Database aplikasi KirimCepat
resource mysqlDatabase 'Microsoft.DBforMySQL/flexibleServers/databases@2023-12-30' = {
  parent: mysqlServer
  name: dbName
  properties: {
    charset: 'utf8mb4'
    collation: 'utf8mb4_unicode_ci'
  }
}

// 3. Web App (Publish: Code) + Environment Variables (App Settings)
resource webApp 'Microsoft.Web/sites@2023-12-01' = {
  name: webAppName
  location: location
  tags: tags
  kind: 'app,linux'
  properties: {
    serverFarmId: appServicePlan.id
    httpsOnly: true
    siteConfig: {
      linuxFxVersion: phpRuntimeVersion
      appCommandLine: 'if [ -f /home/site/wwwroot/default ]; then cp /home/site/wwwroot/default /etc/nginx/sites-available/default && service nginx reload; fi'
      alwaysOn: false
      ftpsState: 'Disabled'
      minTlsVersion: '1.2'
      appSettings: [
        {
          name: 'APP_NAME'
          value: 'KirimCepat'
        }
        {
          name: 'APP_ENV'
          value: 'production'
        }
        {
          name: 'APP_DEBUG'
          value: 'false'
        }
        {
          name: 'APP_KEY'
          value: appKey
        }
        {
          name: 'APP_URL'
          value: 'https://${webAppName}.azurewebsites.net'
        }
        {
          name: 'APP_TIMEZONE'
          value: 'Asia/Jakarta'
        }
        {
          name: 'APP_LOCALE'
          value: 'id'
        }
        {
          name: 'APP_FALLBACK_LOCALE'
          value: 'en'
        }
        {
          name: 'LOG_CHANNEL'
          value: 'stderr'
        }
        {
          name: 'LOG_LEVEL'
          value: 'info'
        }
        {
          name: 'DB_CONNECTION'
          value: 'mysql'
        }
        {
          name: 'DB_HOST'
          value: mysqlServer.properties.fullyQualifiedDomainName
        }
        {
          name: 'DB_PORT'
          value: '3306'
        }
        {
          name: 'DB_DATABASE'
          value: dbName
        }
        {
          name: 'DB_USERNAME'
          value: dbAdminUsername
        }
        {
          name: 'DB_PASSWORD'
          value: dbAdminPassword
        }
        {
          name: 'MYSQL_ATTR_SSL_CA'
          value: '/home/site/wwwroot/certs/azure-mysql-ca-bundle.pem'
        }
        {
          name: 'SESSION_DRIVER'
          value: 'database'
        }
        {
          name: 'CACHE_STORE'
          value: 'database'
        }
        {
          name: 'QUEUE_CONNECTION'
          value: 'database'
        }
      ]
    }
  }
  dependsOn: [
    mysqlAllowAzureServices
    mysqlDatabase
  ]
}

output appServicePlanName string = appServicePlan.name
output webAppName string = webApp.name
output webAppUrl string = 'https://${webApp.properties.defaultHostName}'
output mysqlServerName string = mysqlServer.name
output mysqlHostFqdn string = mysqlServer.properties.fullyQualifiedDomainName
output mysqlDatabaseName string = mysqlDatabase.name
