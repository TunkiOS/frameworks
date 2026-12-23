// The constants StoreKit exports, with the values the installed library holds.
#import <StoreKit/StoreKit.h>

// The frameworks the headers build on.
#if TARGET_OS_OSX
__asm__(".linker_option \"-framework\", \"AppKit\"");
#else
__asm__(".linker_option \"-framework\", \"UIKit\"");
#endif
__asm__(".linker_option \"-framework\", \"BackgroundAssets\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

const NSNotificationName SKCloudServiceCapabilitiesDidChangeNotification = @"SKCloudServiceCapabilitiesDidChangeNotification";
NSTimeInterval SKDownloadTimeRemainingUnknown = -1;
NSString *const _Nonnull SKErrorDomain = @"SKErrorDomain";
NSString *const _Nonnull SKReceiptPropertyIsExpired = @"expired";
NSString *const _Nonnull SKReceiptPropertyIsRevoked = @"revoked";
NSString *const _Nonnull SKReceiptPropertyIsVolumePurchase = @"vpp";
NSString *const SKStoreProductParameterAdvertisingPartnerToken = @"advp";
NSString *const SKStoreProductParameterAffiliateToken = @"at";
NSString *const SKStoreProductParameterCampaignToken = @"ct";
NSString *const SKStoreProductParameterCustomProductPageIdentifier = @"ppid";
NSString *const SKStoreProductParameterITunesItemIdentifier = @"id";
NSString *const SKStoreProductParameterProductIdentifier = @"offerName";
NSString *const SKStoreProductParameterProviderToken = @"pt";
const NSNotificationName SKStorefrontCountryCodeDidChangeNotification = @"SKStorefrontCountryCodeDidChangeNotification";
const NSNotificationName SKStorefrontIdentifierDidChangeNotification = @"SKStorefrontIdentifierDidChangeNotification";

#if !TARGET_OS_OSX
NSString *const SKANErrorDomain = @"SKANErrorDomain";
const SKAdNetworkCoarseConversionValue SKAdNetworkCoarseConversionValueHigh = @"high";
const SKAdNetworkCoarseConversionValue SKAdNetworkCoarseConversionValueMedium = @"medium";
const SKAdNetworkCoarseConversionValue SKAdNetworkCoarseConversionValueLow = @"low";
NSString *const SKStoreProductParameterAdNetworkAttributionSignature = @"adNetworkAttributionSignature";
NSString *const SKStoreProductParameterAdNetworkCampaignIdentifier = @"adNetworkCampaignId";
NSString *const SKStoreProductParameterAdNetworkSourceIdentifier = @"sourceIdentifier";
NSString *const SKStoreProductParameterAdNetworkIdentifier = @"adNetworkId";
NSString *const SKStoreProductParameterAdNetworkNonce = @"adNetworkNonce";
NSString *const SKStoreProductParameterAdNetworkTimestamp = @"adNetworkImpressionTimestamp";
NSString *const SKStoreProductParameterAdNetworkSourceAppStoreIdentifier = @"adNetworkSourceAppStoreIdentifier";
NSString *const SKStoreProductParameterAdNetworkVersion = @"adNetworkPayloadVersion";
const SKCloudServiceSetupOptionsKey SKCloudServiceSetupOptionsActionKey = @"SKCloudServiceSetupOptionsActionKey";
const SKCloudServiceSetupOptionsKey SKCloudServiceSetupOptionsITunesItemIdentifierKey = @"adamId";
const SKCloudServiceSetupOptionsKey SKCloudServiceSetupOptionsAffiliateTokenKey = @"at";
const SKCloudServiceSetupOptionsKey SKCloudServiceSetupOptionsCampaignTokenKey = @"ct";
const SKCloudServiceSetupOptionsKey SKCloudServiceSetupOptionsMessageIdentifierKey = @"messageId";
const SKCloudServiceSetupAction SKCloudServiceSetupActionSubscribe = @"sdkSubscribe";
const SKCloudServiceSetupMessageIdentifier SKCloudServiceSetupMessageIdentifierJoin = @"join";
const SKCloudServiceSetupMessageIdentifier SKCloudServiceSetupMessageIdentifierConnect = @"connect";
const SKCloudServiceSetupMessageIdentifier SKCloudServiceSetupMessageIdentifierAddMusic = @"addMusic";
const SKCloudServiceSetupMessageIdentifier SKCloudServiceSetupMessageIdentifierPlayMusic = @"playMusic";
#endif
