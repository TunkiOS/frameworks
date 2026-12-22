#import <Foundation/Foundation.h>

@class NSImage;

NS_ASSUME_NONNULL_BEGIN

/// The icon of a file wrapper.
@interface NSFileWrapper (NSExtensions)
/// The icon set for the wrapper; for a wrapper read from disk, its type's icon until one is set; nil for one made in memory.
@property (nullable, strong) NSImage *icon API_UNAVAILABLE(macCatalyst);
@end

NS_ASSUME_NONNULL_END
