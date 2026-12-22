#pragma once
#include <os/availability.h>
#import <GameController/GCMicroGamepad.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The state of a small gamepad at one moment.
API_DEPRECATED("No longer supported.", macos(10.11, 10.15), ios(9.0, 13.0), tvos(9.0, 13.0))
@interface GCMicroGamepadSnapshot : GCMicroGamepad
/// The state as data that can be kept.
@property (copy, atomic) NSData * _Nonnull snapshotData;
/// Makes a snapshot from data, or returns nil if it isn't valid.
- (nonnull instancetype)initWithSnapshotData:(nonnull NSData *)data;
/// Makes a snapshot from data that belongs to a controller.
- (nonnull instancetype)initWithController:(nonnull GCController *)controller snapshotData:(nonnull NSData *)data;
@end

enum __attribute__((enum_extensibility(open))) GCMicroGamepadSnapshotDataVersion : NSInteger;
typedef enum GCMicroGamepadSnapshotDataVersion GCMicroGamepadSnapshotDataVersion;

/// The version of a state as data.
enum API_DEPRECATED("No longer supported.", macos(10.15, 10.15), ios(13.0, 13.0), tvos(13.0, 13.0)) GCMicroGamepadSnapshotDataVersion : NSInteger {
    /// The first.
    GCMicroGamepadSnapshotDataVersion1 = 256
};
/// The version that snapshots are written in.
extern const GCMicroGamepadSnapshotDataVersion GCCurrentMicroGamepadSnapshotDataVersion API_DEPRECATED("No longer supported.", macos(10.15, 10.15), ios(13.0, 13.0), tvos(13.0, 13.0));

#pragma pack(push, 1)
/// The state of a small gamepad as a structure.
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
    /// The button X.
    float buttonX;
} GCMicroGamepadSnapshotData API_DEPRECATED("No longer supported.", macos(10.15, 10.15), ios(13.0, 13.0), tvos(13.0, 13.0));
#pragma pack(pop)
/// Reads the structure from data, and returns whether that worked.
BOOL GCMicroGamepadSnapshotDataFromNSData(GCMicroGamepadSnapshotData * _Nullable snapshotData, NSData * _Nullable data) API_DEPRECATED("No longer supported.", macos(10.15, 10.15), ios(13.0, 13.0), tvos(13.0, 13.0));
/// The structure as data, or nil if it isn't valid.
NSData * _Nullable NSDataFromGCMicroGamepadSnapshotData(GCMicroGamepadSnapshotData * _Nullable snapshotData) API_DEPRECATED("No longer supported.", macos(10.15, 10.15), ios(13.0, 13.0), tvos(13.0, 13.0));

#pragma pack(push, 1)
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
    /// The button X.
    float buttonX;
} GCMicroGamepadSnapShotDataV100 API_DEPRECATED("No longer supported.", macos(10.11, 10.15), ios(9.0, 13.0), tvos(9.0, 13.0));
#pragma pack(pop)
/// Reads the structure from data, and returns whether that worked.
BOOL GCMicroGamepadSnapShotDataV100FromNSData(GCMicroGamepadSnapShotDataV100 * _Nullable snapshotData, NSData * _Nullable data) API_DEPRECATED("No longer supported.", macos(10.11, 10.15), ios(9.0, 13.0), tvos(9.0, 13.0));
/// The structure as data, or nil if it isn't valid.
NSData * _Nullable NSDataFromGCMicroGamepadSnapShotDataV100(GCMicroGamepadSnapShotDataV100 * _Nullable snapshotData) API_DEPRECATED("No longer supported.", macos(10.11, 10.15), ios(9.0, 13.0), tvos(9.0, 13.0));

#ifdef __cplusplus
}
#endif
