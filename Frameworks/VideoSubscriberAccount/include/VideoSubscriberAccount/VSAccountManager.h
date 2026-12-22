#pragma once
#include <os/availability.h>
#import <os/availability.h>
#import <Foundation/NSObject.h>
#import <VideoSubscriberAccount/VideoSubscriberAccountDefines.h>

@class NSDictionary<__covariant KeyType, __covariant ObjectType>;
@class NSString;
@class NSError;
@class UIViewController;
@class VSAccountManagerResult;
@class VSAccountMetadata;
@class VSAccountMetadataRequest;
@protocol VSAccountManagerDelegate;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern NSString *const _Nonnull VSOpenTVProviderSettingsURLString API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(macos, macCatalyst);
enum __attribute__((enum_extensibility(open))) VSAccountAccessStatus : NSInteger;
typedef enum VSAccountAccessStatus VSAccountAccessStatus;

enum API_AVAILABLE(ios(10.0), tvos(10.0)) API_UNAVAILABLE(macCatalyst) VSAccountAccessStatus : NSInteger {
    VSAccountAccessStatusNotDetermined = 0,
    VSAccountAccessStatusRestricted = 1,
    VSAccountAccessStatusDenied = 2,
    VSAccountAccessStatusGranted = 3
};
typedef NSString *VSCheckAccessOption __attribute__((swift_wrapper(enum))) API_AVAILABLE(ios(10.0), tvos(10.0)) API_UNAVAILABLE(macCatalyst);
__attribute__((visibility("default"))) extern const VSCheckAccessOption VSCheckAccessOptionPrompt API_AVAILABLE(ios(10.0), tvos(10.0)) API_UNAVAILABLE(macCatalyst);

__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), tvos(10.0)) API_UNAVAILABLE(macCatalyst)
@interface VSAccountManager : NSObject
@property (nonatomic, weak) id<VSAccountManagerDelegate> _Nullable delegate;
- (void)checkAccessStatusWithOptions:(nonnull NSDictionary<VSCheckAccessOption,id> *)options completionHandler:(nonnull void (^)(VSAccountAccessStatus, NSError * _Nullable))completionHandler API_UNAVAILABLE(macos, macCatalyst);
- (nonnull VSAccountManagerResult *)enqueueAccountMetadataRequest:(nonnull VSAccountMetadataRequest *)request completionHandler:(nonnull void (^)(VSAccountMetadata * _Nullable __strong, NSError * _Nullable))completionHandler API_UNAVAILABLE(macos, macCatalyst);
@end

API_AVAILABLE(ios(10.0), tvos(10.0)) API_UNAVAILABLE(macCatalyst)
@protocol VSAccountManagerDelegate <NSObject>
- (void)accountManager:(nonnull VSAccountManager *)accountManager presentViewController:(nonnull UIViewController *)viewController API_UNAVAILABLE(macos, macCatalyst);
- (void)accountManager:(nonnull VSAccountManager *)accountManager dismissViewController:(nonnull UIViewController *)viewController API_UNAVAILABLE(macos, macCatalyst);
@optional
- (BOOL)accountManager:(nonnull VSAccountManager *)accountManager shouldAuthenticateAccountProviderWithIdentifier:(nonnull NSString *)accountProviderIdentifier;
@end

#ifdef __cplusplus
}
#endif
