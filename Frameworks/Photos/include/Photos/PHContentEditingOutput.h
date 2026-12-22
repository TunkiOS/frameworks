#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class PHContentEditingInput;
@class PHAdjustmentData;
@class UTType;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8), tvos(10))
@interface PHContentEditingOutput : NSObject
- (nonnull instancetype)initWithContentEditingInput:(nonnull PHContentEditingInput *)contentEditingInput API_AVAILABLE(macos(10.11), ios(8), tvos(10));
@property (readwrite, strong, nullable) PHAdjustmentData *adjustmentData;
@property (readonly, copy) NSURL * _Nonnull renderedContentURL;
@property (readonly, copy, nullable) UTType *defaultRenderedContentType API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0));
@property (readonly, copy) NSArray<UTType *> * _Nonnull supportedRenderedContentTypes API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0));
- (nullable NSURL *)renderedContentURLForType:(nonnull UTType *)type error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(14), ios(17), tvos(17));
@end

#ifdef __cplusplus
}
#endif
