component nexa.buyerMobile "Nexa-Buyer-Mobile-TARGET" "Owner-accepted V1 Buyer Mobile construction decomposition in Flutter and Dart for Android and iOS" {
    include nexa.buyerMobile.buyerPresentation
    include nexa.buyerMobile.buyerApplication
    include nexa.buyerMobile.buyerRepositories
    include nexa.buyerMobile.buyerRemoteServices
    include nexa.buyerMobile.buyerLocalState
    include nexa.buyerMobile.buyerPlatformAdapters
    include nexa.applicationApi.apiPresentation
    autolayout lr
}
