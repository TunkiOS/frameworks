#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(ios)
@interface AEAssessmentBinaryExecutable : NSObject <NSCopying>
@property (readonly, copy, nonatomic) NSURL *binaryExecutableURL API_AVAILABLE(macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(ios);
@property (readonly, copy, nonatomic, nullable) NSString *teamIdentifier API_AVAILABLE(macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(ios);
@property (assign, nonatomic) BOOL requiresSignatureValidation API_AVAILABLE(macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(ios);
- (nonnull instancetype)initWithBinaryExecutableURL:(nonnull NSURL *)binaryExecutableURL API_AVAILABLE(macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(ios);
- (nonnull instancetype)initWithBinaryExecutableURL:(nonnull NSURL *)binaryExecutableURL teamIdentifier:(nullable NSString *)teamIdentifier API_AVAILABLE(macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(ios);
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
