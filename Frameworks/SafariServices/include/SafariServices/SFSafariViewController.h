#pragma once
#import <Foundation/Foundation.h>
#import <SafariServices/SFFoundation.h>
#import <UIKit/UIKit.h>

@class SFSafariViewControllerConfiguration, SFSafariViewControllerPrewarmingToken;
@protocol SFSafariViewControllerDelegate;

NS_ASSUME_NONNULL_BEGIN

/// What the button that closes the page looks like.
typedef NS_ENUM(NSInteger, SFSafariViewControllerDismissButtonStyle) {
    /// It says that the user is done.
    SFSafariViewControllerDismissButtonStyleDone,
    /// It closes the page.
    SFSafariViewControllerDismissButtonStyleClose,
    /// It cancels what the page is for.
    SFSafariViewControllerDismissButtonStyleCancel,
} API_AVAILABLE(ios(11.0)) NS_SWIFT_NAME(SFSafariViewController.DismissButtonStyle);

/// Shows a web page over the app. Pages can't be drawn here: the page is opened in the system's browser, and the controller only names it and can
/// be closed. https://developer.apple.com/documentation/safariservices/sfsafariviewcontroller
__attribute__((visibility("default"))) API_AVAILABLE(ios(9.0))
@interface SFSafariViewController : UIViewController

- (instancetype)init NS_UNAVAILABLE;
- (instancetype)initWithCoder:(NSCoder *)aDecoder NS_UNAVAILABLE;
- (instancetype)initWithNibName:(nullable NSString *)nibNameOrNil bundle:(nullable NSBundle *)nibBundleOrNil NS_UNAVAILABLE;
/// Shows a page as a configuration says, which is copied. An address that isn't `http` or `https` raises an exception.
- (instancetype)initWithURL:(NSURL *)URL configuration:(SFSafariViewControllerConfiguration *)configuration NS_DESIGNATED_INITIALIZER API_AVAILABLE(ios(11.0));
/// Shows a page, as an article only if it can be.
- (instancetype)initWithURL:(NSURL *)URL entersReaderIfAvailable:(BOOL)entersReaderIfAvailable NS_DESIGNATED_INITIALIZER API_DEPRECATED_WITH_REPLACEMENT("-initWithURL:configuration:", ios(9.0, 11.0));
/// Shows a page.
- (instancetype)initWithURL:(NSURL *)URL;

/// Hears of the page.
@property (nonatomic, weak, nullable) id<SFSafariViewControllerDelegate> delegate;
/// A copy of the configuration.
@property (nonatomic, readonly, copy) SFSafariViewControllerConfiguration *configuration API_AVAILABLE(ios(11.0));
/// The color of the bars.
@property (nonatomic, nullable) UIColor *preferredBarTintColor API_DEPRECATED("Tinting the bars interferes with background effects that the system provides.", ios(10.0, 26.0));
/// The color of the buttons.
@property (nonatomic, nullable) UIColor *preferredControlTintColor API_DEPRECATED("Tinting the controls interferes with background effects that the system provides.", ios(10.0, 26.0));
/// What the button that closes the page looks like.
@property (nonatomic) SFSafariViewControllerDismissButtonStyle dismissButtonStyle API_AVAILABLE(ios(11.0));

/// Connects to servers whose pages will be shown soon. Nothing is connected here.
+ (SFSafariViewControllerPrewarmingToken *)prewarmConnectionsToURLs:(NSArray<NSURL *> *)URLs NS_SWIFT_NAME(prewarmConnections(to:)) API_AVAILABLE(ios(15.0));

@end

/// Hears of the page that a `SFSafariViewController` shows.
API_AVAILABLE(ios(9.0))
@protocol SFSafariViewControllerDelegate <NSObject>
@optional

/// Gives more to do with a page that the user shares. It isn't called here.
- (NSArray<UIActivity *> *)safariViewController:(SFSafariViewController *)controller activityItemsForURL:(NSURL *)URL title:(nullable NSString *)title;
/// Says what can't be done with a page that the user shares. It isn't called here.
- (NSArray<UIActivityType> *)safariViewController:(SFSafariViewController *)controller excludedActivityTypesForURL:(NSURL *)URL title:(nullable NSString *)title API_AVAILABLE(ios(11.0));
/// The user closed the page.
- (void)safariViewControllerDidFinish:(SFSafariViewController *)controller;
/// The first page was loaded or, here, handed to the system's browser, or not.
- (void)safariViewController:(SFSafariViewController *)controller didCompleteInitialLoad:(BOOL)didLoadSuccessfully;
/// The first page led to another one. It isn't called here.
- (void)safariViewController:(SFSafariViewController *)controller initialLoadDidRedirectToURL:(NSURL *)URL API_AVAILABLE(ios(11.0));
/// The user is about to open the page in the browser. It isn't called here.
- (void)safariViewControllerWillOpenInBrowser:(SFSafariViewController *)controller NS_SWIFT_NAME(safariViewControllerWillOpenInBrowser(_:)) API_AVAILABLE(ios(14.0));

@end

NS_ASSUME_NONNULL_END
