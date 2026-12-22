#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <StoreKit/StoreKitDefines.h>
#import <StoreKit/SKAdImpression.h>
#import <StoreKit/SKOverlay.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SKOverlayPosition : NSInteger;
typedef enum SKOverlayPosition SKOverlayPosition;

/// Where an overlay is.
enum API_AVAILABLE(ios(14.0), visionos(1.0)) API_UNAVAILABLE(macos, watchos, tvos) __attribute__((swift_name("SKOverlay.Position"))) SKOverlayPosition : NSInteger {
    /// At the bottom.
    SKOverlayPositionBottom = 0,
    /// Above a bar at the bottom.
    SKOverlayPositionBottomRaised = 1
};

/// What an overlay offers. The subclasses are the kinds.
__attribute__((visibility("default"))) API_AVAILABLE(ios(14.0), visionos(1.0)) API_UNAVAILABLE(macos, watchos, tvos) __attribute__((swift_name("SKOverlay.Configuration")))
@interface SKOverlayConfiguration : NSObject
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
@end

/// An overlay that offers any program.
__attribute__((visibility("default"))) __attribute__((objc_subclassing_restricted)) API_AVAILABLE(ios(14.0), visionos(1.0)) API_UNAVAILABLE(macos, watchos, tvos) __attribute__((swift_name("SKOverlay.AppConfiguration")))
@interface SKOverlayAppConfiguration : SKOverlayConfiguration
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Makes a configuration for a program.
- (nonnull instancetype)initWithAppIdentifier:(nonnull NSString *)appIdentifier position:(SKOverlayPosition)position __attribute__((swift_name("init(appIdentifier:position:)"))) __attribute__((objc_designated_initializer));
/// The program's number in the store.
@property (retain, nonatomic) NSString * _Nonnull appIdentifier;
/// The campaign that led to the program.
@property (retain, nonatomic, nullable) NSString *campaignToken;
/// The developer that the campaign belongs to.
@property (retain, nonatomic, nullable) NSString *providerToken;
/// The page to show, if there are several.
@property (retain, nonatomic, nullable) NSString *customProductPageIdentifier API_AVAILABLE(ios(15.0), visionos(1.0)) API_UNAVAILABLE(macos, tvos, watchos);
/// The version that is offered.
@property (retain, nonatomic, nullable) NSString *latestReleaseID API_AVAILABLE(ios(15.0), visionos(1.0)) API_UNAVAILABLE(macos, tvos, watchos);
/// Where the overlay is.
@property (nonatomic) SKOverlayPosition position;
/// Whether the user can put it away.
@property (nonatomic) BOOL userDismissible;
/// Sets a value that has no property.
- (void)setAdditionalValue:(nullable id)value forKey:(nonnull NSString *)key;
/// A value that has no property.
- (nullable id)additionalValueForKey:(nonnull NSString *)key __attribute__((warn_unused_result("")));
/// Says that the overlay is an ad.
- (void)setAdImpression:(nonnull SKAdImpression *)impression API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(macos, watchos, visionos, tvos);
@end

/// An overlay that offers the whole program to the user of its app clip.
__attribute__((visibility("default"))) __attribute__((objc_subclassing_restricted)) API_AVAILABLE(ios(14.0), visionos(1.0)) API_UNAVAILABLE(macos, watchos, tvos) __attribute__((swift_name("SKOverlay.AppClipConfiguration")))
@interface SKOverlayAppClipConfiguration : SKOverlayConfiguration
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Makes a configuration.
- (nonnull instancetype)initWithPosition:(SKOverlayPosition)position __attribute__((swift_name("init(position:)"))) __attribute__((objc_designated_initializer));
/// The campaign that led to the program.
@property (retain, nonatomic, nullable) NSString *campaignToken;
/// The developer that the campaign belongs to.
@property (retain, nonatomic, nullable) NSString *providerToken;
/// The page to show, if there are several.
@property (retain, nonatomic, nullable) NSString *customProductPageIdentifier API_AVAILABLE(ios(15.0), visionos(1.0)) API_UNAVAILABLE(macos, tvos, watchos);
/// The version that is offered.
@property (retain, nonatomic, nullable) NSString *latestReleaseID API_AVAILABLE(ios(15.0), visionos(1.0)) API_UNAVAILABLE(macos, tvos, watchos);
/// Where the overlay is.
@property (nonatomic) SKOverlayPosition position;
/// Sets a value that has no property.
- (void)setAdditionalValue:(nullable id)value forKey:(nonnull NSString *)key;
/// A value that has no property.
- (nullable id)additionalValueForKey:(nonnull NSString *)key __attribute__((warn_unused_result("")));
@end

#ifdef __cplusplus
}
#endif
