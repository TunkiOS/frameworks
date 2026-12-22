#pragma once
#include <os/availability.h>
#import <CallKit/CXBase.h>

@class CXAction;
@class CXCallObserver;
@class CXTransaction;

#ifdef __cplusplus
extern "C" {
#endif

/// Lets a program ask for actions, such as to start a call.
__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos)
@interface CXCallController : NSObject
/// Makes a controller that calls back on the main queue.
- (nonnull instancetype)init;
/// Makes a controller that calls back on a queue.
- (nonnull instancetype)initWithQueue:(nonnull dispatch_queue_t)queue __attribute__((objc_designated_initializer));
/// Knows the calls that there are.
@property (readonly, nonatomic, strong) CXCallObserver * _Nonnull callObserver;
/// Asks for actions that belong together. The error is nil if they will be carried out.
- (void)requestTransaction:(nonnull CXTransaction *)transaction completion:(nonnull void (^)(NSError * _Nullable))completion;
/// Asks for several actions.
- (void)requestTransactionWithActions:(nonnull NSArray<CXAction *> *)actions completion:(nonnull void (^)(NSError * _Nullable))completion API_AVAILABLE(ios(11.0), macCatalyst(13.0), watchos(9.0));
/// Asks for one action.
- (void)requestTransactionWithAction:(nonnull CXAction *)action completion:(nonnull void (^)(NSError * _Nullable))completion API_AVAILABLE(ios(11.0), macCatalyst(13.0), watchos(9.0));
@end

#ifdef __cplusplus
}
#endif
