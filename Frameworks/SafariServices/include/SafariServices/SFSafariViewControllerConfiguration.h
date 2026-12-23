#pragma once
#import <Foundation/Foundation.h>
#import <SafariServices/SFFoundation.h>
#import <UIKit/UIKit.h>

@class SFSafariViewControllerActivityButton;

NS_ASSUME_NONNULL_BEGIN

/// How a `SFSafariViewController` shows a page. All of it is only kept.
__attribute__((visibility("default"))) API_AVAILABLE(ios(11.0)) NS_SWIFT_NAME(SFSafariViewController.Configuration)
@interface SFSafariViewControllerConfiguration : NSObject <NSCopying>

/// Whether only the article of a page is shown, if it has one. It is off at first.
@property (nonatomic) BOOL entersReaderIfAvailable;
/// Whether the bars get smaller while the user reads on. It is on at first.
@property (nonatomic) BOOL barCollapsingEnabled;
/// A button of the app's own.
@property (nonatomic, nullable, copy) SFSafariViewControllerActivityButton *activityButton API_AVAILABLE(ios(15.0));
/// Which advertisement led to the page.
@property (nonatomic, nullable, copy) UIEventAttribution *eventAttribution API_AVAILABLE(ios(15.2)) API_UNAVAILABLE(watchos, tvos);

@end

NS_ASSUME_NONNULL_END
