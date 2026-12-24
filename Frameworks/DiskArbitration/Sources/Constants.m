// The patterns and watch lists the framework exports, which are objects and so are made when it is loaded.
#import <DiskArbitration/DiskArbitration.h>
#import <Foundation/Foundation.h>

__attribute__((constructor)) static void MakeConstants(void) {
    kDADiskDescriptionMatchMediaUnformatted = CFBridgingRetain(@{(__bridge NSString *)kDADiskDescriptionMediaSizeKey: @0});
    kDADiskDescriptionMatchMediaWhole = CFBridgingRetain(@{(__bridge NSString *)kDADiskDescriptionMediaWholeKey: @YES});
    kDADiskDescriptionMatchVolumeMountable = CFBridgingRetain(@{(__bridge NSString *)kDADiskDescriptionVolumeMountableKey: @YES});
    kDADiskDescriptionMatchVolumeUnrecognized = CFBridgingRetain(@{(__bridge NSString *)kDADiskDescriptionVolumeMountableKey: @NO});
    kDADiskDescriptionWatchVolumeName = CFBridgingRetain(@[(__bridge NSString *)kDADiskDescriptionVolumeNameKey]);
    kDADiskDescriptionWatchVolumePath = CFBridgingRetain(@[(__bridge NSString *)kDADiskDescriptionVolumePathKey]);
}
