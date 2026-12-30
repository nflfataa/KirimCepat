targetScope = 'subscription'

@description('Nama kota atau suffix ekspansi (misal: surabaya, malang, atau kosongkan untuk environment utama)')
param citySuffix string = ''

@description('Lokasi region Azure yang diizinkan oleh langganan Azure for Students')
param location string = 'indonesiacentral'

@description('Nomor kelompok')
param groupNumber string = '13'

@description('Nama startup')
param startupName string = 'kirimcepat'

@description('Runtime stack Web App (contoh: PHP|8.4 atau PHP|8.3)')
param phpRuntimeVersion string = 'PHP|8.4'

@description('Versi MySQL Flexible Server (contoh: 8.4 atau 8.0.21)')
param mysqlVersion string = '8.4'

@description('Username administrator MySQL Flexible Server')
param dbAdminUsername string = 'kirimcepatadmin'

@secure()
@description('Password administrator MySQL Flexible Server (jangan hardcode di repo)')
param dbAdminPassword string

@secure()
@description('Laravel APP_KEY (format base64:...)')
param appKey string

var suffix = empty(citySuffix) ? '' : '-${toLower(citySuffix)}'
var resourcePrefix = 'k${groupNumber}-${startupName}${suffix}'
var resourceGroupName = 'rg-${resourcePrefix}'

var commonTags = union(
  {
    kelompok: 'K${groupNumber}'
    matakuliah: 'komputasi-awan'
    startup: startupName
    managedBy: 'bicep-iac'
  },
  empty(citySuffix) ? {} : { kota: toLower(citySuffix) }
)

resource rg 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: resourceGroupName
  location: location
  tags: commonTags
}

module appStack 'resources.bicep' = {
  name: 'deploy-${resourcePrefix}'
  scope: rg
  params: {
    location: location
    resourcePrefix: resourcePrefix
    phpRuntimeVersion: phpRuntimeVersion
    mysqlVersion: mysqlVersion
    dbAdminUsername: dbAdminUsername
    dbAdminPassword: dbAdminPassword
    appKey: appKey
    tags: commonTags
  }
}

output resourceGroupName string = rg.name
output appServicePlanName string = appStack.outputs.appServicePlanName
output webAppName string = appStack.outputs.webAppName
output webAppUrl string = appStack.outputs.webAppUrl
output mysqlServerName string = appStack.outputs.mysqlServerName
output mysqlHostFqdn string = appStack.outputs.mysqlHostFqdn
output mysqlDatabaseName string = appStack.outputs.mysqlDatabaseName
