#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <WebKit/WKFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((visibility("default"))) extern const NSErrorDomain WKWebExtensionMessagePortErrorDomain __attribute__((swift_name("WKWebExtensionMessagePort.errorDomain")));
enum WKWebExtensionMessagePortError : NSInteger;
typedef enum WKWebExtensionMessagePortError WKWebExtensionMessagePortError;

enum __attribute__((ns_error_domain(WKWebExtensionMessagePortErrorDomain))) __attribute__((swift_name("WKWebExtensionMessagePort.Error"))) API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) WKWebExtensionMessagePortError : NSInteger {
    WKWebExtensionMessagePortErrorUnknown = 1,
    WKWebExtensionMessagePortErrorNotConnected,
    WKWebExtensionMessagePortErrorMessageInvalid
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((swift_attr("@MainActor"))) __attribute__((swift_name("WKWebExtension.MessagePort")))
@interface WKWebExtensionMessagePort : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, nonatomic, nullable) NSString *applicationIdentifier;
@property (copy, nonatomic, nullable) void (^messageHandler)(id _Nullable __strong, NSError * _Nullable);
@property (copy, nonatomic, nullable) void (^disconnectHandler)(NSError * _Nullable);
@property (readonly, getter=isDisconnected, nonatomic) BOOL disconnected;
- (void)sendMessage:(nullable id)message completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler __attribute__((swift_name("sendMessage(_:completionHandler:)")));
- (void)disconnect;
- (void)disconnectWithError:(nullable NSError *)error __attribute__((swift_name("disconnect(throwing:)")));
@end

#ifdef __cplusplus
}
#endif
