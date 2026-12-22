#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreML/MLExport.h>
#import <CoreML/MLMultiArray.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) __attribute__((visibility("default")))
@interface MLStateConstraint : NSObject <NSSecureCoding>
@property (readonly, nonatomic) NSArray<NSNumber *> *bufferShape __attribute__((swift_private)) API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0));
@property (readonly, nonatomic) MLMultiArrayDataType dataType API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0));
@end

#ifdef __cplusplus
}
#endif
