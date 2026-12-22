#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <DiscRecording/DRCoreDevice.h>
#import <DiscRecording/DRMSF.h>
#import <AvailabilityMacros.h>

@interface DRDevice : NSObject {
@private
    void *_ref;
}
+ (NSArray *)devices;
+ (DRDevice *)deviceForBSDName:(NSString *)bsdName;
+ (DRDevice *)deviceForIORegistryEntryPath:(NSString *)path;
- (BOOL)isValid;
- (NSDictionary *)info;
- (NSDictionary *)status;
- (BOOL)openTray;
- (BOOL)closeTray;
- (BOOL)ejectMedia;
- (BOOL)acquireExclusiveAccess;
- (void)releaseExclusiveAccess;
- (void)acquireMediaReservation;
- (void)releaseMediaReservation;
- (BOOL)isEqualToDevice:(DRDevice *)otherDevice;
@end

@interface DRDevice(InfoConvenience)
- (BOOL)writesCD;
- (BOOL)writesDVD;
- (NSString *)displayName;
- (NSString *)ioRegistryEntryPath;
@end

@interface DRDevice(StatusConvenience)
- (BOOL)mediaIsPresent;
- (BOOL)mediaIsTransitioning;
- (BOOL)mediaIsBusy;
- (NSString *)mediaType;
- (BOOL)mediaIsBlank;
- (BOOL)mediaIsAppendable;
- (BOOL)mediaIsOverwritable;
- (BOOL)mediaIsErasable;
- (BOOL)mediaIsReserved;
- (DRMSF *)mediaSpaceOverwritable;
- (DRMSF *)mediaSpaceUsed;
- (DRMSF *)mediaSpaceFree;
- (BOOL)trayIsOpen;
- (NSString *)bsdName;
@end

