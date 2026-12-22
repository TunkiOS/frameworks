#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKOverlay.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.9), tvos(9.2)) API_UNAVAILABLE(watchos)
@interface MKTileOverlay : NSObject <MKOverlay>
- (nonnull instancetype)initWithURLTemplate:(nullable NSString *)URLTemplate __attribute__((objc_designated_initializer));
@property (atomic) CGSize tileSize;
@property (getter=isGeometryFlipped, atomic) BOOL geometryFlipped;
@property (atomic) NSInteger minimumZ;
@property (atomic) NSInteger maximumZ;
@property (readonly, atomic, nullable) NSString *URLTemplate;
@property (nonatomic) BOOL canReplaceMapContent;
@end

typedef struct {
    NSInteger x;
    NSInteger y;
    NSInteger z;
    CGFloat contentScaleFactor;
} MKTileOverlayPath;

@interface MKTileOverlay(CustomLoading)
- (nonnull NSURL *)URLForTilePath:(MKTileOverlayPath)path;
- (void)loadTileAtPath:(MKTileOverlayPath)path result:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))result __attribute__((swift_async(not_swift_private, 2)));
@end

#ifdef __cplusplus
}
#endif
