#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSResponder;

NS_ASSUME_NONNULL_BEGIN

/// The interface style for the key and responder: always the Macintosh style.
extern NSInterfaceStyle NSInterfaceStyleForKey(NSString * _Null_unspecified key, NSResponder * _Null_unspecified responder) API_DEPRECATED("", macos(10.0,10.8)) API_UNAVAILABLE(macCatalyst);

NS_ASSUME_NONNULL_END
