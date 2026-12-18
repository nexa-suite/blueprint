deploymentEnvironment "Local AS-IS" {
    deploymentNode "Developer Machine" {
        technology "macOS workstation"
        deploymentNode "Docker Compose Runtime" {
            technology "Docker Compose"
            containerInstance nexa.publicWebsite
            containerInstance nexa.internalWebPlatform
            containerInstance nexa.buyerPortal
            containerInstance nexa.applicationApi
            containerInstance nexa.postgresqlDatabase
            containerInstance nexa.objectStorage
            infrastructureNode "Mailpit" {
                technology "Local SMTP sink"
            }
            infrastructureNode "ClamAV" {
                technology "Local malware scanner"
            }
            infrastructureNode "OpenTelemetry Collector" {
                technology "Local telemetry collector"
            }
            infrastructureNode "Jaeger" {
                technology "Local trace viewer"
            }
        }
    }
}

deploymentEnvironment "V1 TARGET" {
    deploymentNode "Operations Android Device" {
        technology "Android device"
        containerInstance nexa.operationsMobile
    }
    deploymentNode "Operations iOS Device" {
        technology "iOS device"
        containerInstance nexa.operationsMobile
    }
    deploymentNode "Buyer Android Device" {
        technology "Android device"
        containerInstance nexa.buyerMobile
    }
    deploymentNode "Buyer iOS Device" {
        technology "iOS device"
        containerInstance nexa.buyerMobile
    }
    deploymentNode "Provider-neutral Hosting" {
        deploymentNode "Static Web Hosting / CDN" {
            containerInstance nexa.publicWebsite
            containerInstance nexa.internalWebPlatform
            containerInstance nexa.buyerPortal
        }
        deploymentNode "Shared API Compute" {
            containerInstance nexa.applicationApi
        }
        deploymentNode "Central Identity and Tenant Governance Data" {
            technology "PostgreSQL"
            containerInstance nexa.centralIdentityDatabase
        }
        deploymentNode "Business Resources (one group per Tenant)" {
            deploymentNode "Tenant Business Data" {
                technology "One physical PostgreSQL database per Tenant with scoped credentials and pools"
                containerInstance nexa.tenantBusinessDatabase
            }
            deploymentNode "Tenant Object Storage" {
                technology "Registered S3-compatible resource with Tenant-scoped credentials and effective permissions"
                containerInstance nexa.objectStorage
            }
        }
    }
    deploymentNode "External Provider Boundary" {
        softwareSystemInstance paymentProvider
        softwareSystemInstance emailDeliveryService
        softwareSystemInstance mapsGeolocationProvider
    }
}
