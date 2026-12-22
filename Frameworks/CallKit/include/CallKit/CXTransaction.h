#pragma once
#include <os/availability.h>
#import <CallKit/CXBase.h>

@class CXAction;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos)
@interface CXTransaction : NSObject <NSCopying, NSSecureCoding>
@property (readonly, copy, nonatomic) NSUUID * _Nonnull UUID;
@property (readonly, getter=isComplete, assign, nonatomic) BOOL complete;
@property (readonly, copy, nonatomic) NSArray<__kindof CXAction *> * _Nonnull actions;
- (nonnull instancetype)initWithActions:(nonnull NSArray<CXAction *> *)actions __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithAction:(nonnull CXAction *)action;
- (void)addAction:(nonnull CXAction *)action;
@end

#ifdef __cplusplus
}
#endif