#ifdef __cplusplus
extern "C" {
#endif

extern const float DRDeviceBurnSpeedCD1x API_AVAILABLE(macos(10.2));
extern const float DRDeviceBurnSpeedDVD1x API_AVAILABLE(macos(10.2));
extern const float DRDeviceBurnSpeedBD1x API_AVAILABLE(macos(10.5));
extern const float DRDeviceBurnSpeedHDDVD1x API_AVAILABLE(macos(10.5));
extern const float DRDeviceBurnSpeedMax API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceAppearedNotification API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceDisappearedNotification API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceStatusChangedNotification API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceSupportLevelKey API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceIORegistryEntryPathKey API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceWriteCapabilitiesKey API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceVendorNameKey API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceProductNameKey API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceFirmwareRevisionKey API_AVAILABLE(macos(10.2));
extern NSString *const DRDevicePhysicalInterconnectKey API_AVAILABLE(macos(10.2));
extern NSString *const DRDevicePhysicalInterconnectLocationKey API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceLoadingMechanismCanEjectKey API_AVAILABLE(macos(10.3));
extern NSString *const DRDeviceLoadingMechanismCanInjectKey API_AVAILABLE(macos(10.3));
extern NSString *const DRDeviceLoadingMechanismCanOpenKey API_AVAILABLE(macos(10.3));
extern NSString *const DRDeviceWriteBufferSizeKey API_AVAILABLE(macos(10.3));
extern NSString *const DRDeviceSupportLevelNone API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceSupportLevelUnsupported API_AVAILABLE(macos(10.3));
extern NSString *const DRDeviceSupportLevelVendorSupported API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceSupportLevelAppleSupported API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceSupportLevelAppleShipping API_AVAILABLE(macos(10.2));
extern NSString *const DRDevicePhysicalInterconnectATAPI API_AVAILABLE(macos(10.2));
extern NSString *const DRDevicePhysicalInterconnectFibreChannel API_AVAILABLE(macos(10.3));
extern NSString *const DRDevicePhysicalInterconnectFireWire API_AVAILABLE(macos(10.2));
extern NSString *const DRDevicePhysicalInterconnectSCSI API_AVAILABLE(macos(10.2));
extern NSString *const DRDevicePhysicalInterconnectUSB API_AVAILABLE(macos(10.2));
extern NSString *const DRDevicePhysicalInterconnectLocationInternal API_AVAILABLE(macos(10.2));
extern NSString *const DRDevicePhysicalInterconnectLocationExternal API_AVAILABLE(macos(10.2));
extern NSString *const DRDevicePhysicalInterconnectLocationUnknown API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceCanWriteKey API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceCanWriteCDKey API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceCanWriteCDRKey API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceCanWriteCDRWKey API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceCanWriteDVDKey API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceCanWriteDVDRKey API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceCanWriteDVDRDualLayerKey API_AVAILABLE(macos(10.5));
extern NSString *const DRDeviceCanWriteDVDRWKey API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceCanWriteDVDRWDualLayerKey API_AVAILABLE(macos(10.5));
extern NSString *const DRDeviceCanWriteDVDRAMKey API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceCanWriteDVDPlusRKey API_AVAILABLE(macos(10.3));
extern NSString *const DRDeviceCanWriteDVDPlusRDoubleLayerKey API_AVAILABLE(macos(10.4));
extern NSString *const DRDeviceCanWriteDVDPlusRWKey API_AVAILABLE(macos(10.3));
extern NSString *const DRDeviceCanWriteDVDPlusRWDoubleLayerKey API_AVAILABLE(macos(10.5));
extern NSString *const DRDeviceCanWriteBDKey API_AVAILABLE(macos(10.5));
extern NSString *const DRDeviceCanWriteBDRKey API_AVAILABLE(macos(10.5));
extern NSString *const DRDeviceCanWriteBDREKey API_AVAILABLE(macos(10.5));
extern NSString *const DRDeviceCanWriteHDDVDKey API_AVAILABLE(macos(10.5));
extern NSString *const DRDeviceCanWriteHDDVDRKey API_AVAILABLE(macos(10.5));
extern NSString *const DRDeviceCanWriteHDDVDRDualLayerKey API_AVAILABLE(macos(10.5));
extern NSString *const DRDeviceCanWriteHDDVDRAMKey API_AVAILABLE(macos(10.5));
extern NSString *const DRDeviceCanWriteHDDVDRWKey API_AVAILABLE(macos(10.5));
extern NSString *const DRDeviceCanWriteHDDVDRWDualLayerKey API_AVAILABLE(macos(10.5));
extern NSString *const DRDeviceCanWriteCDTextKey API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceCanWriteIndexPointsKey API_AVAILABLE(macos(10.3));
extern NSString *const DRDeviceCanWriteISRCKey API_AVAILABLE(macos(10.3));
extern NSString *const DRDeviceCanWriteCDTAOKey API_AVAILABLE(macos(10.3));
extern NSString *const DRDeviceCanWriteCDSAOKey API_AVAILABLE(macos(10.3));
extern NSString *const DRDeviceCanWriteCDRawKey API_AVAILABLE(macos(10.3));
extern NSString *const DRDeviceCanWriteDVDDAOKey API_AVAILABLE(macos(10.3));
extern NSString *const DRDeviceCanTestWriteCDKey API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceCanTestWriteDVDKey API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceCanUnderrunProtectCDKey API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceCanUnderrunProtectDVDKey API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceIsBusyKey API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceIsTrayOpenKey API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceMaximumWriteSpeedKey API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceCurrentWriteSpeedKey API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceMediaStateKey API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceMediaInfoKey API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceBurnSpeedsKey API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceTrackRefsKey API_AVAILABLE(macos(10.3));
extern NSString *const DRDeviceTrackInfoKey API_AVAILABLE(macos(10.3));
extern NSString *const DRDeviceMediaStateMediaPresent API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceMediaStateInTransition API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceMediaStateNone API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceMediaBSDNameKey API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceMediaIsBlankKey API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceMediaIsAppendableKey API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceMediaIsOverwritableKey API_AVAILABLE(macos(10.3));
extern NSString *const DRDeviceMediaIsErasableKey API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceMediaIsReservedKey API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceMediaOverwritableSpaceKey API_AVAILABLE(macos(10.3));
extern NSString *const DRDeviceMediaFreeSpaceKey API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceMediaUsedSpaceKey API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceMediaBlocksOverwritableKey API_AVAILABLE(macos(10.3));
extern NSString *const DRDeviceMediaBlocksFreeKey API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceMediaBlocksUsedKey API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceMediaDoubleLayerL0DataZoneBlocksKey API_AVAILABLE(macos(10.4));
extern NSString *const DRDeviceMediaTrackCountKey API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceMediaSessionCountKey API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceMediaClassKey API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceMediaTypeKey API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceMediaClassCD API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceMediaClassDVD API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceMediaClassBD API_AVAILABLE(macos(10.5));
extern NSString *const DRDeviceMediaClassHDDVD API_AVAILABLE(macos(10.5));
extern NSString *const DRDeviceMediaClassUnknown API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceMediaTypeCDROM API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceMediaTypeCDR API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceMediaTypeCDRW API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceMediaTypeDVDROM API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceMediaTypeDVDRAM API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceMediaTypeDVDR API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceMediaTypeDVDRDualLayer API_AVAILABLE(macos(10.5));
extern NSString *const DRDeviceMediaTypeDVDRW API_AVAILABLE(macos(10.2));
extern NSString *const DRDeviceMediaTypeDVDRWDualLayer API_AVAILABLE(macos(10.5));
extern NSString *const DRDeviceMediaTypeDVDPlusR API_AVAILABLE(macos(10.3));
extern NSString *const DRDeviceMediaTypeDVDPlusRDoubleLayer API_AVAILABLE(macos(10.4));
extern NSString *const DRDeviceMediaTypeDVDPlusRW API_AVAILABLE(macos(10.3));
extern NSString *const DRDeviceMediaTypeDVDPlusRWDoubleLayer API_AVAILABLE(macos(10.5));
extern NSString *const DRDeviceMediaTypeBDR API_AVAILABLE(macos(10.5));
extern NSString *const DRDeviceMediaTypeBDRE API_AVAILABLE(macos(10.5));
extern NSString *const DRDeviceMediaTypeBDROM API_AVAILABLE(macos(10.5));
extern NSString *const DRDeviceMediaTypeHDDVDROM API_AVAILABLE(macos(10.5));
extern NSString *const DRDeviceMediaTypeHDDVDR API_AVAILABLE(macos(10.5));
extern NSString *const DRDeviceMediaTypeHDDVDRDualLayer API_AVAILABLE(macos(10.5));
extern NSString *const DRDeviceMediaTypeHDDVDRAM API_AVAILABLE(macos(10.5));
extern NSString *const DRDeviceMediaTypeHDDVDRW API_AVAILABLE(macos(10.5));
extern NSString *const DRDeviceMediaTypeHDDVDRWDualLayer API_AVAILABLE(macos(10.5));
extern NSString *const DRDeviceMediaTypeUnknown API_AVAILABLE(macos(10.2));

#ifdef __cplusplus
}
#endif
