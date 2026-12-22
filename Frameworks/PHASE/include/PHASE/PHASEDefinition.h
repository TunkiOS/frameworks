#pragma once
#include <os/availability.h>
#import <PHASE/PHASETypes.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASEDefinition : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic) NSString * _Nonnull identifier;
@end

#ifdef __cplusplus
}
#endif
