#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreML/MLExport.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15), ios(13.0), tvos(14.0))
@interface MLKey : NSObject <NSCopying, NSSecureCoding>
@property (readonly, nonatomic) NSString * _Nonnull name;
@property (readonly, nonatomic, nullable) NSString *scope;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull id)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
