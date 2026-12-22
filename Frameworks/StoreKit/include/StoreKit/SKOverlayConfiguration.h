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

enum API_AVAILABLE(ios(14.0), visionos(1.0)) API_UNAVAILABLE(macos, watchos, tvos) __attribute__((swift_name("SKOverlay.Position"))) SKOverlayPosition : NSInteger {
    SKOverlayPositionBottom = 0,
    SKOverlayPositionBottomRaised = 1
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(14.0), visionos(1.0)) API_UNAVAILABLE(macos, watchos, tvos) __attribute__((swift_name("SKOverlay.Configuration")))
@interface SKOverlayConfiguration : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((objc_subclassing_restricted)) API_AVAILABLE(ios(14.0), visionos(1.0)) API_UNAVAILABLE(macos, watchos, tvos) __attribute__((swift_name("SKOverlay.AppConfiguration")))
@interface SKOverlayAppConfiguration : SKOverlayConfiguration
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithAppIdentifier:(nonnull NSString *)appIdentifier position:(SKOverlayPosition)position __attribute__((swift_name("init(appIdentifier:position:)"))) __attribute__((objc_designated_initializer));
@property (retain, nonatomic) NSString * _Nonnull appIdentifier;
@property (retain, nonatomic, nullable) NSString *campaignToken;
@property (retain, nonatomic, nullable) NSString *providerToken;
@property (retain, nonatomic, nullable) NSString *customProductPageIdentifier API_AVAILABLE(ios(15.0), visionos(1.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (retain, nonatomic, nullable) NSString *latestReleaseID API_AVAILABLE(ios(15.0), visionos(1.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (nonatomic) SKOverlayPosition position;
@property (nonatomic) BOOL userDismissible;
- (void)setAdditionalValue:(nullable id)value forKey:(nonnull NSString *)key;
- (nullable id)additionalValueForKey:(nonnull NSString *)key __attribute__((warn_unused_result("")));
- (void)setAdImpression:(nonnull SKAdImpression *)impression API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(macos, watchos, visionos, tvos);
@end

__attribute__((visibility("default"))) __attribute__((objc_subclassing_restricted)) API_AVAILABLE(ios(14.0), visionos(1.0)) API_UNAVAILABLE(macos, watchos, tvos) __attribute__((swift_name("SKOverlay.AppClipConfiguration")))
@interface SKOverlayAppClipConfiguration : SKOverlayConfiguration
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithPosition:(SKOverlayPosition)position __attribute__((swift_name("init(position:)"))) __attribute__((objc_designated_initializer));
@property (retain, nonatomic, nullable) NSString *campaignToken;
@property (retain, nonatomic, nullable) NSString *providerToken;
@property (retain, nonatomic, nullable) NSString *customProductPageIdentifier API_AVAILABLE(ios(15.0), visionos(1.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (retain, nonatomic, nullable) NSString *latestReleaseID API_AVAILABLE(ios(15.0), visionos(1.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (nonatomic) SKOverlayPosition position;
- (void)setAdditionalValue:(nullable id)value forKey:(nonnull NSString *)key;
- (nullable id)additionalValueForKey:(nonnull NSString *)key __attribute__((warn_unused_result("")));
@end

#ifdef __cplusplus
}
#endif
