component nexa.applicationApi "Nexa-API-Overall-ASIS" "Shared-database API integration baseline" {
    include nexa.applicationApi.apiPresentation
    include nexa.applicationApi.apiApplication
    include nexa.applicationApi.apiDomain
    include nexa.applicationApi.apiAccessContext
    include nexa.applicationApi.apiPersistence
    include nexa.applicationApi.apiIntegrations
    include nexa.applicationApi.apiReliability
    include nexa.postgresqlDatabase
    include nexa.objectStorage
    include paymentProvider
    include emailDeliveryService
    include mapsGeolocationProvider
    autolayout lr
}

component nexa.applicationApi "Nexa-API-TechnicalArchitecture-TARGET" "Shared API resolves authorization centrally and routes each operation to its verified Tenant database and registered resources" {
    include nexa.applicationApi.apiPresentation
    include nexa.applicationApi.apiApplication
    include nexa.applicationApi.apiDomain
    include nexa.applicationApi.apiAccessContext
    include nexa.applicationApi.apiPersistence
    include nexa.applicationApi.apiIntegrations
    include nexa.applicationApi.apiReliability
    include nexa.centralIdentityDatabase
    include nexa.tenantBusinessDatabase
    include nexa.objectStorage
    include paymentProvider
    include emailDeliveryService
    include mapsGeolocationProvider
    autolayout lr
}

component nexa.applicationApi "Nexa-API-DomainOwnershipMapping-TARGET" "TARGET logical ownership mapping. Bounded Context is not a Java package, Spring Modulith module, C4 Container or PostgreSQL schema." {
    include nexa.applicationApi.apiApplication
    include nexa.applicationApi.apiDomain
    include nexa.applicationApi.targetCommercialCommitment
    include nexa.applicationApi.targetInventoryAvailability
    include nexa.applicationApi.targetFulfillmentDelivery
    include nexa.applicationApi.targetCreditReceivables
    include nexa.applicationApi.targetPaymentDocuments
    include nexa.applicationApi.targetNotificationTraceability
    autolayout lr
}

component nexa.applicationApi "Nexa-API-IdentityTenantCustomer-TARGET" "Target identity and Tenant access resolve centrally before business routing" {
    include nexa.applicationApi.apiPresentation
    include nexa.applicationApi.apiAccessContext
    include nexa.applicationApi.apiApplication
    include nexa.applicationApi.apiDomain
    include nexa.applicationApi.apiReliability
    include nexa.centralIdentityDatabase
    autolayout lr
}

component nexa.applicationApi "Nexa-API-CommercialInventory-TARGET" "Target Sales Commitment and Inventory Availability use the scoped Tenant business database" {
    include nexa.applicationApi.apiApplication
    include nexa.applicationApi.apiDomain
    include nexa.applicationApi.targetCommercialCommitment
    include nexa.applicationApi.targetInventoryAvailability
    include nexa.applicationApi.targetCreditReceivables
    include nexa.applicationApi.apiReliability
    include nexa.centralIdentityDatabase
    include nexa.tenantBusinessDatabase
    autolayout lr
}

component nexa.applicationApi "Nexa-API-FulfillmentDelivery-TARGET" "Target Fulfillment, Dispatch, Delivery and continuation use the scoped Tenant business database" {
    include nexa.applicationApi.targetInventoryAvailability
    include nexa.applicationApi.targetFulfillmentDelivery
    include nexa.applicationApi.targetNotificationTraceability
    include nexa.applicationApi.apiReliability
    include nexa.tenantBusinessDatabase
    autolayout lr
}

component nexa.applicationApi "Nexa-API-CreditPaymentDocuments-TARGET" "Target Credit, Payments and Business Documents use the scoped Tenant business database" {
    include nexa.applicationApi.targetCreditReceivables
    include nexa.applicationApi.targetPaymentDocuments
    include nexa.applicationApi.targetNotificationTraceability
    include nexa.applicationApi.apiIntegrations
    include nexa.applicationApi.apiReliability
    include nexa.centralIdentityDatabase
    include nexa.tenantBusinessDatabase
    include nexa.objectStorage
    include paymentProvider
    autolayout lr
}

component nexa.applicationApi "Nexa-API-IntegrationReliability-ASIS" "Observed provider ACL and durable processing components" {
    include nexa.applicationApi.apiApplication
    include nexa.applicationApi.apiIntegrations
    include nexa.applicationApi.apiReliability
    include nexa.postgresqlDatabase
    include nexa.objectStorage
    include paymentProvider
    include emailDeliveryService
    include mapsGeolocationProvider
    autolayout lr
}
