#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <StoreKit/StoreKitDefines.h>

@protocol SKRequestDelegate;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(3.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0))
@interface SKRequest : NSObject {
@private
    id _requestInternal;
}
@property (nonatomic, weak, nullable) id<SKRequestDelegate> delegate;
- (void)cancel;
- (void)start;
@end

API_DEPRECATED("No longer supported.", ios(3.0, 18.0), macos(10.7, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0))
@protocol SKRequestDelegate <NSObject>
@optional
- (void)requestDidFinish:(nonnull SKRequest *)request;
- (void)request:(nonnull SKRequest *)request didFailWithError:(nonnull NSError *)error;
@end

#ifdef __cplusplus
}
#endif
