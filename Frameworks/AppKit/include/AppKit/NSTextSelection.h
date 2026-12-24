#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

// Mac Catalyst has these from UIKit's headers, as with the SDK: they are declared here for macOS only.
#if !TARGET_OS_IPHONE

/// A selection of TextKit 2: ranges, with the affinity and granularity they
/// were made with, and the attributes typing there would use.
API_UNAVAILABLE(macCatalyst) @interface NSTextSelection : NSObject <NSSecureCoding>
/// Makes a selection of the ranges.
- (nonnull instancetype)initWithRanges:(nonnull NSArray<NSTextRange *> *)textRanges affinity:(NSTextSelectionAffinity)affinity granularity:(NSTextSelectionGranularity)granularity NS_DESIGNATED_INITIALIZER NS_SWIFT_NAME(init(_:affinity:granularity:)) API_UNAVAILABLE(macCatalyst);
/// Reads a selection written by encodeWithCoder:.
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder NS_DESIGNATED_INITIALIZER API_UNAVAILABLE(macCatalyst);
/// Makes a selection of one range.
- (nonnull instancetype)initWithRange:(nonnull NSTextRange *)range affinity:(NSTextSelectionAffinity)affinity granularity:(NSTextSelectionGranularity)granularity NS_SWIFT_NAME(init(range:affinity:granularity:)) API_UNAVAILABLE(macCatalyst);
/// Makes an insertion point at the location, of character granularity.
- (nonnull instancetype)initWithLocation:(nonnull id<NSTextLocation>)location affinity:(NSTextSelectionAffinity)affinity NS_SWIFT_NAME(init(_:affinity:)) API_UNAVAILABLE(macCatalyst);
- (instancetype)init NS_UNAVAILABLE;
/// The ranges.
@property(readonly, copy) NSArray<NSTextRange *> * _Nonnull textRanges API_UNAVAILABLE(macCatalyst);
/// The unit the selection was made in.
@property(readonly) NSTextSelectionGranularity granularity API_UNAVAILABLE(macCatalyst);
/// Which side of a line break an insertion point belongs to.
@property(readonly) NSTextSelectionAffinity affinity API_UNAVAILABLE(macCatalyst);
/// Whether the selection is a passing one, such as marked text; no.
@property(readonly, getter=isTransient) BOOL transient API_UNAVAILABLE(macCatalyst);
/// The horizontal position moving up and down keeps to; 0 to begin with.
@property CGFloat anchorPositionOffset API_UNAVAILABLE(macCatalyst);
/// Whether the selection follows the order of the characters rather than their display; no to begin with.
@property(getter=isLogical) BOOL logical API_UNAVAILABLE(macCatalyst);
/// The other insertion point of a split caret, or nil.
@property(strong, nullable) id<NSTextLocation> secondarySelectionLocation API_UNAVAILABLE(macCatalyst);
/// The attributes text typed into the selection gets; none to begin with.
@property(copy) NSDictionary<NSAttributedStringKey,id> * _Nonnull typingAttributes API_UNAVAILABLE(macCatalyst);
/// A selection of other ranges with this one's affinity and granularity.
- (nonnull NSTextSelection *)textSelectionWithTextRanges:(nonnull NSArray<NSTextRange *> *)textRanges NS_SWIFT_NAME(textSelection(_:)) API_UNAVAILABLE(macCatalyst);
@end

#endif

NS_ASSUME_NONNULL_END
