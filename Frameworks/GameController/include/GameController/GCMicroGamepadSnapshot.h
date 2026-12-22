#pragma once
#include <os/availability.h>
#import <GameController/GCMicroGamepad.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(10.11, 10.15), ios(9.0, 13.0), tvos(9.0, 13.0))
@interface GCMicroGamepadSnapshot : GCMicroGamepad
@property (copy, atomic) NSData * _Nonnull snapshotData;
- (nonnull instancetype)initWithSnapshotData:(nonnull NSData *)data;
- (nonnull instancetype)initWithController:(nonnull GCController *)controller snapshotData:(nonnull NSData *)data;
@end

enum __attribute__((enum_extensibility(open))) GCMicroGamepadSnapshotDataVersion : NSInteger;
typedef enum GCMicroGamepadSnapshotDataVersion GCMicroGamepadSnapshotDataVersion;

enum API_DEPRECATED("No longer supported.", macos(10.15, 10.15), ios(13.0, 13.0), tvos(13.0, 13.0)) GCMicroGamepadSnapshotDataVersion : NSInteger {
    GCMicroGamepadSnapshotDataVersion1 = 256
};
extern const GCMicroGamepadSnapshotDataVersion GCCurrentMicroGamepadSnapshotDataVersion API_DEPRECATED("No longer supported.", macos(10.15, 10.15), ios(13.0, 13.0), tvos(13.0, 13.0));

#pragma pack(push, 1)
typedef struct {
    uint16_t version;
    uint16_t size;
    float dpadX;
    float dpadY;
    float buttonA;
    float buttonX;
} GCMicroGamepadSnapshotData API_DEPRECATED("No longer supported.", macos(10.15, 10.15), ios(13.0, 13.0), tvos(13.0, 13.0));
#pragma pack(pop)
BOOL GCMicroGamepadSnapshotDataFromNSData(GCMicroGamepadSnapshotData * _Nullable snapshotData, NSData * _Nullable data) API_DEPRECATED("No longer supported.", macos(10.15, 10.15), ios(13.0, 13.0), tvos(13.0, 13.0));
NSData * _Nullable NSDataFromGCMicroGamepadSnapshotData(GCMicroGamepadSnapshotData * _Nullable snapshotData) API_DEPRECATED("No longer supported.", macos(10.15, 10.15), ios(13.0, 13.0), tvos(13.0, 13.0));

#pragma pack(push, 1)
typedef struct {
    uint16_t version;
    uint16_t size;
    float dpadX;
    float dpadY;
    float buttonA;
    float buttonX;
} GCMicroGamepadSnapShotDataV100 API_DEPRECATED("No longer supported.", macos(10.11, 10.15), ios(9.0, 13.0), tvos(9.0, 13.0));
#pragma pack(pop)
BOOL GCMicroGamepadSnapShotDataV100FromNSData(GCMicroGamepadSnapShotDataV100 * _Nullable snapshotData, NSData * _Nullable data) API_DEPRECATED("No longer supported.", macos(10.11, 10.15), ios(9.0, 13.0), tvos(9.0, 13.0));
NSData * _Nullable NSDataFromGCMicroGamepadSnapShotDataV100(GCMicroGamepadSnapShotDataV100 * _Nullable snapshotData) API_DEPRECATED("No longer supported.", macos(10.11, 10.15), ios(9.0, 13.0), tvos(9.0, 13.0));

#ifdef __cplusplus
}
#endif
