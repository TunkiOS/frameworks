#import "Internal.h"

NSString *NSStringFromGCPoint2(GCPoint2 point) { return [NSString stringWithFormat:@"{%.*g, %.*g}", 6, point.x, 6, point.y]; }

@implementation NSValue (GCTypes)
+ (instancetype)valueWithGCPoint2:(GCPoint2)point { return [self valueWithBytes:&point objCType:@encode(GCPoint2)]; }
- (GCPoint2)GCPoint2Value {
    GCPoint2 point = GCPoint2Zero;
    [self getValue:&point size:sizeof point];
    return point;
}
@end

GCInputButtonName GCInputArcadeButtonName(NSInteger row, NSInteger column) {
    return [NSString stringWithFormat:@"Arcade Button %ld, %ld", (long)row, (long)column];
}

static NSString *BackButton(NSString *side, NSInteger position) {
    if (position < 0) [NSException raise:NSInvalidArgumentException format:@"There is no back button at position %ld: they begin at 0.", (long)position];
    return [NSString stringWithFormat:@"Back %@ Button %ld", side, (long)position];
}
GCInputButtonName GCInputBackLeftButton(NSInteger position) { return BackButton(@"Left", position); }
GCInputButtonName GCInputBackRightButton(NSInteger position) { return BackButton(@"Right", position); }

// QUIRK: the functions that read archived gamepads take empty data for one at rest, and copy as much of the structure as
// there is data. The ones for a fixed version want that version; the extended gamepad's own takes any. The ones that archive
// copy the structure as it is, whatever version it says. Observed on macOS 27.0, and pinned by the public tests ("archives").

#define ARCHIVE(type, version, read, write) \
    BOOL read(type *structure, NSData *data) { return GCArchiveRead(data, structure, sizeof(type), version); } \
    NSData *write(type *structure) { return structure ? [NSData dataWithBytes:structure length:sizeof(type)] : nil; }

ARCHIVE(GCExtendedGamepadSnapshotData, 0, GCExtendedGamepadSnapshotDataFromNSData, NSDataFromGCExtendedGamepadSnapshotData)
ARCHIVE(GCExtendedGamepadSnapShotDataV100, 0x100, GCExtendedGamepadSnapShotDataV100FromNSData, NSDataFromGCExtendedGamepadSnapShotDataV100)
ARCHIVE(GCGamepadSnapShotDataV100, 0x100, GCGamepadSnapShotDataV100FromNSData, NSDataFromGCGamepadSnapShotDataV100)
ARCHIVE(GCMicroGamepadSnapshotData, 0x100, GCMicroGamepadSnapshotDataFromNSData, NSDataFromGCMicroGamepadSnapshotData)
ARCHIVE(GCMicroGamepadSnapShotDataV100, 0x100, GCMicroGamepadSnapShotDataV100FromNSData, NSDataFromGCMicroGamepadSnapShotDataV100)
