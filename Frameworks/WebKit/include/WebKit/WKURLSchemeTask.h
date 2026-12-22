#pragma once
#include <os/availability.h>
#import <WebKit/WKFoundation.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(11.0), macos(10.13))
@protocol WKURLSchemeTask <NSObject>
@property (readonly, copy, nonatomic) NSURLRequest * _Nonnull request;
- (void)didReceiveResponse:(nonnull NSURLResponse *)response;
- (void)didReceiveData:(nonnull NSData *)data;
- (void)didFinish;
- (void)didFailWithError:(nonnull NSError *)error;
@end

#ifdef __cplusplus
}
#endif
