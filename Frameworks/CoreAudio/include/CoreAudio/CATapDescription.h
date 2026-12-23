#pragma once
#include <os/availability.h>
#import <Foundation/NSString.h>
#import <Foundation/NSArray.h>
#import <Foundation/NSUUID.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CATapMuteBehavior : NSInteger;
typedef enum CATapMuteBehavior CATapMuteBehavior;

/// Whether what is tapped is still heard.
enum API_AVAILABLE(macos(13.0), ios(16.0)) CATapMuteBehavior : NSInteger {
    /// It is heard as before.
    CATapUnmuted = 0,
    /// It isn't heard.
    CATapMuted = 1,
    /// It isn't heard while something listens to the tap.
    CATapMutedWhenTapped = 2
};

/// What a tap should hear: which processes or devices, and in how many channels.
API_AVAILABLE(macos(12.0), ios(15.0))
@interface CATapDescription : NSObject
/// Describes a tap of no processes.
- (nonnull instancetype)init;
/// Describes a tap that hears some processes, mixed into two channels.
- (nonnull instancetype)initStereoMixdownOfProcesses:(nonnull NSArray<NSNumber *> *)processesObjectIDsToIncludeInTap __attribute__((swift_private));
/// Describes a tap that hears all processes but some, mixed into two channels.
- (nonnull instancetype)initStereoGlobalTapButExcludeProcesses:(nonnull NSArray<NSNumber *> *)processesObjectIDsToExcludeFromTap __attribute__((swift_private));
/// Describes a tap that hears some processes, mixed into one channel.
- (nonnull instancetype)initMonoMixdownOfProcesses:(nonnull NSArray<NSNumber *> *)processesObjectIDsToIncludeInTap __attribute__((swift_private));
/// Describes a tap that hears all processes but some, mixed into one channel.
- (nonnull instancetype)initMonoGlobalTapButExcludeProcesses:(nonnull NSArray<NSNumber *> *)processesObjectIDsToExcludeFromTap __attribute__((swift_private));
/// Describes a tap that hears what some processes play on a stream of a device.
- (nonnull instancetype)initWithProcesses:(nonnull NSArray<NSNumber *> *)processesObjectIDsToIncludeInTap andDeviceUID:(nonnull NSString *)deviceUID withStream:(NSInteger)stream __attribute__((swift_private));
/// Describes a tap that hears what all processes but some play on a stream of a device.
- (nonnull instancetype)initExcludingProcesses:(nonnull NSArray<NSNumber *> *)processesObjectIDsToExcludeFromTap andDeviceUID:(nonnull NSString *)deviceUID withStream:(NSInteger)stream __attribute__((swift_private));
/// A name for people.
@property (copy, atomic) NSString * _Nonnull name;
/// Tells the tap from others. A new description has a new one.
@property (copy, atomic) NSUUID * _Nonnull UUID;
/// The objects of the processes that are heard, or that aren't if the tap is exclusive.
@property (readwrite, copy, atomic) NSArray<NSNumber *> *processes __attribute__((swift_private));
/// The bundle identifiers of processes that are heard, or that aren't if the tap is exclusive.
@property (readwrite, copy, atomic) NSArray<NSString *> *bundleIDs API_AVAILABLE(macos(26.0));
/// Whether there is one channel instead of two.
@property (getter=isMono, readwrite, atomic) BOOL mono;
/// Whether the processes are those that are not heard.
@property (getter=isExclusive, readwrite, atomic) BOOL exclusive;
/// Whether the channels are mixed into one or two.
@property (getter=isMixdown, readwrite, atomic) BOOL mixdown;
/// Whether only the process that makes the tap sees it.
@property (getter=isPrivate, readwrite, setter=setPrivate:, atomic) BOOL privateTap;
/// Whether processes that ended are heard again once they are back.
@property (getter=isProcessRestoreEnabled, readwrite, atomic) BOOL processRestoreEnabled API_AVAILABLE(macos(26.0));
/// Whether the processes are still heard.
@property (getter=isMuted, readwrite, atomic) CATapMuteBehavior muteBehavior;
/// The UID of the device whose sound is heard. Nil for all devices.
@property (copy, atomic, nullable) NSString *deviceUID;
/// The stream of the device that is heard, from zero.
@property (copy, atomic, nullable) NSNumber *stream __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
