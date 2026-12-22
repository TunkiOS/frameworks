#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@protocol OSSystemExtensionRequestDelegate;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15), ios(18.4)) API_UNAVAILABLE(watchos, tvos) extern const NSErrorDomain _Nonnull OSSystemExtensionErrorDomain;
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15), ios(18.4)) API_UNAVAILABLE(watchos, tvos) extern NSString *const _Nonnull OSBundleUsageDescriptionKey;
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15), ios(18.4)) API_UNAVAILABLE(watchos, tvos) extern NSString *const _Nonnull NSSystemExtensionUsageDescriptionKey;
__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, watchos, tvos) extern NSString *const _Nonnull OSRelatedKernelExtensionKey;
enum OSSystemExtensionErrorCode : NSInteger;
typedef enum OSSystemExtensionErrorCode OSSystemExtensionErrorCode;

enum __attribute__((ns_error_domain(OSSystemExtensionErrorDomain))) API_AVAILABLE(macos(10.15)) OSSystemExtensionErrorCode : NSInteger {
    OSSystemExtensionErrorUnknown = 1,
    OSSystemExtensionErrorMissingEntitlement = 2,
    OSSystemExtensionErrorUnsupportedParentBundleLocation = 3,
    OSSystemExtensionErrorExtensionNotFound = 4,
    OSSystemExtensionErrorExtensionMissingIdentifier = 5,
    OSSystemExtensionErrorDuplicateExtensionIdentifer = 6,
    OSSystemExtensionErrorUnknownExtensionCategory = 7,
    OSSystemExtensionErrorCodeSignatureInvalid = 8,
    OSSystemExtensionErrorValidationFailed = 9,
    OSSystemExtensionErrorForbiddenBySystemPolicy = 10,
    OSSystemExtensionErrorRequestCanceled = 11,
    OSSystemExtensionErrorRequestSuperseded = 12,
    OSSystemExtensionErrorAuthorizationRequired = 13
};
enum __attribute__((enum_extensibility(open))) OSSystemExtensionReplacementAction : NSInteger;
typedef enum OSSystemExtensionReplacementAction OSSystemExtensionReplacementAction;

enum __attribute__((swift_name("OSSystemExtensionRequest.ReplacementAction"))) API_AVAILABLE(macos(10.15)) OSSystemExtensionReplacementAction : NSInteger {
    OSSystemExtensionReplacementActionCancel,
    OSSystemExtensionReplacementActionReplace
};
enum __attribute__((enum_extensibility(open))) OSSystemExtensionRequestResult : NSInteger;
typedef enum OSSystemExtensionRequestResult OSSystemExtensionRequestResult;

enum __attribute__((swift_name("OSSystemExtensionRequest.Result"))) API_AVAILABLE(macos(10.15)) OSSystemExtensionRequestResult : NSInteger {
    OSSystemExtensionRequestCompleted,
    OSSystemExtensionRequestWillCompleteAfterReboot
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos)
@interface OSSystemExtensionRequest : NSObject
+ (nonnull instancetype)activationRequestForExtension:(nonnull NSString *)identifier queue:(nonnull dispatch_queue_t)queue __attribute__((swift_name("activationRequest(forExtensionWithIdentifier:queue:)"))) API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos);
+ (nonnull instancetype)deactivationRequestForExtension:(nonnull NSString *)identifier queue:(nonnull dispatch_queue_t)queue __attribute__((swift_name("deactivationRequest(forExtensionWithIdentifier:queue:)"))) API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos);
+ (nonnull instancetype)propertiesRequestForExtension:(nonnull NSString *)identifier queue:(nonnull dispatch_queue_t)queue __attribute__((swift_name("propertiesRequest(forExtensionWithIdentifier:queue:)"))) API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, tvos, watchos);
@property (nonatomic, weak) id<OSSystemExtensionRequestDelegate> delegate API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, tvos, watchos);
@property (readonly, nonatomic) NSString *identifier API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, tvos, watchos);
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15), ios(18.4)) API_UNAVAILABLE(watchos, tvos)
@interface OSSystemExtensionProperties : NSObject
@property (readonly, strong) NSURL *URL API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, tvos, watchos);
@property (readonly, strong) NSString * _Nonnull bundleIdentifier API_AVAILABLE(ios(18.4), macos(10.15)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, strong) NSString * _Nonnull bundleVersion API_AVAILABLE(ios(18.4), macos(10.15)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, strong) NSString * _Nonnull bundleShortVersion API_AVAILABLE(ios(18.4), macos(10.15)) API_UNAVAILABLE(tvos, watchos);
@property (readonly) BOOL isEnabled API_AVAILABLE(ios(18.4), macos(12.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly) BOOL isAwaitingUserApproval API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, tvos, watchos);
@property (readonly) BOOL isUninstalling API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, tvos, watchos);
@end

