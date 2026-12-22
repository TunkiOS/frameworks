#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8), tvos(10))
@interface PHAdjustmentData : NSObject
- (nonnull instancetype)initWithFormatIdentifier:(nonnull NSString *)formatIdentifier formatVersion:(nonnull NSString *)formatVersion data:(nonnull NSData *)data API_AVAILABLE(macos(10.11), ios(8), tvos(10));
@property (readonly, copy) NSString * _Nonnull formatIdentifier;
@property (readonly, copy) NSString * _Nonnull formatVersion;
@property (readonly, strong) NSData * _Nonnull data;
@end

#ifdef __cplusplus
}
#endif
