#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKOverlay.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Square images that cover the map.
__attribute__((visibility("default"))) API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.2)) API_UNAVAILABLE(watchos)
@interface MKTileOverlay : NSObject <MKOverlay>
/// Makes one with a URL in which {x}, {y}, {z} and {scale} stand for the tile.
- (nonnull instancetype)initWithURLTemplate:(nullable NSString *)URLTemplate __attribute__((objc_designated_initializer));
/// How large a tile is.
@property (atomic) CGSize tileSize;
/// Whether y goes from south to north.
@property (getter=isGeometryFlipped, atomic) BOOL geometryFlipped;
/// The lowest level that there are tiles for.
@property (atomic) NSInteger minimumZ;
/// The highest level that there are tiles for.
@property (atomic) NSInteger maximumZ;
/// The URL with names in place of the numbers.
@property (readonly, atomic, nullable) NSString *URLTemplate;
/// Whether nothing of the map below can be seen.
@property (nonatomic) BOOL canReplaceMapContent;
@end

/// Which tile is meant.
typedef struct {
    /// How far east.
    NSInteger x;
    /// How far south.
    NSInteger y;
    /// The level. Each has twice as many tiles across as the one before.
    NSInteger z;
    /// How many pixels a point has.
    CGFloat contentScaleFactor;
} MKTileOverlayPath;

/// Where tiles come from.
@interface MKTileOverlay(CustomLoading)
/// The URL of a tile.
- (nonnull NSURL *)URLForTilePath:(MKTileOverlayPath)path;
/// Fetches a tile, and gives it as the data of an image.
- (void)loadTileAtPath:(MKTileOverlayPath)path result:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))result __attribute__((swift_async(not_swift_private, 2)));
@end

#ifdef __cplusplus
}
#endif
