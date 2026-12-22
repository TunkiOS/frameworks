#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <StoreKit/StoreKitDefines.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>
#else
#import <UIKit/UIKit.h>
#endif

typedef NSString *SKCloudServiceSetupOptionsKey __attribute__((swift_wrapper(enum)));
typedef NSString *SKCloudServiceSetupAction __attribute__((swift_wrapper(enum)));
typedef NSString *SKCloudServiceSetupMessageIdentifier __attribute__((swift_wrapper(enum)));
@protocol SKCloudServiceSetupViewControllerDelegate;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(10.1, 18.0)) API_UNAVAILABLE(visionos, macos, tvos)
#if TARGET_OS_OSX
@interface SKCloudServiceSetupViewController : NSViewController
#else
@interface SKCloudServiceSetupViewController : UIViewController
#endif
@property (nonatomic, weak, nullable) id<SKCloudServiceSetupViewControllerDelegate> delegate;
- (void)loadWithOptions:(nonnull NSDictionary<SKCloudServiceSetupOptionsKey,id> *)options completionHandler:(nullable void (^)(BOOL, NSError * _Nullable))completionHandler;
@end

API_DEPRECATED("No longer supported.", ios(10.1, 18.0)) API_UNAVAILABLE(macos, tvos, visionos)
@protocol SKCloudServiceSetupViewControllerDelegate <NSObject>
@optional
- (void)cloudServiceSetupViewControllerDidDismiss:(nonnull SKCloudServiceSetupViewController *)cloudServiceSetupViewController;
@end

__attribute__((visibility("default"))) extern const SKCloudServiceSetupOptionsKey SKCloudServiceSetupOptionsActionKey __attribute__((swift_name("action"))) API_DEPRECATED("No longer supported.", ios(10.1, 18.0)) API_UNAVAILABLE(visionos, macos);
__attribute__((visibility("default"))) extern const SKCloudServiceSetupOptionsKey SKCloudServiceSetupOptionsITunesItemIdentifierKey __attribute__((swift_name("iTunesItemIdentifier"))) API_DEPRECATED("No longer supported.", ios(10.1, 18.0)) API_UNAVAILABLE(visionos, macos);
__attribute__((visibility("default"))) extern const SKCloudServiceSetupOptionsKey SKCloudServiceSetupOptionsAffiliateTokenKey __attribute__((swift_name("affiliateToken"))) API_DEPRECATED("No longer supported.", ios(10.3, 18.0)) API_UNAVAILABLE(visionos, macos);
__attribute__((visibility("default"))) extern const SKCloudServiceSetupOptionsKey SKCloudServiceSetupOptionsCampaignTokenKey __attribute__((swift_name("campaignToken"))) API_DEPRECATED("No longer supported.", ios(10.3, 18.0)) API_UNAVAILABLE(visionos, macos);
__attribute__((visibility("default"))) extern const SKCloudServiceSetupOptionsKey SKCloudServiceSetupOptionsMessageIdentifierKey __attribute__((swift_name("messageIdentifier"))) API_DEPRECATED("No longer supported.", ios(11.0, 18.0)) API_UNAVAILABLE(visionos, macos);
__attribute__((visibility("default"))) extern const SKCloudServiceSetupAction SKCloudServiceSetupActionSubscribe API_DEPRECATED("No longer supported.", ios(10.1, 18.0)) API_UNAVAILABLE(visionos, macos);
__attribute__((visibility("default"))) extern const SKCloudServiceSetupMessageIdentifier SKCloudServiceSetupMessageIdentifierJoin API_DEPRECATED("No longer supported.", ios(11.0, 18.0)) API_UNAVAILABLE(visionos, macos);
__attribute__((visibility("default"))) extern const SKCloudServiceSetupMessageIdentifier SKCloudServiceSetupMessageIdentifierConnect API_DEPRECATED("No longer supported.", ios(11.0, 18.0)) API_UNAVAILABLE(visionos, macos);
__attribute__((visibility("default"))) extern const SKCloudServiceSetupMessageIdentifier SKCloudServiceSetupMessageIdentifierAddMusic API_DEPRECATED("No longer supported.", ios(11.0, 18.0)) API_UNAVAILABLE(visionos, macos);
__attribute__((visibility("default"))) extern const SKCloudServiceSetupMessageIdentifier SKCloudServiceSetupMessageIdentifierPlayMusic API_DEPRECATED("No longer supported.", ios(11.0, 18.0)) API_UNAVAILABLE(visionos, macos);

#ifdef __cplusplus
}
#endif
