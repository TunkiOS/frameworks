#import <Foundation/Foundation.h>

@class QTMovie;

NS_ASSUME_NONNULL_BEGIN

/// A QuickTime movie in an archive. QuickTime movies are no longer read: a
/// movie can only be decoded, and then holds no movie.
API_DEPRECATED("", macos(10.0, 10.5)) API_UNAVAILABLE(macCatalyst)
@interface NSMovie : NSObject <NSCoding>
/// A movie that holds nothing, whatever the archive has.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// Returns nil.
- (nullable instancetype)init NS_DESIGNATED_INITIALIZER API_DEPRECATED("As of macOS 10.15 this method always returns nil.", macos(10.0, 10.5));
/// Returns nil.
- (nullable instancetype)initWithMovie:(QTMovie *)movie NS_DESIGNATED_INITIALIZER API_DEPRECATED("As of macOS 10.15 this method always returns nil.", macos(10.0, 10.5));
/// Always nil.
- (nullable QTMovie *)QTMovie API_DEPRECATED("As of macOS 10.15 this method always returns nil.", macos(10.0, 10.5));
/// Writes that the movie has no data.
- (void)encodeWithCoder:(NSCoder *)coder;
@end

NS_ASSUME_NONNULL_END
