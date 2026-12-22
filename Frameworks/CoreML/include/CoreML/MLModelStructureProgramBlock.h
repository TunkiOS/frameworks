#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreML/MLExport.h>

@class MLModelStructureProgramNamedValueType;
@class MLModelStructureProgramOperation;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((objc_subclassing_restricted)) __attribute__((visibility("default"))) __attribute__((swift_private)) API_AVAILABLE(macos(14.4), ios(17.4), watchos(10.4), tvos(17.4))
@interface MLModelStructureProgramBlock : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, copy, nonatomic) NSArray<MLModelStructureProgramNamedValueType *> * _Nonnull inputs;
@property (readonly, copy, nonatomic) NSArray<NSString *> * _Nonnull outputNames;
@property (readonly, copy, nonatomic) NSArray<MLModelStructureProgramOperation *> * _Nonnull operations;
@end

#ifdef __cplusplus
}
#endif
