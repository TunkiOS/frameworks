#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <StoreKit/StoreKitDefines.h>

@protocol SKRequestDelegate;

#ifdef __cplusplus
extern "C" {
#endif

/// Asks the store something. The subclasses say what.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(3.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0))
@interface SKRequest : NSObject {
@private
    id _requestInternal;
}
/// Gets the answer.
@property (nonatomic, weak, nullable) id<SKRequestDelegate> delegate;
/// Gives up. The delegate isn't told.
- (void)cancel;
/// Sends the request.
- (void)start;
@end

/// Is told how a request ended.
API_DEPRECATED("No longer supported.", ios(3.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0))
@protocol SKRequestDelegate <NSObject>
@optional
/// It has been answered.
- (void)requestDidFinish:(nonnull SKRequest *)request;
/// It failed.
- (void)request:(nonnull SKRequest *)request didFailWithError:(nonnull NSError *)error;
@end

#ifdef __cplusplus
}
#endif
