#pragma once
#include <os/availability.h>
#import <GameController/GCGamepad.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The state of such a gamepad at one moment.
API_DEPRECATED("No longer supported.", macos(10.9, 10.15), ios(7.0, 13.0), tvos(9.0, 13.0))
@interface GCGamepadSnapshot : GCGamepad
/// The state as data that can be kept.
@property (copy, atomic) NSData * _Nonnull snapshotData;
/// Makes a snapshot from data, or returns nil if it isn't valid.
- (nonnull instancetype)initWithSnapshotData:(nonnull NSData *)data;
/// Makes a snapshot from data that belongs to a controller.
- (nonnull instancetype)initWithController:(nonnull GCController *)controller snapshotData:(nonnull NSData *)data;
@end

#pragma pack(push, 1)
/// The state of such a gamepad as a structure.
typedef struct {
    /// The version of the structure.
    uint16_t version;
    /// How many bytes the structure takes.
    uint16_t size;
    /// The direction pad across, from -1 to 1.
    float dpadX;
    /// The direction pad up, from -1 to 1.
    float dpadY;
    /// The button A.
    float buttonA;
    /// The button B.
    float buttonB;
    /// The button X.
    float buttonX;
    /// The button Y.
    float buttonY;
    /// The button on the left shoulder.
    float leftShoulder;
    /// The button on the right shoulder.
    float rightShoulder;
} GCGamepadSnapShotDataV100 API_DEPRECATED("No longer supported.", macos(10.9, 10.15), ios(7.0, 13.0), tvos(9.0, 13.0));
#pragma pack(pop)
/// Reads the structure from data, and returns whether that worked.
BOOL GCGamepadSnapShotDataV100FromNSData(GCGamepadSnapShotDataV100 * _Nullable snapshotData, NSData * _Nullable data) API_DEPRECATED("No longer supported.", macos(10.9, 10.15), ios(7.0, 13.0), tvos(9.0, 13.0));
/// The structure as data, or nil if it isn't valid.
NSData * _Nullable NSDataFromGCGamepadSnapShotDataV100(GCGamepadSnapShotDataV100 * _Nullable snapshotData) API_DEPRECATED("No longer supported.", macos(10.9, 10.15), ios(7.0, 13.0), tvos(9.0, 13.0));

#ifdef __cplusplus
}
#endif
