container nexa "Nexa-Containers-ASIS" "Current Web and Mobile implementations with the shared-database integration baseline. The isolated Tenant profile is documented separately." {
    include interestedCompany
    include nexaCommercialStaff
    include companyOwner
    include businessOperationsManager
    include tenantAdministrator
    include salesRepresentative
    include warehouseOperator
    include dispatchCoordinator
    include driverDeliveryOperator
    include b2bBuyer
    include nexa.publicWebsite
    include nexa.internalWebPlatform
    include nexa.buyerPortal
    include nexa.applicationApi
    include nexa.postgresqlDatabase
    include nexa.objectStorage
    include nexa.operationsMobile
    include nexa.buyerMobile
    include paymentProvider
    include emailDeliveryService
    include mapsGeolocationProvider
    autolayout lr
}

container nexa "Nexa-Containers-V1-TARGET" "Nexa V1 TARGET with Flutter mobile clients, shared API, central governance and business resources isolated by Tenant" {
    include interestedCompany
    include nexaCommercialStaff
    include companyOwner
    include businessOperationsManager
    include tenantAdministrator
    include salesRepresentative
    include warehouseOperator
    include dispatchCoordinator
    include b2bBuyer
    include driverDeliveryOperator
    include nexa.publicWebsite
    include nexa.internalWebPlatform
    include nexa.buyerPortal
    include nexa.applicationApi
    include nexa.centralIdentityDatabase
    include nexa.tenantBusinessDatabase
    include nexa.objectStorage
    include nexa.operationsMobile
    include nexa.buyerMobile
    include paymentProvider
    include emailDeliveryService
    include mapsGeolocationProvider
    autolayout lr
}
