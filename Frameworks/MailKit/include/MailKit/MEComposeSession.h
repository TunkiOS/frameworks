#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class MEAddressAnnotation;
@class MEComposeContext;
@class MEEmailAddress;
@class MEExtensionViewController;
@class MEMessage;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, watchos, macCatalyst, tvos)
@interface MEComposeSession : NSObject <NSSecureCoding>
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, nonatomic, strong) NSUUID * _Nonnull sessionID;
@property (readonly, nonatomic, strong) MEMessage * _Nonnull mailMessage;
@property (readonly, nonatomic, strong) MEComposeContext * _Nonnull composeContext;
- (void)reloadSession;
@end

extern const NSErrorDomain MEComposeSessionErrorDomain API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, watchos, macCatalyst, tvos);
enum MEComposeSessionErrorCode : NSInteger;
typedef enum MEComposeSessionErrorCode MEComposeSessionErrorCode;

enum __attribute__((ns_error_domain(MEComposeSessionErrorDomain))) API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, watchos, macCatalyst, tvos) MEComposeSessionErrorCode : NSInteger {
    MEComposeSessionErrorCodeInvalidRecipients = 0,
    MEComposeSessionErrorCodeInvalidHeaders = 1,
    MEComposeSessionErrorCodeInvalidBody = 2
};

API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, macCatalyst, tvos, watchos)
@protocol MEComposeSessionHandler <NSObject>
- (void)mailComposeSessionDidBegin:(nonnull MEComposeSession *)session;
- (void)mailComposeSessionDidEnd:(nonnull MEComposeSession *)session;
- (nonnull MEExtensionViewController *)viewControllerForSession:(nonnull MEComposeSession *)session;
@optional
- (void)session:(nonnull MEComposeSession *)session annotateAddressesWithCompletionHandler:(nonnull void (^)(NSDictionary<MEEmailAddress *,MEAddressAnnotation *> * _Nonnull))completionHandler __attribute__((swift_name("annotateAddressesForSession(_:completion:)")));
- (void)session:(nonnull MEComposeSession *)session canSendMessageWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completion __attribute__((swift_name("allowMessageSendForSession(_:completion:)")));
- (nonnull NSDictionary<NSString *,NSArray<NSString *> *> *)additionalHeadersForSession:(nonnull MEComposeSession *)session;
@end

#ifdef __cplusplus
}
#endif
