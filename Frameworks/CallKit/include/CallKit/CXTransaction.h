#pragma once
#include <os/availability.h>
#import <CallKit/CXBase.h>

@class CXAction;

#ifdef __cplusplus
extern "C" {
#endif

/// Actions that belong together.
__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos)
@interface CXTransaction : NSObject <NSCopying, NSSecureCoding>
/// What tells the transaction from others.
@property (readonly, copy, nonatomic) NSUUID * _Nonnull UUID;
/// Whether all actions were carried out or failed.
@property (readonly, getter=isComplete, assign, nonatomic) BOOL complete;
/// The actions, in the order they were added.
@property (readonly, copy, nonatomic) NSArray<__kindof CXAction *> * _Nonnull actions;
/// Makes a transaction of several actions.
- (nonnull instancetype)initWithActions:(nonnull NSArray<CXAction *> *)actions __attribute__((objc_designated_initializer));
/// Makes a transaction of one action.
- (nonnull instancetype)initWithAction:(nonnull CXAction *)action;
/// Adds an action.
- (void)addAction:(nonnull CXAction *)action;
@end

#ifdef __cplusplus
}
#endif
