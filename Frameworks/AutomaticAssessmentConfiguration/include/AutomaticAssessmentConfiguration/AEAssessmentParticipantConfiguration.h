#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(15.0), macCatalyst(15.0), macos(12.0)) API_UNAVAILABLE(visionos)
@interface AEAssessmentParticipantConfiguration : NSObject <NSCopying>
- (nullable NSSet<NSString *> *)allowedMenuItemsForLanguageIdentifier:(nonnull NSString *)languageIdentifier API_AVAILABLE(macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(ios) __attribute__((swift_private));
- (void)setAllowedMenuItems:(nullable NSSet<NSString *> *)menuItems forLanguageIdentifier:(nonnull NSString *)languageIdentifier API_AVAILABLE(macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(ios) __attribute__((swift_private));
@property (readonly, copy, nonatomic) NSSet<NSString *> *allowedMenuItemLanguageIdentifiers __attribute__((swift_private)) API_AVAILABLE(macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(ios);
@property (assign, nonatomic) BOOL allowsNetworkAccess API_AVAILABLE(ios(17.5), macCatalyst(15.0), macos(12.0));
@property (getter=isRequired, assign, nonatomic) BOOL required API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0)) API_UNAVAILABLE(visionos);
@property (copy, nonatomic) NSDictionary<NSString *,id> * _Nonnull configurationInfo API_AVAILABLE(ios(18.0), macCatalyst(18.0), macos(15.0));
- (nonnull instancetype)init API_AVAILABLE(ios(17.5), macCatalyst(15.0), macos(12.0));
+ (nonnull instancetype)new API_AVAILABLE(ios(17.5), macCatalyst(15.0), macos(12.0));
@end

#ifdef __cplusplus
}
#endif
