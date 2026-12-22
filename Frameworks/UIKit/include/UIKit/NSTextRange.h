#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

@class NSTextRange;
@protocol NSTextLocation;

/// A position in a document of TextKit 2.
API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0)) NS_PROTOCOL_REQUIRES_EXPLICIT_IMPLEMENTATION
@protocol NSTextLocation <NSObject>
/// Orders this location against another in the same document.
- (NSComparisonResult)compare:(id <NSTextLocation>)location API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
/// Whether this location is the same position as another.
- (BOOL)isEqual:(nullable id)location;
/// A hash that agrees with equality.
@property (readonly) NSUInteger hash;
@end

/// A stretch of a document between two locations. An empty range starts
/// and ends at the same location.
API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0))
@interface NSTextRange : NSObject
/// Makes a range from the location to the end location (the location itself when nil); nil when the end comes before the start.
- (nullable instancetype)initWithLocation:(id <NSTextLocation>)location endLocation:(nullable id <NSTextLocation>)endLocation NS_DESIGNATED_INITIALIZER;
/// Makes an empty range at the location.
- (instancetype)initWithLocation:(id <NSTextLocation>)location NS_SWIFT_NAME(init(location:));
/// Whether the range starts and ends at the same location.
@property (readonly, getter=isEmpty) BOOL empty;
/// Where the range starts.
@property (strong, readonly) id <NSTextLocation> location;
/// Where the range ends.
@property (strong, readonly) id <NSTextLocation> endLocation;
/// Whether the ranges start and end at equal locations.
- (BOOL)isEqualToTextRange:(NSTextRange *)textRange;
/// Whether the location is at or after the start and before the end.
- (BOOL)containsLocation:(id <NSTextLocation>)location NS_SWIFT_NAME(contains(_:));
/// Whether the other range starts at or after the start and ends at or before the end.
- (BOOL)containsRange:(NSTextRange *)textRange NS_SWIFT_NAME(contains(_:));
/// Whether the ranges share a stretch; ranges that only touch do not.
- (BOOL)intersectsWithTextRange:(NSTextRange *)textRange NS_SWIFT_NAME(intersects(_:));
/// The stretch the ranges share, or nil.
- (nullable instancetype)textRangeByIntersectingWithTextRange:(NSTextRange *)textRange NS_SWIFT_NAME(intersection(_:));
/// The range from the earlier start to the later end.
- (instancetype)textRangeByFormingUnionWithTextRange:(NSTextRange *)textRange NS_SWIFT_NAME(union(_:));
@end

NS_ASSUME_NONNULL_END
