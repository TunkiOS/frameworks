#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <StoreKit/StoreKitDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The domain of errors about payments and the store.
__attribute__((visibility("default"))) extern NSString *const _Nonnull SKErrorDomain API_AVAILABLE(ios(3.0), tvos(9.0), macos(10.7), watchos(6.2), visionos(1.0));
enum __attribute__((enum_extensibility(open))) SKErrorCode : NSInteger;
typedef enum SKErrorCode SKErrorCode;

/// Why the store couldn't do something.
enum API_AVAILABLE(ios(3.0), macos(10.7), watchos(6.2), visionos(1.0)) SKErrorCode : NSInteger {
    /// It isn't known.
    SKErrorUnknown,
    /// The user may not do this.
    SKErrorClientInvalid,
    /// The user changed their mind.
    SKErrorPaymentCancelled,
    /// The payment has something in it that the store doesn't know.
    SKErrorPaymentInvalid,
    /// Nothing can be bought on this device.
    SKErrorPaymentNotAllowed,
    /// The user's store doesn't have the product.
    SKErrorStoreProductNotAvailable API_AVAILABLE(ios(3.0), macos(10.15), watchos(6.2), visionos(1.0)),
    /// The user doesn't let the program use their music.
    SKErrorCloudServicePermissionDenied API_AVAILABLE(ios(9.3), tvos(9.3), watchos(6.2), macos(11.0), visionos(1.0)),
    /// The network can't be reached.
    SKErrorCloudServiceNetworkConnectionFailed API_AVAILABLE(ios(9.3), tvos(9.3), watchos(6.2), macos(11.0), visionos(1.0)),
    /// The user no longer lets the program use their music.
    SKErrorCloudServiceRevoked API_AVAILABLE(ios(10.3), tvos(10.3), watchos(6.2), macos(11.0), visionos(1.0)),
    /// The user has to agree to the privacy rules first.
    SKErrorPrivacyAcknowledgementRequired API_AVAILABLE(ios(12.2), tvos(12.2), macos(10.14.4), watchos(6.2), visionos(1.0)),
    /// The program may not send this data with a payment.
    SKErrorUnauthorizedRequestData API_AVAILABLE(ios(12.2), macos(10.14.4), watchos(6.2), visionos(1.0)),
    /// The product has no such offer.
    SKErrorInvalidOfferIdentifier API_AVAILABLE(ios(12.2), macos(10.14.4), watchos(6.2), visionos(1.0)),
    /// The signature of the offer is wrong.
    SKErrorInvalidSignature API_AVAILABLE(ios(12.2), macos(10.14.4), watchos(6.2), visionos(1.0)),
    /// The offer lacks something that it must have.
    SKErrorMissingOfferParams API_AVAILABLE(ios(12.2), macos(10.14.4), watchos(6.2), visionos(1.0)),
    /// The price of the offer isn't valid any more.
    SKErrorInvalidOfferPrice API_AVAILABLE(ios(12.2), macos(10.14.4), watchos(6.2), visionos(1.0)),
    /// The overlay was put away before it was shown.
    SKErrorOverlayCancelled API_AVAILABLE(ios(12.2), macos(10.14.4), watchos(6.2), visionos(1.0)),
    /// The overlay can't be shown as it was asked for.
    SKErrorOverlayInvalidConfiguration API_AVAILABLE(ios(14.0), visionos(1.0)) API_UNAVAILABLE(macos, watchos, tvos),
    /// The overlay took too long.
    SKErrorOverlayTimeout API_AVAILABLE(ios(14.0), visionos(1.0)) API_UNAVAILABLE(macos, watchos, tvos),
    /// The user can't have the offer.
    SKErrorIneligibleForOffer API_AVAILABLE(ios(14.0), macos(11.0), watchos(7.0), visionos(1.0)),
    /// This device can't do it.
    SKErrorUnsupportedPlatform API_AVAILABLE(ios(14.0), macos(11.0), watchos(7.0), visionos(1.0)) API_UNAVAILABLE(tvos),
    /// The scene for the overlay isn't in front.
    SKErrorOverlayPresentedInBackgroundScene API_AVAILABLE(ios(14.5), visionos(1.0)) API_UNAVAILABLE(macos, watchos, tvos),
    /// The way of paying has to be set up first.
    SKErrorPaymentMethodBindingConfigurationRequired API_AVAILABLE(ios(26.5), macos(26.5), tvos(26.5), watchos(26.5), visionos(26.5))
};

#ifdef __cplusplus
}
#endif
