deployment nexa "Local AS-IS" "Nexa-Deployment-Local-ASIS" "Nexa local Docker Compose shared-database integration baseline" {
    include *
    autolayout lr
}

deployment nexa "V1 TARGET" "Nexa-Deployment-V1-TARGET" "Provider-neutral V1 projection with Android and iOS for each Flutter client, shared API, central governance and per-Tenant resources" {
    include *
    autolayout lr
}
