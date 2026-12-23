#pragma once
#include <os/availability.h>
#import <GameController/GCExtendedGamepad.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The state of such a gamepad at one moment.
API_DEPRECATED("No longer supported.", macos(10.9, 10.15), ios(7.0, 13.0), tvos(9.0, 13.0))
@interface GCExtendedGamepadSnapshot : GCExtendedGamepad
/// The state as data that can be kept.
@property (copy, atomic) NSData * _Nonnull snapshotData;
/// Makes a snapshot from data, or returns nil if it isn't valid.
- (nonnull instancetype)initWithSnapshotData:(nonnull NSData *)data;
/// Makes a snapshot from data that belongs to a controller.
- (nonnull instancetype)initWithController:(nonnull GCController *)controller snapshotData:(nonnull NSData *)data;
@end

enum __attribute__((enum_extensibility(open))) GCExtendedGamepadSnapshotDataVersion : NSInteger;
typedef enum GCExtendedGamepadSnapshotDataVersion GCExtendedGamepadSnapshotDataVersion;

/// The version of a state as data.
enum API_DEPRECATED("No longer supported.", macos(10.15, 10.15), ios(13.0, 13.0), tvos(13.0, 13.0)) GCExtendedGamepadSnapshotDataVersion : NSInteger {
    /// The first.
    GCExtendedGamepadSnapshotDataVersion1 = 256,
    /// The second, which has the buttons of the sticks.
    GCExtendedGamepadSnapshotDataVersion2 = 257
};
/// The version that snapshots are written in.
extern const GCExtendedGamepadSnapshotDataVersion GCCurrentExtendedGamepadSnapshotDataVersion API_DEPRECATED("No longer supported.", macos(10.11, 10.15), ios(9.0, 13.0), tvos(9.0, 13.0));

#pragma pack(push, 1)
/// The state of a gamepad with two sticks as a structure.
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
    /// The left stick across, from -1 to 1.
    float leftThumbstickX;
    /// The left stick up, from -1 to 1.
    float leftThumbstickY;
    /// The right stick across, from -1 to 1.
    float rightThumbstickX;
    /// The right stick up, from -1 to 1.
    float rightThumbstickY;
    /// The trigger on the left.
    float leftTrigger;
    /// The trigger on the right.
    float rightTrigger;
    BOOL supportsClickableThumbsticks API_AVAILABLE(macos(10.14.1), ios(12.1), tvos(12.1));
    BOOL leftThumbstickButton API_AVAILABLE(macos(10.14.1), ios(12.1), tvos(12.1));
    BOOL rightThumbstickButton API_AVAILABLE(macos(10.14.1), ios(12.1), tvos(12.1));
} GCExtendedGamepadSnapshotData API_DEPRECATED("No longer supported.", macos(10.15, 10.15), ios(13.0, 13.0), tvos(13.0, 13.0));
#pragma pack(pop)
/// Reads the structure from data, and returns whether that worked.
BOOL GCExtendedGamepadSnapshotDataFromNSData(GCExtendedGamepadSnapshotData * _Nullable snapshotData, NSData * _Nullable data) API_DEPRECATED("No longer supported.", macos(10.15, 10.15), ios(13.0, 13.0), tvos(13.0, 13.0));
/// The structure as data, or nil if it isn't valid.
NSData * _Nullable NSDataFromGCExtendedGamepadSnapshotData(GCExtendedGamepadSnapshotData * _Nullable snapshotData) API_DEPRECATED("No longer supported.", macos(10.15, 10.15), ios(13.0, 13.0), tvos(13.0, 13.0));

/// The first version of that structure.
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
    /// The left stick across, from -1 to 1.
    float leftThumbstickX;
    /// The left stick up, from -1 to 1.
    float leftThumbstickY;
    /// The right stick across, from -1 to 1.
    float rightThumbstickX;
    /// The right stick up, from -1 to 1.
    float rightThumbstickY;
    /// The trigger on the left.
    float leftTrigger;
    /// The trigger on the right.
    float rightTrigger;
} GCExtendedGamepadSnapShotDataV100 API_DEPRECATED("No longer supported.", macos(10.9, 10.15), ios(7.0, 13.0), tvos(9.0, 13.0));
/// Reads the structure from data, and returns whether that worked.
BOOL GCExtendedGamepadSnapShotDataV100FromNSData(GCExtendedGamepadSnapShotDataV100 * _Nullable snapshotData, NSData * _Nullable data) API_DEPRECATED("No longer supported.", macos(10.9, 10.15), ios(7.0, 13.0), tvos(9.0, 13.0));
/// The structure as data, or nil if it isn't valid.
NSData * _Nullable NSDataFromGCExtendedGamepadSnapShotDataV100(GCExtendedGamepadSnapShotDataV100 * _Nullable snapshotData) API_DEPRECATED("No longer supported.", macos(10.9, 10.15), ios(7.0, 13.0), tvos(9.0, 13.0));

#ifdef __cplusplus
}
#endif
