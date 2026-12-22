#pragma once
#include <os/availability.h>
#import <BrowserEngineKit/BEMacros.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(17.5)) __attribute__((visibility("default")))
@interface BEWebAppManifest : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
- (nullable BEWebAppManifest *)initWithJSONData:(nonnull NSData *)jsonData manifestURL:(nonnull NSURL *)manifestURL __attribute__((objc_designated_initializer));
@property (readonly, copy, nonatomic) NSData * _Nonnull jsonData;
@property (readonly, copy, nonatomic) NSURL * _Nonnull manifestURL;
@end

#ifdef __cplusplus
}
#endif
