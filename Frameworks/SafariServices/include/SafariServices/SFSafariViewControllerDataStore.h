#pragma once
#import <Foundation/Foundation.h>
#import <SafariServices/SFFoundation.h>

NS_ASSUME_NONNULL_BEGIN

/// What web pages stored on this device for the app. Nothing is stored here.
__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_NAME(SFSafariViewController.DataStore)
@interface SFSafariViewControllerDataStore : NSObject

- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
/// The only one.
@property (class, nonatomic, readonly, strong) SFSafariViewControllerDataStore *defaultDataStore;
/// Deletes everything, and calls a block after that.
- (void)clearWebsiteDataWithCompletionHandler:(nullable void (^)(void))completion;

@end

NS_ASSUME_NONNULL_END
