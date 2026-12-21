#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

/// A set of ways a control may shrink to fit, each named by an identifier.
API_AVAILABLE(macos(10.13))
@interface NSUserInterfaceCompressionOptions : NSObject <NSCopying, NSCoding>
/// An empty set.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Reads a set from an archive.
- (instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// A set of the one way named.
- (instancetype)initWithIdentifier:(NSString *)identifier NS_DESIGNATED_INITIALIZER;
/// The union of the sets.
- (instancetype)initWithCompressionOptions:(NSSet<NSUserInterfaceCompressionOptions *> *)options NS_SWIFT_NAME(init(options:)) NS_DESIGNATED_INITIALIZER;
/// Whether every way of the other set is in this one.
- (BOOL)containsOptions:(NSUserInterfaceCompressionOptions *)options;
/// Whether the sets have a way in common.
- (BOOL)intersectsOptions:(NSUserInterfaceCompressionOptions *)options;
/// Whether the set has no ways.
@property (readonly, getter=isEmpty) BOOL empty;
/// The ways of both sets.
- (NSUserInterfaceCompressionOptions *)optionsByAddingOptions:(NSUserInterfaceCompressionOptions *)options NS_SWIFT_NAME(union(_:));
/// The ways of this set that are not in the other.
- (NSUserInterfaceCompressionOptions *)optionsByRemovingOptions:(NSUserInterfaceCompressionOptions *)options NS_SWIFT_NAME(subtracting(_:));
/// Leaving images out.
@property (class, readonly, copy) NSUserInterfaceCompressionOptions *hideImagesOption NS_SWIFT_NAME(hideImages);
/// Leaving text out.
@property (class, readonly, copy) NSUserInterfaceCompressionOptions *hideTextOption NS_SWIFT_NAME(hideText);
/// Using smaller margins and spacing.
@property (class, readonly, copy) NSUserInterfaceCompressionOptions *reduceMetricsOption NS_SWIFT_NAME(reduceMetrics);
/// Letting parts that were the same width differ.
@property (class, readonly, copy) NSUserInterfaceCompressionOptions *breakEqualWidthsOption NS_SWIFT_NAME(breakEqualWidths);
/// All four of the ways above.
@property (class, readonly, copy) NSUserInterfaceCompressionOptions *standardOptions NS_SWIFT_NAME(standardOptions);
@end

/// What a view that can shrink in steps answers.
@protocol NSUserInterfaceCompression
@required
/// Shrinks by the first of the sets, in order, that is enough.
- (void)compressWithPrioritizedCompressionOptions:(NSArray<NSUserInterfaceCompressionOptions *> *)prioritizedOptions NS_SWIFT_NAME(compress(withPrioritizedCompressionOptions:));
/// The smallest size the sets, in order, can bring the view to.
- (NSSize)minimumSizeWithPrioritizedCompressionOptions:(NSArray<NSUserInterfaceCompressionOptions *> *)prioritizedOptions NS_SWIFT_NAME(minimumSize(withPrioritizedCompressionOptions:));
/// The ways the view is shrunk now.
@property (readonly, copy) NSUserInterfaceCompressionOptions *activeCompressionOptions;
@end

NS_ASSUME_NONNULL_END
