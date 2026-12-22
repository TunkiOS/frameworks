#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class SCClipBufferingOutput;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(27.0), macCatalyst(27.0), macos(27.0), tvos(27.0), visionos(27.0))
@protocol SCClipBufferingOutputDelegate <NSObject>
@optional
- (void)clipBufferingOutputDidStartBuffering:(nonnull SCClipBufferingOutput *)clipBufferingOutput;
- (void)clipBufferingOutput:(nonnull SCClipBufferingOutput *)clipBufferingOutput didFailWithError:(nonnull NSError *)error;
- (void)clipBufferingOutputDidStopBuffering:(nonnull SCClipBufferingOutput *)clipBufferingOutput;
@end

API_AVAILABLE(macos(27.0), macCatalyst(27.0), ios(27.0), visionos(27.0), tvos(27.0))
@interface SCClipBufferingOutput : NSObject
- (nonnull instancetype)initWithDelegate:(nullable id<SCClipBufferingOutputDelegate>)delegate;
- (void)exportClipToURL:(nonnull NSURL *)url duration:(NSTimeInterval)duration completionHandler:(nullable void (^)(NSError * _Nullable))completionHandler;
@end

#ifdef __cplusplus
}
#endif
