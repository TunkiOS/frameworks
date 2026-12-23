#import <Foundation/Foundation.h>

@class UIPrintInteractionController;

NS_ASSUME_NONNULL_BEGIN

/// The block called when a print dialog ends: whether a job was sent, and the error if it failed.
typedef void (^UIPrintInteractionCompletionHandler)(UIPrintInteractionController *printInteractionController, BOOL completed, NSError * __nullable error) API_UNAVAILABLE(tvos, watchos) API_AVAILABLE(ios(4.2)) NS_SWIFT_NAME(UIPrintInteractionController.CompletionHandler);

NS_ASSUME_NONNULL_END
