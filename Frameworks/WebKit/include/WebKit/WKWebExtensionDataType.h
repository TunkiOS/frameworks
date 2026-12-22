#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <WebKit/WKFoundation.h>

typedef NSString *WKWebExtensionDataType API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((swift_wrapper(enum))) __attribute__((swift_name("WKWebExtension.DataType")));

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((visibility("default"))) extern const WKWebExtensionDataType WKWebExtensionDataTypeLocal;
API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((visibility("default"))) extern const WKWebExtensionDataType WKWebExtensionDataTypeSession;
API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((visibility("default"))) extern const WKWebExtensionDataType WKWebExtensionDataTypeSynchronized;

#ifdef __cplusplus
}
#endif
