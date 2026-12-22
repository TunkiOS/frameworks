#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreML/MLExport.h>

@class MLModelStructureProgramBlock;
@class MLModelStructureProgramNamedValueType;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((objc_subclassing_restricted)) __attribute__((visibility("default"))) __attribute__((swift_private)) API_AVAILABLE(macos(14.4), ios(17.4), watchos(10.4), tvos(17.4))
@interface MLModelStructureProgramFunction : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, copy, nonatomic) NSArray<MLModelStructureProgramNamedValueType *> * _Nonnull inputs;
@property (readonly, nonatomic, strong) MLModelStructureProgramBlock * _Nonnull block;
@end

#ifdef __cplusplus
}
#endif
