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

enum API_AVAILABLE(macos(13.0), ios(16.0)) CATapMuteBehavior : NSInteger {
    CATapUnmuted = 0,
    CATapMuted = 1,
    CATapMutedWhenTapped = 2
};

API_AVAILABLE(macos(12.0), ios(15.0))
@interface CATapDescription : NSObject
- (nonnull instancetype)init;
- (nonnull instancetype)initStereoMixdownOfProcesses:(nonnull NSArray<NSNumber *> *)processesObjectIDsToIncludeInTap __attribute__((swift_private));
- (nonnull instancetype)initStereoGlobalTapButExcludeProcesses:(nonnull NSArray<NSNumber *> *)processesObjectIDsToExcludeFromTap __attribute__((swift_private));
- (nonnull instancetype)initMonoMixdownOfProcesses:(nonnull NSArray<NSNumber *> *)processesObjectIDsToIncludeInTap __attribute__((swift_private));
- (nonnull instancetype)initMonoGlobalTapButExcludeProcesses:(nonnull NSArray<NSNumber *> *)processesObjectIDsToExcludeFromTap __attribute__((swift_private));
- (nonnull instancetype)initWithProcesses:(nonnull NSArray<NSNumber *> *)processesObjectIDsToIncludeInTap andDeviceUID:(nonnull NSString *)deviceUID withStream:(NSInteger)stream __attribute__((swift_private));
- (nonnull instancetype)initExcludingProcesses:(nonnull NSArray<NSNumber *> *)processesObjectIDsToExcludeFromTap andDeviceUID:(nonnull NSString *)deviceUID withStream:(NSInteger)stream __attribute__((swift_private));
@property (copy, atomic) NSString * _Nonnull name;
@property (copy, atomic) NSUUID * _Nonnull UUID;
@property (readwrite, copy, atomic) NSArray<NSNumber *> *processes __attribute__((swift_private));
@property (readwrite, copy, atomic) NSArray<NSString *> *bundleIDs API_AVAILABLE(macos(26.0));
@property (getter=isMono, readwrite, atomic) BOOL mono;
@property (getter=isExclusive, readwrite, atomic) BOOL exclusive;
@property (getter=isMixdown, readwrite, atomic) BOOL mixdown;
@property (getter=isPrivate, readwrite, setter=setPrivate:, atomic) BOOL privateTap;
@property (getter=isProcessRestoreEnabled, readwrite, atomic) BOOL processRestoreEnabled API_AVAILABLE(macos(26.0));
@property (getter=isMuted, readwrite, atomic) CATapMuteBehavior muteBehavior;
@property (copy, atomic, nullable) NSString *deviceUID;
@property (copy, atomic, nullable) NSNumber *stream __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
