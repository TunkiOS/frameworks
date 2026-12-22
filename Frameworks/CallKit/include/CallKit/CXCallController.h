#pragma once
#include <os/availability.h>
#import <CallKit/CXBase.h>

@class CXAction;
@class CXCallObserver;
@class CXTransaction;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos)
@interface CXCallController : NSObject
- (nonnull instancetype)init;
- (nonnull instancetype)initWithQueue:(nonnull dispatch_queue_t)queue __attribute__((objc_designated_initializer));
@property (readonly, nonatomic, strong) CXCallObserver * _Nonnull callObserver;
- (void)requestTransaction:(nonnull CXTransaction *)transaction completion:(nonnull void (^)(NSError * _Nullable))completion;
- (void)requestTransactionWithActions:(nonnull NSArray<CXAction *> *)actions completion:(nonnull void (^)(NSError * _Nullable))completion API_AVAILABLE(ios(11.0), macCatalyst(13.0), watchos(9.0));
- (void)requestTransactionWithAction:(nonnull CXAction *)action completion:(nonnull void (^)(NSError * _Nullable))completion API_AVAILABLE(ios(11.0), macCatalyst(13.0), watchos(9.0));
@end

#ifdef __cplusplus
}
#endif
