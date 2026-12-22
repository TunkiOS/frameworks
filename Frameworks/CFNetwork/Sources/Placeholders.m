// Placeholder bodies for what CFNetwork declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <CFNetwork/CFNetwork.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "CFNetwork: %s is not implemented\n", name);
    abort();
}

CFIndex CFFTPCreateParsedResourceListing(CFAllocatorRef _Nullable alloc, const UInt8 * _Nonnull buffer, CFIndex bufferLength, CFDictionaryRef _Nullable * _Nullable parsed) { Stop(__func__); }
Boolean CFHTTPAuthenticationAppliesToRequest(CFHTTPAuthenticationRef _Nonnull auth, CFHTTPMessageRef _Nonnull request) { Stop(__func__); }
CFArrayRef _Nonnull CFHTTPAuthenticationCopyDomains(CFHTTPAuthenticationRef _Nonnull auth) { Stop(__func__); }
CFStringRef _Nonnull CFHTTPAuthenticationCopyMethod(CFHTTPAuthenticationRef _Nonnull auth) { Stop(__func__); }
CFStringRef _Nonnull CFHTTPAuthenticationCopyRealm(CFHTTPAuthenticationRef _Nonnull auth) { Stop(__func__); }
CFHTTPAuthenticationRef _Nonnull CFHTTPAuthenticationCreateFromResponse(CFAllocatorRef _Nullable alloc, CFHTTPMessageRef _Nonnull response) { Stop(__func__); }
CFTypeID CFHTTPAuthenticationGetTypeID(void) { Stop(__func__); }
Boolean CFHTTPAuthenticationIsValid(CFHTTPAuthenticationRef _Nonnull auth, CFStreamError * _Nullable error) { Stop(__func__); }
Boolean CFHTTPAuthenticationRequiresAccountDomain(CFHTTPAuthenticationRef _Nonnull auth) { Stop(__func__); }
Boolean CFHTTPAuthenticationRequiresOrderedRequests(CFHTTPAuthenticationRef _Nonnull auth) { Stop(__func__); }
Boolean CFHTTPAuthenticationRequiresUserNameAndPassword(CFHTTPAuthenticationRef _Nonnull auth) { Stop(__func__); }
Boolean CFHTTPMessageAddAuthentication(CFHTTPMessageRef _Nonnull request, CFHTTPMessageRef _Nullable authenticationFailureResponse, CFStringRef _Nonnull username, CFStringRef _Nonnull password, CFStringRef _Nullable authenticationScheme, Boolean forProxy) { Stop(__func__); }
Boolean CFHTTPMessageAppendBytes(CFHTTPMessageRef _Nonnull message, const UInt8 * _Nonnull newBytes, CFIndex numBytes) { Stop(__func__); }
Boolean CFHTTPMessageApplyCredentialDictionary(CFHTTPMessageRef _Nonnull request, CFHTTPAuthenticationRef _Nonnull auth, CFDictionaryRef _Nonnull dict, CFStreamError * _Nullable error) { Stop(__func__); }
Boolean CFHTTPMessageApplyCredentials(CFHTTPMessageRef _Nonnull request, CFHTTPAuthenticationRef _Nonnull auth, CFStringRef _Nullable username, CFStringRef _Nullable password, CFStreamError * _Nullable error) { Stop(__func__); }
CFDictionaryRef _Nullable CFHTTPMessageCopyAllHeaderFields(CFHTTPMessageRef _Nonnull message) { Stop(__func__); }
CFDataRef _Nullable CFHTTPMessageCopyBody(CFHTTPMessageRef _Nonnull message) { Stop(__func__); }
CFStringRef _Nullable CFHTTPMessageCopyHeaderFieldValue(CFHTTPMessageRef _Nonnull message, CFStringRef _Nonnull headerField) { Stop(__func__); }
CFStringRef _Nullable CFHTTPMessageCopyRequestMethod(CFHTTPMessageRef _Nonnull request) { Stop(__func__); }
CFURLRef _Nullable CFHTTPMessageCopyRequestURL(CFHTTPMessageRef _Nonnull request) { Stop(__func__); }
CFStringRef _Nullable CFHTTPMessageCopyResponseStatusLine(CFHTTPMessageRef _Nonnull response) { Stop(__func__); }
CFDataRef _Nullable CFHTTPMessageCopySerializedMessage(CFHTTPMessageRef _Nonnull message) { Stop(__func__); }
CFStringRef _Nonnull CFHTTPMessageCopyVersion(CFHTTPMessageRef _Nonnull message) { Stop(__func__); }
CFHTTPMessageRef _Nonnull CFHTTPMessageCreateCopy(CFAllocatorRef _Nullable alloc, CFHTTPMessageRef _Nonnull message) { Stop(__func__); }
CFHTTPMessageRef _Nonnull CFHTTPMessageCreateEmpty(CFAllocatorRef _Nullable alloc, Boolean isRequest) { Stop(__func__); }
CFHTTPMessageRef _Nonnull CFHTTPMessageCreateRequest(CFAllocatorRef _Nullable alloc, CFStringRef _Nonnull requestMethod, CFURLRef _Nonnull url, CFStringRef _Nonnull httpVersion) { Stop(__func__); }
CFHTTPMessageRef _Nonnull CFHTTPMessageCreateResponse(CFAllocatorRef _Nullable alloc, CFIndex statusCode, CFStringRef _Nullable statusDescription, CFStringRef _Nonnull httpVersion) { Stop(__func__); }
CFIndex CFHTTPMessageGetResponseStatusCode(CFHTTPMessageRef _Nonnull response) { Stop(__func__); }
CFTypeID CFHTTPMessageGetTypeID(void) { Stop(__func__); }
Boolean CFHTTPMessageIsHeaderComplete(CFHTTPMessageRef _Nonnull message) { Stop(__func__); }
Boolean CFHTTPMessageIsRequest(CFHTTPMessageRef _Nonnull message) { Stop(__func__); }
void CFHTTPMessageSetBody(CFHTTPMessageRef _Nonnull message, CFDataRef _Nonnull bodyData) { Stop(__func__); }
void CFHTTPMessageSetHeaderFieldValue(CFHTTPMessageRef _Nonnull message, CFStringRef _Nonnull headerField, CFStringRef _Nullable value) { Stop(__func__); }
void CFHostCancelInfoResolution(CFHostRef _Nonnull theHost, CFHostInfoType info) { Stop(__func__); }
CFHostRef _Nonnull CFHostCreateCopy(CFAllocatorRef _Nullable alloc, CFHostRef _Nonnull host) { Stop(__func__); }
CFHostRef _Nonnull CFHostCreateWithAddress(CFAllocatorRef _Nullable allocator, CFDataRef _Nonnull addr) { Stop(__func__); }
CFHostRef _Nonnull CFHostCreateWithName(CFAllocatorRef _Nullable allocator, CFStringRef _Nonnull hostname) { Stop(__func__); }
CFArrayRef _Nullable CFHostGetAddressing(CFHostRef _Nonnull theHost, Boolean * _Nullable hasBeenResolved) { Stop(__func__); }
CFArrayRef _Nullable CFHostGetNames(CFHostRef _Nonnull theHost, Boolean * _Nullable hasBeenResolved) { Stop(__func__); }
CFDataRef _Nullable CFHostGetReachability(CFHostRef _Nonnull theHost, Boolean * _Nullable hasBeenResolved) { Stop(__func__); }
CFTypeID CFHostGetTypeID(void) { Stop(__func__); }
void CFHostScheduleWithRunLoop(CFHostRef _Nonnull theHost, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) { Stop(__func__); }
Boolean CFHostSetClient(CFHostRef _Nonnull theHost, CFHostClientCallBack _Nullable clientCB, CFHostClientContext * _Nullable clientContext) { Stop(__func__); }
Boolean CFHostStartInfoResolution(CFHostRef _Nonnull theHost, CFHostInfoType info, CFStreamError * _Nullable error) { Stop(__func__); }
void CFHostUnscheduleFromRunLoop(CFHostRef _Nonnull theHost, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) { Stop(__func__); }
CFNetDiagnosticStatus CFNetDiagnosticCopyNetworkStatusPassively(CFNetDiagnosticRef _Nonnull details, CFStringRef _Nullable * _Nullable description) { Stop(__func__); }
CFNetDiagnosticRef _Nonnull CFNetDiagnosticCreateWithStreams(CFAllocatorRef _Nullable alloc, CFReadStreamRef _Nullable readStream, CFWriteStreamRef _Nullable writeStream) { Stop(__func__); }
CFNetDiagnosticRef _Nonnull CFNetDiagnosticCreateWithURL(CFAllocatorRef _Nonnull alloc, CFURLRef _Nonnull url) { Stop(__func__); }
CFNetDiagnosticStatus CFNetDiagnosticDiagnoseProblemInteractively(CFNetDiagnosticRef _Nonnull details) { Stop(__func__); }
void CFNetDiagnosticSetName(CFNetDiagnosticRef _Nonnull details, CFStringRef _Nonnull name) { Stop(__func__); }
CFNetServiceBrowserRef _Nonnull CFNetServiceBrowserCreate(CFAllocatorRef _Nullable alloc, CFNetServiceBrowserClientCallBack _Nonnull clientCB, CFNetServiceClientContext * _Nonnull clientContext) { Stop(__func__); }
CFTypeID CFNetServiceBrowserGetTypeID(void) { Stop(__func__); }
void CFNetServiceBrowserInvalidate(CFNetServiceBrowserRef _Nonnull browser) { Stop(__func__); }
void CFNetServiceBrowserScheduleWithRunLoop(CFNetServiceBrowserRef _Nonnull browser, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) { Stop(__func__); }
Boolean CFNetServiceBrowserSearchForDomains(CFNetServiceBrowserRef _Nonnull browser, Boolean registrationDomains, CFStreamError * _Nullable error) { Stop(__func__); }
Boolean CFNetServiceBrowserSearchForServices(CFNetServiceBrowserRef _Nonnull browser, CFStringRef _Nonnull domain, CFStringRef _Nonnull serviceType, CFStreamError * _Nullable error) { Stop(__func__); }
void CFNetServiceBrowserStopSearch(CFNetServiceBrowserRef _Nonnull browser, CFStreamError * _Nullable error) { Stop(__func__); }
void CFNetServiceBrowserUnscheduleFromRunLoop(CFNetServiceBrowserRef _Nonnull browser, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) { Stop(__func__); }
void CFNetServiceCancel(CFNetServiceRef _Nonnull theService) { Stop(__func__); }
CFNetServiceRef _Nonnull CFNetServiceCreate(CFAllocatorRef _Nullable alloc, CFStringRef _Nonnull domain, CFStringRef _Nonnull serviceType, CFStringRef _Nonnull name, SInt32 port) { Stop(__func__); }
CFNetServiceRef _Nonnull CFNetServiceCreateCopy(CFAllocatorRef _Nullable alloc, CFNetServiceRef _Nonnull service) { Stop(__func__); }
CFDictionaryRef _Nullable CFNetServiceCreateDictionaryWithTXTData(CFAllocatorRef _Nullable alloc, CFDataRef _Nonnull txtRecord) { Stop(__func__); }
CFDataRef _Nullable CFNetServiceCreateTXTDataWithDictionary(CFAllocatorRef _Nullable alloc, CFDictionaryRef _Nonnull keyValuePairs) { Stop(__func__); }
CFArrayRef _Nullable CFNetServiceGetAddressing(CFNetServiceRef _Nonnull theService) { Stop(__func__); }
CFStringRef _Nonnull CFNetServiceGetDomain(CFNetServiceRef _Nonnull theService) { Stop(__func__); }
CFStringRef _Nonnull CFNetServiceGetName(CFNetServiceRef _Nonnull theService) { Stop(__func__); }
SInt32 CFNetServiceGetPortNumber(CFNetServiceRef _Nonnull theService) { Stop(__func__); }
CFDataRef _Nullable CFNetServiceGetTXTData(CFNetServiceRef _Nonnull theService) { Stop(__func__); }
CFStringRef _Nullable CFNetServiceGetTargetHost(CFNetServiceRef _Nonnull theService) { Stop(__func__); }
CFStringRef _Nonnull CFNetServiceGetType(CFNetServiceRef _Nonnull theService) { Stop(__func__); }
CFTypeID CFNetServiceGetTypeID(void) { Stop(__func__); }
CFNetServiceMonitorRef _Nonnull CFNetServiceMonitorCreate(CFAllocatorRef _Nullable alloc, CFNetServiceRef _Nonnull theService, CFNetServiceMonitorClientCallBack _Nonnull clientCB, CFNetServiceClientContext * _Nonnull clientContext) { Stop(__func__); }
CFTypeID CFNetServiceMonitorGetTypeID(void) { Stop(__func__); }
void CFNetServiceMonitorInvalidate(CFNetServiceMonitorRef _Nonnull monitor) { Stop(__func__); }
void CFNetServiceMonitorScheduleWithRunLoop(CFNetServiceMonitorRef _Nonnull monitor, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) { Stop(__func__); }
Boolean CFNetServiceMonitorStart(CFNetServiceMonitorRef _Nonnull monitor, CFNetServiceMonitorType recordType, CFStreamError * _Nullable error) { Stop(__func__); }
void CFNetServiceMonitorStop(CFNetServiceMonitorRef _Nonnull monitor, CFStreamError * _Nullable error) { Stop(__func__); }
void CFNetServiceMonitorUnscheduleFromRunLoop(CFNetServiceMonitorRef _Nonnull monitor, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) { Stop(__func__); }
Boolean CFNetServiceRegister(CFNetServiceRef _Nonnull theService, CFStreamError * _Nullable error) { Stop(__func__); }
Boolean CFNetServiceRegisterWithOptions(CFNetServiceRef _Nonnull theService, CFOptionFlags options, CFStreamError * _Nullable error) { Stop(__func__); }
Boolean CFNetServiceResolve(CFNetServiceRef _Nonnull theService, CFStreamError * _Nullable error) { Stop(__func__); }
Boolean CFNetServiceResolveWithTimeout(CFNetServiceRef _Nonnull theService, CFTimeInterval timeout, CFStreamError * _Nullable error) { Stop(__func__); }
void CFNetServiceScheduleWithRunLoop(CFNetServiceRef _Nonnull theService, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) { Stop(__func__); }
Boolean CFNetServiceSetClient(CFNetServiceRef _Nonnull theService, CFNetServiceClientCallBack _Nullable clientCB, CFNetServiceClientContext * _Nullable clientContext) { Stop(__func__); }
Boolean CFNetServiceSetTXTData(CFNetServiceRef _Nonnull theService, CFDataRef _Nonnull txtRecord) { Stop(__func__); }
void CFNetServiceUnscheduleFromRunLoop(CFNetServiceRef _Nonnull theService, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) { Stop(__func__); }
CFArrayRef _Nullable CFNetworkCopyProxiesForAutoConfigurationScript(CFStringRef _Nonnull proxyAutoConfigurationScript, CFURLRef _Nonnull targetURL, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
CFArrayRef _Nonnull CFNetworkCopyProxiesForURL(CFURLRef _Nonnull url, CFDictionaryRef _Nonnull proxySettings) { Stop(__func__); }
CFDictionaryRef _Nullable CFNetworkCopySystemProxySettings(void) { Stop(__func__); }
CFRunLoopSourceRef _Nonnull CFNetworkExecuteProxyAutoConfigurationScript(CFStringRef _Nonnull proxyAutoConfigurationScript, CFURLRef _Nonnull targetURL, CFProxyAutoConfigurationResultCallback _Nonnull cb, CFStreamClientContext * _Nonnull clientContext) { Stop(__func__); }
CFRunLoopSourceRef _Nonnull CFNetworkExecuteProxyAutoConfigurationURL(CFURLRef _Nonnull proxyAutoConfigURL, CFURLRef _Nonnull targetURL, CFProxyAutoConfigurationResultCallback _Nonnull cb, CFStreamClientContext * _Nonnull clientContext) { Stop(__func__); }
CFReadStreamRef _Nonnull CFReadStreamCreateForHTTPRequest(CFAllocatorRef _Nullable alloc, CFHTTPMessageRef _Nonnull request) { Stop(__func__); }
CFReadStreamRef _Nonnull CFReadStreamCreateForStreamedHTTPRequest(CFAllocatorRef _Nullable alloc, CFHTTPMessageRef _Nonnull requestHeaders, CFReadStreamRef _Nonnull requestBody) { Stop(__func__); }
CFReadStreamRef _Nonnull CFReadStreamCreateWithFTPURL(CFAllocatorRef _Nullable alloc, CFURLRef _Nonnull ftpURL) { Stop(__func__); }
void CFStreamCreatePairWithSocketToCFHost(CFAllocatorRef _Nullable alloc, CFHostRef _Nonnull host, SInt32 port, CFReadStreamRef _Nullable * _Nullable readStream, CFWriteStreamRef _Nullable * _Nullable writeStream) { Stop(__func__); }
void CFStreamCreatePairWithSocketToNetService(CFAllocatorRef _Nullable alloc, CFNetServiceRef _Nonnull service, CFReadStreamRef _Nullable * _Nullable readStream, CFWriteStreamRef _Nullable * _Nullable writeStream) { Stop(__func__); }
CFWriteStreamRef _Nonnull CFWriteStreamCreateWithFTPURL(CFAllocatorRef _Nullable alloc, CFURLRef _Nonnull ftpURL) { Stop(__func__); }
