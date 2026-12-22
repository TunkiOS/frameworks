#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(15.0), macCatalyst(15.0), macos(12.0)) API_UNAVAILABLE(visionos)
@interface AEAssessmentApplication : NSObject <NSCopying>
@property (readonly, copy, nonatomic) NSString * _Nonnull bundleIdentifier API_AVAILABLE(ios(17.5), macCatalyst(15.0), macos(12.0));
@property (readonly, copy, nonatomic, nullable) NSString *teamIdentifier API_AVAILABLE(ios(27.0), macCatalyst(15.0), macos(12.0));
@property (assign, nonatomic) BOOL requiresSignatureValidation API_AVAILABLE(macCatalyst(15.0), macos(12.0)) API_UNAVAILABLE(ios);
- (nonnull instancetype)initWithBundleIdentifier:(nonnull NSString *)bundleIdentifier API_AVAILABLE(ios(17.5), macCatalyst(15.0), macos(12.0));
- (nonnull instancetype)initWithBundleIdentifier:(nonnull NSString *)bundleIdentifier teamIdentifier:(nullable NSString *)teamIdentifier API_AVAILABLE(ios(27.0), macCatalyst(15.0), macos(12.0));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
