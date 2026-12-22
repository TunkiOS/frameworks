#pragma once
#include <os/availability.h>
#include <CFNetwork/CFNetworkDefs.h>
#include <CoreFoundation/CFArray.h>
#include <CoreFoundation/CFString.h>
#include <CoreFoundation/CFURL.h>
#include <CoreFoundation/CFError.h>
#include <CoreFoundation/CFRunLoop.h>
#include <CoreFoundation/CFStream.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern CFDictionaryRef _Nullable CFNetworkCopySystemProxySettings(void) API_AVAILABLE(macos(10.6));
__attribute__((visibility("default"))) extern CFArrayRef _Nonnull CFNetworkCopyProxiesForURL(CFURLRef _Nonnull url, CFDictionaryRef _Nonnull proxySettings) API_AVAILABLE(macos(10.5));
typedef void (*CFProxyAutoConfigurationResultCallback)(void * _Nonnull, CFArrayRef _Nonnull, CFErrorRef _Nullable);
__attribute__((visibility("default"))) extern CFArrayRef _Nullable CFNetworkCopyProxiesForAutoConfigurationScript(CFStringRef _Nonnull proxyAutoConfigurationScript, CFURLRef _Nonnull targetURL, CFErrorRef _Nullable * _Nullable error) API_AVAILABLE(macos(10.5));
__attribute__((visibility("default"))) extern CFRunLoopSourceRef _Nonnull CFNetworkExecuteProxyAutoConfigurationScript(CFStringRef _Nonnull proxyAutoConfigurationScript, CFURLRef _Nonnull targetURL, CFProxyAutoConfigurationResultCallback _Nonnull cb, CFStreamClientContext * _Nonnull clientContext) API_AVAILABLE(macos(10.5)) __attribute__((cf_returns_retained));
__attribute__((visibility("default"))) extern CFRunLoopSourceRef _Nonnull CFNetworkExecuteProxyAutoConfigurationURL(CFURLRef _Nonnull proxyAutoConfigURL, CFURLRef _Nonnull targetURL, CFProxyAutoConfigurationResultCallback _Nonnull cb, CFStreamClientContext * _Nonnull clientContext) API_AVAILABLE(macos(10.5)) __attribute__((cf_returns_retained));
__attribute__((visibility("default"))) extern const CFStringRef kCFProxyTypeKey API_AVAILABLE(macos(10.5));
__attribute__((visibility("default"))) extern const CFStringRef kCFProxyHostNameKey API_AVAILABLE(macos(10.5));
__attribute__((visibility("default"))) extern const CFStringRef kCFProxyPortNumberKey API_AVAILABLE(macos(10.5));
__attribute__((visibility("default"))) extern const CFStringRef kCFProxyAutoConfigurationURLKey API_AVAILABLE(macos(10.5));
__attribute__((visibility("default"))) extern const CFStringRef kCFProxyAutoConfigurationJavaScriptKey API_AVAILABLE(macos(10.7));
__attribute__((visibility("default"))) extern const CFStringRef kCFProxyUsernameKey API_AVAILABLE(macos(10.5));
__attribute__((visibility("default"))) extern const CFStringRef kCFProxyPasswordKey API_AVAILABLE(macos(10.5));
__attribute__((visibility("default"))) extern const CFStringRef kCFProxyTypeNone API_AVAILABLE(macos(10.5));
__attribute__((visibility("default"))) extern const CFStringRef kCFProxyTypeHTTP API_AVAILABLE(macos(10.5));
__attribute__((visibility("default"))) extern const CFStringRef kCFProxyTypeHTTPS API_AVAILABLE(macos(10.5));
__attribute__((visibility("default"))) extern const CFStringRef kCFProxyTypeSOCKS API_AVAILABLE(macos(10.5));
__attribute__((visibility("default"))) extern const CFStringRef kCFProxyTypeFTP API_AVAILABLE(macos(10.5));
__attribute__((visibility("default"))) extern const CFStringRef kCFProxyTypeAutoConfigurationURL API_AVAILABLE(macos(10.5));
__attribute__((visibility("default"))) extern const CFStringRef kCFProxyTypeAutoConfigurationJavaScript API_AVAILABLE(macos(10.7));
__attribute__((visibility("default"))) extern const CFStringRef kCFProxyAutoConfigurationHTTPResponseKey API_AVAILABLE(macos(10.5));
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesExceptionsList API_AVAILABLE(macos(10.6));
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesExcludeSimpleHostnames API_AVAILABLE(macos(10.6));
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesFTPEnable API_AVAILABLE(macos(10.6));
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesFTPPassive API_AVAILABLE(macos(10.6));
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesFTPPort API_AVAILABLE(macos(10.6));
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesFTPProxy API_AVAILABLE(macos(10.6));
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesGopherEnable API_AVAILABLE(macos(10.6));
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesGopherPort API_AVAILABLE(macos(10.6));
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesGopherProxy API_AVAILABLE(macos(10.6));
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesHTTPEnable API_AVAILABLE(macos(10.6));
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesHTTPPort API_AVAILABLE(macos(10.6));
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesHTTPProxy API_AVAILABLE(macos(10.6));
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesHTTPSEnable API_AVAILABLE(macos(10.6));
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesHTTPSPort API_AVAILABLE(macos(10.6));
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesHTTPSProxy API_AVAILABLE(macos(10.6));
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesRTSPEnable API_AVAILABLE(macos(10.6));
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesRTSPPort API_AVAILABLE(macos(10.6));
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesRTSPProxy API_AVAILABLE(macos(10.6));
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesSOCKSEnable API_AVAILABLE(macos(10.6));
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesSOCKSPort API_AVAILABLE(macos(10.6));
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesSOCKSProxy API_AVAILABLE(macos(10.6));
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesProxyAutoConfigEnable API_AVAILABLE(macos(10.6));
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesProxyAutoConfigURLString API_AVAILABLE(macos(10.6));
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesProxyAutoConfigJavaScript API_AVAILABLE(macos(10.7));
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesProxyAutoDiscoveryEnable API_AVAILABLE(macos(10.6));

#ifdef __cplusplus
}
#endif
