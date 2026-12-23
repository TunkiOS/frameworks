#pragma once
#import <Foundation/Foundation.h>
#import <SafariServices/SFFoundation.h>

NS_ASSUME_NONNULL_BEGIN

/// Keeps connections open that were made before a page is shown.
__attribute__((visibility("default"))) API_AVAILABLE(ios(15.0)) NS_SWIFT_NAME(SFSafariViewController.PrewarmingToken)
@interface SFSafariViewControllerPrewarmingToken : NSObject

- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
/// Closes the connections.
- (void)invalidate;

@end

NS_ASSUME_NONNULL_END
