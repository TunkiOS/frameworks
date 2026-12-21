#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSColor.h>

NS_ASSUME_NONNULL_BEGIN

/// A colour that can say what it looks like, in words assistive technology
/// reads.
NS_PROTOCOL_REQUIRES_EXPLICIT_IMPLEMENTATION
API_AVAILABLE(macos(11.0))
@protocol NSAccessibilityColor
@required
/// Words for what the colour looks like, such as "dark red".
@property (readonly) NSString *accessibilityName;
@end

/// Colours say what they look like.
@interface NSColor (NSAccessibilityColorConformance) <NSAccessibilityColor>
@end

NS_ASSUME_NONNULL_END