API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, tvos, watchos)
@protocol OSSystemExtensionRequestDelegate <NSObject>
- (OSSystemExtensionReplacementAction)request:(nonnull OSSystemExtensionRequest *)request actionForReplacingExtension:(nonnull OSSystemExtensionProperties *)existing withExtension:(nonnull OSSystemExtensionProperties *)ext API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos);
- (void)requestNeedsUserApproval:(nonnull OSSystemExtensionRequest *)request API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos);
- (void)request:(nonnull OSSystemExtensionRequest *)request didFinishWithResult:(OSSystemExtensionRequestResult)result __attribute__((swift_name("request(_:didFinishWithResult:)"))) API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos);
- (void)request:(nonnull OSSystemExtensionRequest *)request didFailWithError:(nonnull NSError *)error API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos);
@optional
- (void)request:(nonnull OSSystemExtensionRequest *)request foundProperties:(nonnull NSArray<OSSystemExtensionProperties *> *)properties API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, tvos, watchos);
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos)
@interface OSSystemExtensionManager : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, class) OSSystemExtensionManager *sharedManager API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, tvos, watchos);
- (void)submitRequest:(nonnull OSSystemExtensionRequest *)request API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos);
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(15.1)) API_UNAVAILABLE(ios, watchos, tvos)
@interface OSSystemExtensionInfo : NSObject
@property (readonly, copy) NSString * _Nonnull bundleIdentifier;
@property (readonly, copy) NSString * _Nonnull bundleVersion;
@property (readonly, copy) NSString * _Nonnull bundleShortVersion;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(15.1)) API_UNAVAILABLE(ios, tvos, watchos)
@protocol OSSystemExtensionsWorkspaceObserver <NSObject>
@optional
- (void)systemExtensionWillBecomeEnabled:(nonnull OSSystemExtensionInfo *)systemExtensionInfo;
- (void)systemExtensionWillBecomeDisabled:(nonnull OSSystemExtensionInfo *)systemExtensionInfo;
- (void)systemExtensionWillBecomeInactive:(nonnull OSSystemExtensionInfo *)systemExtensionInfo;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(15.1), ios(18.4)) API_UNAVAILABLE(watchos, tvos)
@interface OSSystemExtensionsWorkspace : NSObject
@property (readonly, class) OSSystemExtensionsWorkspace * _Nonnull sharedWorkspace;
- (BOOL)addObserver:(nonnull id<OSSystemExtensionsWorkspaceObserver>)observer error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("addObserver(_:)"))) API_UNAVAILABLE(ios, watchos, tvos);
- (void)removeObserver:(nonnull id<OSSystemExtensionsWorkspaceObserver>)observer __attribute__((swift_name("removeObserver(_:)"))) API_UNAVAILABLE(ios, watchos, tvos);
- (nullable NSSet<OSSystemExtensionProperties *> *)systemExtensionsForApplicationWithBundleID:(nonnull NSString *)bundleID error:(NSError * _Nullable * _Nullable)out_error __attribute__((swift_name("systemExtensions(forApplicationWithBundleID:)"))) API_AVAILABLE(ios(18.4)) API_UNAVAILABLE(macos, watchos, tvos);
@end

#ifdef __cplusplus
}
#endif
