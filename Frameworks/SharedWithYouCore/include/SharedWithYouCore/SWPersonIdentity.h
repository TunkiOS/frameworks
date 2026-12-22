#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <Foundation/Foundation.h>
#import <SharedWithYouCore/SWDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0), macos(13.0)) __attribute__((swift_name("SWPerson.Identity"))) __attribute__((visibility("default")))
@interface SWPersonIdentity : NSObject <NSSecureCoding, NSCopying>
@property (readonly, copy, nonatomic) NSData * _Nonnull rootHash;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithRootHash:(nonnull NSData *)rootHash;
@end

#ifdef __cplusplus
}
#endif
