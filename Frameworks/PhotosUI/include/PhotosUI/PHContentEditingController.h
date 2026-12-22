#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class NSImage;
@class PHAdjustmentData;
@class PHContentEditingInput;
@class PHContentEditingOutput;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(8.0), macCatalyst(14.0), macos(10.11))
@protocol PHContentEditingController <NSObject>
- (BOOL)canHandleAdjustmentData:(nonnull PHAdjustmentData *)adjustmentData API_AVAILABLE(macos(10.11), ios(8), macCatalyst(14));
- (void)startContentEditingWithInput:(nonnull PHContentEditingInput *)contentEditingInput placeholderImage:(nonnull NSImage *)placeholderImage API_AVAILABLE(macos(10.11), ios(8), macCatalyst(14));
- (void)finishContentEditingWithCompletionHandler:(nonnull void (^)(PHContentEditingOutput * _Nullable))completionHandler API_AVAILABLE(macos(10.11), ios(8), macCatalyst(14));
- (void)cancelContentEditing API_AVAILABLE(macos(10.11), ios(8), macCatalyst(14));
@property (readonly, nonatomic) BOOL shouldShowCancelConfirmation;
@end

#ifdef __cplusplus
}
#endif
