#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

/// The object a layout manager lays lines out with. Programs subclass it
/// and give it to their layout managers; layout managers here lay out text
/// themselves, so a typesetter keeps the settings it is given for the
/// program to read back.
@interface NSTypesetter : NSObject
/// Whether the leading of fonts is added between lines; yes by default.
@property BOOL usesFontLeading;
/// The behavior version followed; the 10.4 behavior by default.
@property NSTypesetterBehavior typesetterBehavior;
/// How eagerly words are hyphenated, from 0 (never) to 1; 0 by default.
@property float hyphenationFactor;
/// The space left empty at each end of a line; 0 by default.
@property CGFloat lineFragmentPadding;
/// Whether text is ordered by the Unicode bidirectional algorithm; yes by default.
@property BOOL bidiProcessingEnabled;
/// The shared concrete typesetter.
@property (class, readonly, strong) __kindof NSTypesetter *sharedSystemTypesetter NS_SWIFT_NAME(sharedSystemTypesetter);
/// The shared concrete typesetter, whatever the behavior.
+ (id)sharedSystemTypesetterForBehavior:(NSTypesetterBehavior)behavior;
/// The 10.4 behavior.
@property (class, readonly) NSTypesetterBehavior defaultTypesetterBehavior;
@end

/// The concrete typesetter, one shared by every layout manager that is given no other.
@interface NSATSTypesetter : NSTypesetter
/// The shared typesetter, made the first time it is asked for.
@property (class, readonly, strong) NSATSTypesetter *sharedTypesetter;
@end

NS_ASSUME_NONNULL_END
