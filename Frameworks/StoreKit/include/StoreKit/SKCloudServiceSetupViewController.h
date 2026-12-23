#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <StoreKit/StoreKitDefines.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>
#else
#import <UIKit/UIKit.h>
#endif

/// An option for the view that offers Apple Music.
typedef NSString *SKCloudServiceSetupOptionsKey __attribute__((swift_wrapper(enum)));
/// What the view that offers Apple Music is for.
typedef NSString *SKCloudServiceSetupAction __attribute__((swift_wrapper(enum)));
/// The words that the view that offers Apple Music starts with.
typedef NSString *SKCloudServiceSetupMessageIdentifier __attribute__((swift_wrapper(enum)));
@protocol SKCloudServiceSetupViewControllerDelegate;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(10.1, 18.0)) API_UNAVAILABLE(visionos, macos, tvos)
#if TARGET_OS_OSX
/// A view that offers Apple Music.
@interface SKCloudServiceSetupViewController : NSViewController
#else
/// A view that offers Apple Music.
@interface SKCloudServiceSetupViewController : UIViewController
#endif
/// Is told when the view goes away.
@property (nonatomic, weak, nullable) id<SKCloudServiceSetupViewControllerDelegate> delegate;
/// Gets the view ready. The handler is told whether that worked.
- (void)loadWithOptions:(nonnull NSDictionary<SKCloudServiceSetupOptionsKey,id> *)options completionHandler:(nullable void (^)(BOOL, NSError * _Nullable))completionHandler;
@end

/// Follows a view that offers Apple Music.
API_DEPRECATED("No longer supported.", ios(10.1, 18.0)) API_UNAVAILABLE(macos, tvos, visionos)
@protocol SKCloudServiceSetupViewControllerDelegate <NSObject>
@optional
/// The view went away.
- (void)cloudServiceSetupViewControllerDidDismiss:(nonnull SKCloudServiceSetupViewController *)cloudServiceSetupViewController;
@end

/// What the view is for.
__attribute__((visibility("default"))) extern const SKCloudServiceSetupOptionsKey SKCloudServiceSetupOptionsActionKey __attribute__((swift_name("action"))) API_DEPRECATED("No longer supported.", ios(10.1, 18.0)) API_UNAVAILABLE(visionos, macos);
/// The song or album that the user wanted.
__attribute__((visibility("default"))) extern const SKCloudServiceSetupOptionsKey SKCloudServiceSetupOptionsITunesItemIdentifierKey __attribute__((swift_name("iTunesItemIdentifier"))) API_DEPRECATED("No longer supported.", ios(10.1, 18.0)) API_UNAVAILABLE(visionos, macos);
/// Who earns if the user subscribes.
__attribute__((visibility("default"))) extern const SKCloudServiceSetupOptionsKey SKCloudServiceSetupOptionsAffiliateTokenKey __attribute__((swift_name("affiliateToken"))) API_DEPRECATED("No longer supported.", ios(10.3, 18.0)) API_UNAVAILABLE(visionos, macos);
/// The campaign that the program belongs to.
__attribute__((visibility("default"))) extern const SKCloudServiceSetupOptionsKey SKCloudServiceSetupOptionsCampaignTokenKey __attribute__((swift_name("campaignToken"))) API_DEPRECATED("No longer supported.", ios(10.3, 18.0)) API_UNAVAILABLE(visionos, macos);
/// The words that the view starts with.
__attribute__((visibility("default"))) extern const SKCloudServiceSetupOptionsKey SKCloudServiceSetupOptionsMessageIdentifierKey __attribute__((swift_name("messageIdentifier"))) API_DEPRECATED("No longer supported.", ios(11.0, 18.0)) API_UNAVAILABLE(visionos, macos);
/// To subscribe.
__attribute__((visibility("default"))) extern const SKCloudServiceSetupAction SKCloudServiceSetupActionSubscribe API_DEPRECATED("No longer supported.", ios(10.1, 18.0)) API_UNAVAILABLE(visionos, macos);
/// An invitation to join.
__attribute__((visibility("default"))) extern const SKCloudServiceSetupMessageIdentifier SKCloudServiceSetupMessageIdentifierJoin API_DEPRECATED("No longer supported.", ios(11.0, 18.0)) API_UNAVAILABLE(visionos, macos);
/// An invitation to connect the program.
__attribute__((visibility("default"))) extern const SKCloudServiceSetupMessageIdentifier SKCloudServiceSetupMessageIdentifierConnect API_DEPRECATED("No longer supported.", ios(11.0, 18.0)) API_UNAVAILABLE(visionos, macos);
/// An invitation to add music.
__attribute__((visibility("default"))) extern const SKCloudServiceSetupMessageIdentifier SKCloudServiceSetupMessageIdentifierAddMusic API_DEPRECATED("No longer supported.", ios(11.0, 18.0)) API_UNAVAILABLE(visionos, macos);
/// An invitation to play music.
__attribute__((visibility("default"))) extern const SKCloudServiceSetupMessageIdentifier SKCloudServiceSetupMessageIdentifierPlayMusic API_DEPRECATED("No longer supported.", ios(11.0, 18.0)) API_UNAVAILABLE(visionos, macos);

#ifdef __cplusplus
}
#endif
