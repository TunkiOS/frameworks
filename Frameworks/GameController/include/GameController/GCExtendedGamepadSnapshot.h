#pragma once
#include <os/availability.h>
#import <GameController/GCExtendedGamepad.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(10.9, 10.15), ios(7.0, 13.0), tvos(9.0, 13.0))
@interface GCExtendedGamepadSnapshot : GCExtendedGamepad
@property (copy, atomic) NSData * _Nonnull snapshotData;
- (nonnull instancetype)initWithSnapshotData:(nonnull NSData *)data;
- (nonnull instancetype)initWithController:(nonnull GCController *)controller snapshotData:(nonnull NSData *)data;
@end

enum __attribute__((enum_extensibility(open))) GCExtendedGamepadSnapshotDataVersion : NSInteger;
typedef enum GCExtendedGamepadSnapshotDataVersion GCExtendedGamepadSnapshotDataVersion;

enum API_DEPRECATED("No longer supported.", macos(10.15, 10.15), ios(13.0, 13.0), tvos(13.0, 13.0)) GCExtendedGamepadSnapshotDataVersion : NSInteger {
    GCExtendedGamepadSnapshotDataVersion1 = 256,
    GCExtendedGamepadSnapshotDataVersion2 = 257
};
extern const GCExtendedGamepadSnapshotDataVersion GCCurrentExtendedGamepadSnapshotDataVersion API_DEPRECATED("No longer supported.", macos(10.11, 10.15), ios(9.0, 13.0), tvos(9.0, 13.0));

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
    float leftThumbstickX;
    float leftThumbstickY;
    float rightThumbstickX;
    float rightThumbstickY;
    float leftTrigger;
    float rightTrigger;
    BOOL supportsClickableThumbsticks API_AVAILABLE(macos(10.14.1), ios(12.1), tvos(12.1));
    BOOL leftThumbstickButton API_AVAILABLE(macos(10.14.1), ios(12.1), tvos(12.1));
    BOOL rightThumbstickButton API_AVAILABLE(macos(10.14.1), ios(12.1), tvos(12.1));
} GCExtendedGamepadSnapshotData API_DEPRECATED("No longer supported.", macos(10.15, 10.15), ios(13.0, 13.0), tvos(13.0, 13.0));
#pragma pack(pop)
BOOL GCExtendedGamepadSnapshotDataFromNSData(GCExtendedGamepadSnapshotData * _Nullable snapshotData, NSData * _Nullable data) API_DEPRECATED("No longer supported.", macos(10.15, 10.15), ios(13.0, 13.0), tvos(13.0, 13.0));
NSData * _Nullable NSDataFromGCExtendedGamepadSnapshotData(GCExtendedGamepadSnapshotData * _Nullable snapshotData) API_DEPRECATED("No longer supported.", macos(10.15, 10.15), ios(13.0, 13.0), tvos(13.0, 13.0));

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
    float leftThumbstickX;
    float leftThumbstickY;
    float rightThumbstickX;
    float rightThumbstickY;
    float leftTrigger;
    float rightTrigger;
} GCExtendedGamepadSnapShotDataV100 API_DEPRECATED("No longer supported.", macos(10.9, 10.15), ios(7.0, 13.0), tvos(9.0, 13.0));
BOOL GCExtendedGamepadSnapShotDataV100FromNSData(GCExtendedGamepadSnapShotDataV100 * _Nullable snapshotData, NSData * _Nullable data) API_DEPRECATED("No longer supported.", macos(10.9, 10.15), ios(7.0, 13.0), tvos(9.0, 13.0));
NSData * _Nullable NSDataFromGCExtendedGamepadSnapShotDataV100(GCExtendedGamepadSnapShotDataV100 * _Nullable snapshotData) API_DEPRECATED("No longer supported.", macos(10.9, 10.15), ios(7.0, 13.0), tvos(9.0, 13.0));

#ifdef __cplusplus
}
#endif
