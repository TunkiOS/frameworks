#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <MLCompute/MLCDefines.h>
#import <MLCompute/MLCTypes.h>

@class MLCDevice;
@class MLCTensor;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4))
@interface MLCLayer : NSObject
@property (readonly, nonatomic) NSUInteger layerID;
@property (readwrite, copy, nonatomic) NSString * _Nonnull label;
@property (readwrite, nonatomic) BOOL isDebuggingEnabled;
+ (BOOL)supportsDataType:(MLCDataType)dataType onDevice:(nonnull MLCDevice *)device;
@property (readonly, nonatomic) MLCDeviceType deviceType API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
