// The constants CallKit exports on every platform but macOS, with the values the installed library holds.
#import <CallKit/CallKit.h>

#if !TARGET_OS_OSX
const NSErrorDomain CXErrorDomain = @"com.apple.CallKit.error";
const NSErrorDomain CXErrorDomainIncomingCall = @"com.apple.CallKit.error.incomingcall";
const NSErrorDomain CXErrorDomainRequestTransaction = @"com.apple.CallKit.error.requesttransaction";
const NSErrorDomain CXErrorDomainCallDirectoryManager = @"com.apple.CallKit.error.calldirectorymanager";
const NSErrorDomain CXErrorDomainNotificationServiceExtension = @"com.apple.CallKit.error.notificationserviceextension";
#endif
