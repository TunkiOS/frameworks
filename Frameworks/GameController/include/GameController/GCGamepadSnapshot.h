#pragma once
#include <os/availability.h>
#import <GameController/GCGamepad.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(10.9, 10.15), ios(7.0, 13.0), tvos(9.0, 13.0))
@interface GCGamepadSnapshot : GCGamepad
@property (copy, atomic) NSData * _Nonnull snapshotData;
- (nonnull instancetype)initWithSnapshotData:(nonnull NSData *)data;
- (nonnull instancetype)initWithController:(nonnull GCController *)controller snapshotData:(nonnull NSData *)data;
@end

#pragma pack(push, 1)
typedef struct {
    uint16_t version;
    uint16_t size;
    float dpadX;
    float dpadY;
    float buttonA;
    float buttonB;
    float buttonX;
    float buttonY;
    float leftShoulder;
    float rightShoulder;
} GCGamepadSnapShotDataV100 API_DEPRECATED("No longer supported.", macos(10.9, 10.15), ios(7.0, 13.0), tvos(9.0, 13.0));
#pragma pack(pop)
BOOL GCGamepadSnapShotDataV100FromNSData(GCGamepadSnapShotDataV100 * _Nullable snapshotData, NSData * _Nullable data) API_DEPRECATED("No longer supported.", macos(10.9, 10.15), ios(7.0, 13.0), tvos(9.0, 13.0));
NSData * _Nullable NSDataFromGCGamepadSnapShotDataV100(GCGamepadSnapShotDataV100 * _Nullable snapshotData) API_DEPRECATED("No longer supported.", macos(10.9, 10.15), ios(7.0, 13.0), tvos(9.0, 13.0));

#ifdef __cplusplus
}
#endif
