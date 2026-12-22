// The constants StoreKit exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <StoreKit/StoreKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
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
