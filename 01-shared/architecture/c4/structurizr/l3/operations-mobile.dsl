component nexa.operationsMobile "Nexa-Operations-Mobile-TARGET" "Owner-accepted V1 Operations Mobile construction decomposition in Flutter and Dart for Android and iOS" {
    include nexa.operationsMobile.operationsPresentation
    include nexa.operationsMobile.operationsApplication
    include nexa.operationsMobile.operationsRepositories
    include nexa.operationsMobile.operationsRemoteDataSource
    include nexa.operationsMobile.operationsLocalState
    include nexa.operationsMobile.operationsDeviceAdapters
    include nexa.operationsMobile.operationsBackgroundRetry
    include nexa.applicationApi.apiPresentation
    autolayout lr
}
