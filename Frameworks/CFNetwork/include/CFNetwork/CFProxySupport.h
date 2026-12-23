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

/// The proxies that the user has set, a dictionary with the keys below that begin with kCFNetworkProxies.
__attribute__((visibility("default"))) extern CFDictionaryRef _Nullable CFNetworkCopySystemProxySettings(void) API_AVAILABLE(macos(10.6));
/// The proxies to try for a URL, in their order, by settings like those of the system. Each is a dictionary with the keys below that begin with kCFProxy.
__attribute__((visibility("default"))) extern CFArrayRef _Nonnull CFNetworkCopyProxiesForURL(CFURLRef _Nonnull url, CFDictionaryRef _Nonnull proxySettings) API_AVAILABLE(macos(10.5));
/// Called with the proxies that a script chose, or with an error.
typedef void (*CFProxyAutoConfigurationResultCallback)(void * _Nonnull, CFArrayRef _Nonnull, CFErrorRef _Nullable);
/// Runs a script that chooses the proxies for a URL, and waits for it.
__attribute__((visibility("default"))) extern CFArrayRef _Nullable CFNetworkCopyProxiesForAutoConfigurationScript(CFStringRef _Nonnull proxyAutoConfigurationScript, CFURLRef _Nonnull targetURL, CFErrorRef _Nullable * _Nullable error) API_AVAILABLE(macos(10.5));
/// Runs a script that chooses the proxies for a URL. The callback is called where the source is added to a run loop.
__attribute__((visibility("default"))) extern CFRunLoopSourceRef _Nonnull CFNetworkExecuteProxyAutoConfigurationScript(CFStringRef _Nonnull proxyAutoConfigurationScript, CFURLRef _Nonnull targetURL, CFProxyAutoConfigurationResultCallback _Nonnull cb, CFStreamClientContext * _Nonnull clientContext) API_AVAILABLE(macos(10.5)) __attribute__((cf_returns_retained));
/// The same with a script that is loaded first.
__attribute__((visibility("default"))) extern CFRunLoopSourceRef _Nonnull CFNetworkExecuteProxyAutoConfigurationURL(CFURLRef _Nonnull proxyAutoConfigURL, CFURLRef _Nonnull targetURL, CFProxyAutoConfigurationResultCallback _Nonnull cb, CFStreamClientContext * _Nonnull clientContext) API_AVAILABLE(macos(10.5)) __attribute__((cf_returns_retained));
/// The kind of a proxy, one of the values below.
__attribute__((visibility("default"))) extern const CFStringRef kCFProxyTypeKey API_AVAILABLE(macos(10.5));
/// The host of a proxy, a string.
__attribute__((visibility("default"))) extern const CFStringRef kCFProxyHostNameKey API_AVAILABLE(macos(10.5));
/// The port of a proxy, a number.
__attribute__((visibility("default"))) extern const CFStringRef kCFProxyPortNumberKey API_AVAILABLE(macos(10.5));
/// Where the script is that chooses the proxies, a URL.
__attribute__((visibility("default"))) extern const CFStringRef kCFProxyAutoConfigurationURLKey API_AVAILABLE(macos(10.5));
/// The script that chooses the proxies, a string.
__attribute__((visibility("default"))) extern const CFStringRef kCFProxyAutoConfigurationJavaScriptKey API_AVAILABLE(macos(10.7));
/// The name to give to a proxy, a string.
__attribute__((visibility("default"))) extern const CFStringRef kCFProxyUsernameKey API_AVAILABLE(macos(10.5));
/// The password to give to a proxy, a string.
__attribute__((visibility("default"))) extern const CFStringRef kCFProxyPasswordKey API_AVAILABLE(macos(10.5));
/// No proxy: connect to the server itself.
__attribute__((visibility("default"))) extern const CFStringRef kCFProxyTypeNone API_AVAILABLE(macos(10.5));
/// An HTTP proxy, which is sent the whole URL.
__attribute__((visibility("default"))) extern const CFStringRef kCFProxyTypeHTTP API_AVAILABLE(macos(10.5));
/// An HTTP proxy that opens a tunnel for TLS.
__attribute__((visibility("default"))) extern const CFStringRef kCFProxyTypeHTTPS API_AVAILABLE(macos(10.5));
/// A SOCKS proxy.
__attribute__((visibility("default"))) extern const CFStringRef kCFProxyTypeSOCKS API_AVAILABLE(macos(10.5));
/// An FTP proxy.
__attribute__((visibility("default"))) extern const CFStringRef kCFProxyTypeFTP API_AVAILABLE(macos(10.5));
/// A script that has to be loaded and asked.
__attribute__((visibility("default"))) extern const CFStringRef kCFProxyTypeAutoConfigurationURL API_AVAILABLE(macos(10.5));
/// A script that has to be asked.
__attribute__((visibility("default"))) extern const CFStringRef kCFProxyTypeAutoConfigurationJavaScript API_AVAILABLE(macos(10.7));
/// The response with which loading a script failed, in an error's information.
__attribute__((visibility("default"))) extern const CFStringRef kCFProxyAutoConfigurationHTTPResponseKey API_AVAILABLE(macos(10.5));
/// The hosts that are reached without a proxy, an array of patterns.
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesExceptionsList API_AVAILABLE(macos(10.6));
/// Whether hosts without a dot in their names are reached without a proxy.
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesExcludeSimpleHostnames API_AVAILABLE(macos(10.6));
/// Whether there is a proxy for FTP.
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesFTPEnable API_AVAILABLE(macos(10.6));
/// Whether FTP uses the passive mode.
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesFTPPassive API_AVAILABLE(macos(10.6));
/// The port of the proxy for FTP.
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesFTPPort API_AVAILABLE(macos(10.6));
/// The host of the proxy for FTP.
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesFTPProxy API_AVAILABLE(macos(10.6));
/// Whether there is a proxy for Gopher.
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesGopherEnable API_AVAILABLE(macos(10.6));
/// The port of the proxy for Gopher.
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesGopherPort API_AVAILABLE(macos(10.6));
/// The host of the proxy for Gopher.
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesGopherProxy API_AVAILABLE(macos(10.6));
/// Whether there is a proxy for HTTP.
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesHTTPEnable API_AVAILABLE(macos(10.6));
/// The port of the proxy for HTTP.
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesHTTPPort API_AVAILABLE(macos(10.6));
/// The host of the proxy for HTTP.
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesHTTPProxy API_AVAILABLE(macos(10.6));
/// Whether there is a proxy for HTTPS.
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesHTTPSEnable API_AVAILABLE(macos(10.6));
/// The port of the proxy for HTTPS.
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesHTTPSPort API_AVAILABLE(macos(10.6));
/// The host of the proxy for HTTPS.
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesHTTPSProxy API_AVAILABLE(macos(10.6));
/// Whether there is a proxy for RTSP.
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesRTSPEnable API_AVAILABLE(macos(10.6));
/// The port of the proxy for RTSP.
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesRTSPPort API_AVAILABLE(macos(10.6));
/// The host of the proxy for RTSP.
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesRTSPProxy API_AVAILABLE(macos(10.6));
/// Whether there is a SOCKS proxy.
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesSOCKSEnable API_AVAILABLE(macos(10.6));
/// The port of the SOCKS proxy.
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesSOCKSPort API_AVAILABLE(macos(10.6));
/// The host of the SOCKS proxy.
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesSOCKSProxy API_AVAILABLE(macos(10.6));
/// Whether a script chooses the proxies.
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesProxyAutoConfigEnable API_AVAILABLE(macos(10.6));
/// Where the script is.
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesProxyAutoConfigURLString API_AVAILABLE(macos(10.6));
/// The text of the script.
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesProxyAutoConfigJavaScript API_AVAILABLE(macos(10.7));
/// Whether the network is asked where the script is.
__attribute__((visibility("default"))) extern const CFStringRef kCFNetworkProxiesProxyAutoDiscoveryEnable API_AVAILABLE(macos(10.6));

#ifdef __cplusplus
}
#endif
