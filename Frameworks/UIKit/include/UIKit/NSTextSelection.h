#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

@class NSTextSelection;
@class NSTextRange;
@protocol NSTextLocation;

/// The unit a selection grows by.
typedef NS_ENUM(NSInteger, NSTextSelectionGranularity) {
    /// A character.
    NSTextSelectionGranularityCharacter,
    /// A word.
    NSTextSelectionGranularityWord,
    /// A paragraph.
    NSTextSelectionGranularityParagraph,
    /// A line.
    NSTextSelectionGranularityLine,
    /// A sentence.
    NSTextSelectionGranularitySentence,
} API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(NSTextSelection.Granularity);

/// Which side of a boundary a location belongs to.
typedef NS_ENUM(NSInteger, NSTextSelectionAffinity) {
    /// The text before it.
    NSTextSelectionAffinityUpstream = 0,
    /// The text after it.
    NSTextSelectionAffinityDownstream = 1,
} API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(NSTextSelection.Affinity);

/// A selection of TextKit 2: its ranges and how they were made.
API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface NSTextSelection : NSObject <NSSecureCoding>
/// Makes a selection of the ranges.
- (instancetype)initWithRanges:(NSArray<NSTextRange *> *)textRanges affinity:(NSTextSelectionAffinity)affinity granularity:(NSTextSelectionGranularity)granularity NS_DESIGNATED_INITIALIZER NS_SWIFT_NAME(init(_:affinity:granularity:));
/// Reads a selection from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// Makes a selection of one range.
- (instancetype)initWithRange:(NSTextRange *)range affinity:(NSTextSelectionAffinity)affinity granularity:(NSTextSelectionGranularity)granularity NS_SWIFT_NAME(init(range:affinity:granularity:));
/// Makes an empty selection at a location.
- (instancetype)initWithLocation:(id <NSTextLocation>)location affinity:(NSTextSelectionAffinity)affinity NS_SWIFT_NAME(init(_:affinity:));
/// The ranges selected.
@property (copy, readonly) NSArray<NSTextRange *> *textRanges;
/// The unit the selection grows by.
@property (readonly) NSTextSelectionGranularity granularity;
/// Which side of a boundary the selection belongs to.
@property (readonly) NSTextSelectionAffinity affinity;
/// Whether the selection is only for the moment, such as while marking text.
@property (readonly, getter=isTransient) BOOL transient;
/// The horizontal position kept when moving up and down.
@property CGFloat anchorPositionOffset;
/// Whether the selection follows the order of the text rather than the screen.
@property (getter=isLogical) BOOL logical;
/// A second insertion point, for text in both writing directions.
@property (strong, nullable) id <NSTextLocation> secondarySelectionLocation;
/// The attributes typed text takes.
@property (copy) NSDictionary<NSAttributedStringKey, id> *typingAttributes;
/// A copy of the selection with other ranges.
- (NSTextSelection *)textSelectionWithTextRanges:(NSArray<NSTextRange *> *)textRanges NS_SWIFT_NAME(textSelection(_:));
@end

NS_ASSUME_NONNULL_END
