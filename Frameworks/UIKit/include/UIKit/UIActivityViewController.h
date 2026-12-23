#import <Foundation/Foundation.h>
#import <UIKit/UIActivity.h>

NS_ASSUME_NONNULL_BEGIN

/// A block told when an activity view controller's activity ends.
typedef void (^UIActivityViewControllerCompletionHandler)(UIActivityType __nullable activityType, BOOL completed) API_AVAILABLE(ios(6.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIActivityViewController.CompletionHandler);

/// A block told when an activity view controller's activity ends, with the items it returned.
typedef void (^UIActivityViewControllerCompletionWithItemsHandler)(UIActivityType __nullable activityType, BOOL completed, NSArray * __nullable returnedItems, NSError * __nullable activityError) API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIActivityViewController.CompletionWithItemsHandler);

NS_ASSUME_NONNULL_END
