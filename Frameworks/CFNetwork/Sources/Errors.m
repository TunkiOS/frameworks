#import "Internal.h"
#import <sys/utsname.h>

/// QUIRK: the words of the errors, observed with NSURLSession on macOS 27.0; the public test pins those it can cause.
static NSString *Text(NSInteger code) {
    switch (code) {
        case NSURLErrorCancelled: return @"cancelled";
        case NSURLErrorTimedOut: return @"The request timed out.";
        case NSURLErrorUnsupportedURL: return @"unsupported URL";
        case NSURLErrorCannotFindHost: return @"A server with the specified hostname could not be found.";
        case NSURLErrorCannotConnectToHost: return @"Could not connect to the server.";
        case NSURLErrorNetworkConnectionLost: return @"The network connection was lost.";
        case NSURLErrorHTTPTooManyRedirects: return @"too many HTTP redirects";
        case NSURLErrorResourceUnavailable: return @"resource unavailable";
        case NSURLErrorNotConnectedToInternet: return @"The Internet connection appears to be offline.";
        case NSURLErrorBadServerResponse: return @"There was a bad response from the server.";
        case NSURLErrorFileDoesNotExist: return @"The requested URL was not found on this server.";
        case NSURLErrorFileIsDirectory: return @"file is directory";
        case NSURLErrorDataLengthExceedsMaximum: return @"resource exceeds maximum size";
        case NSURLErrorSecureConnectionFailed: return @"An SSL error has occurred and a secure connection to the server cannot be made.";
        default: return nil;
    }
}

NSError *CFNError(NSInteger code, NSURL *url, NSError *underlying) {
    NSMutableDictionary *info = [NSMutableDictionary dictionary];
    info[NSLocalizedDescriptionKey] = Text(code);
    info[NSURLErrorFailingURLErrorKey] = url;
    info[NSURLErrorFailingURLStringErrorKey] = url.absoluteString;
    // QUIRK: under an error there is another with the same number, in CFNetwork's domain, but not when the program cancelled. Observed on
    // macOS 27.0; the public test pins it.
    if (code != NSURLErrorCancelled) info[NSUnderlyingErrorKey] = [NSError errorWithDomain:@"kCFErrorDomainCFNetwork" code:code userInfo:underlying ? @{NSUnderlyingErrorKey: underlying} : nil];
    return [NSError errorWithDomain:NSURLErrorDomain code:code userInfo:info];
}

/// What an error of CFNError was made from.
NSError *CFNCause(NSError *error) { return [error.userInfo[NSUnderlyingErrorKey] userInfo][NSUnderlyingErrorKey]; }

NSError *CFNPOSIXError(int code, NSURL *url) {
    NSMutableDictionary *info = [NSMutableDictionary dictionary];
    info[NSURLErrorFailingURLErrorKey] = url;
    info[NSURLErrorFailingURLStringErrorKey] = url.absoluteString;
    return [NSError errorWithDomain:NSPOSIXErrorDomain code:code userInfo:info];
}

NSString *CFNProcessIdentifier(void) { return NSBundle.mainBundle.bundleIdentifier ?: NSProcessInfo.processInfo.processName; }

/// The program's name and version, this library's, and the system's.
NSString *CFNUserAgent(void) {
    static NSString *agent;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        NSDictionary *info = NSBundle.mainBundle.infoDictionary;
        NSString *name = info[@"CFBundleName"] ?: NSProcessInfo.processInfo.processName, *version = info[@"CFBundleVersion"] ?: @"(unknown version)";
        NSString *own = [NSBundle bundleForClass:CFNLoad.class].infoDictionary[@"CFBundleVersion"] ?: @"1";
        struct utsname system;
        uname(&system);
        NSString *text = [NSString stringWithFormat:[version hasPrefix:@"("] ? @"%@ %@ CFNetwork/%@ Darwin/%s" : @"%@/%@ CFNetwork/%@ Darwin/%s", name, version, own, system.release];
        // A name in other letters is percent-escaped, as only ASCII may be sent.
        agent = [text stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet characterSetWithRange:NSMakeRange(32, 95)]];
    });
    return agent;
}
