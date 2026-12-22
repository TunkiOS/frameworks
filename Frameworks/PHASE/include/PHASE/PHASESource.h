#pragma once
#include <os/availability.h>
#import <PHASE/PHASEObject.h>
#import <PHASE/PHASEShape.h>
#import <PHASE/PHASETypes.h>

@class PHASEEngine;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASESource : PHASEObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithEngine:(nonnull PHASEEngine *)engine __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithEngine:(nonnull PHASEEngine *)engine shapes:(nonnull NSArray<PHASEShape *> *)shapes __attribute__((objc_designated_initializer));
@property (assign, nonatomic) double gain;
@property (readonly, copy, nonatomic) NSArray<PHASEShape *> * _Nonnull shapes;
@end

#ifdef __cplusplus
}
#endif
