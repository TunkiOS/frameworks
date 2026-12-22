#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <DiscRecording/DRCoreTrack.h>
#import <DiscRecording/DRDevice.h>
#import <stdint.h>
#import <AvailabilityMacros.h>

@class DRMSF;
@class DRBurn;

@interface DRTrack : NSObject {
@private
    void *_ref;
}
- (id)initWithProducer:(id)producer;
- (NSDictionary *)properties;
- (void)setProperties:(NSDictionary *)properties;
- (float)testProductionSpeedForInterval:(NSTimeInterval)interval;
- (float)testProductionSpeedForLength:(uint32_t)length;
- (uint64_t)estimateLength;
@end

@interface DRTrack(PropertyConvenience)
- (DRMSF *)length;
- (DRMSF *)preGap;
- (void)setPreGap:(DRMSF *)preGap;
@end

@protocol DRTrackDataProduction
- (uint64_t)estimateLengthOfTrack:(DRTrack *)track;
- (BOOL)prepareTrack:(DRTrack *)track forBurn:(DRBurn *)burn toMedia:(NSDictionary *)mediaInfo;
- (void)cleanupTrackAfterBurn:(DRTrack *)track;
- (uint32_t)producePreGapForTrack:(DRTrack *)track intoBuffer:(char *)buffer length:(uint32_t)bufferLength atAddress:(uint64_t)address blockSize:(uint32_t)blockSize ioFlags:(uint32_t *)flags;
- (uint32_t)produceDataForTrack:(DRTrack *)track intoBuffer:(char *)buffer length:(uint32_t)bufferLength atAddress:(uint64_t)address blockSize:(uint32_t)blockSize ioFlags:(uint32_t *)flags;
- (BOOL)prepareTrackForVerification:(DRTrack *)track;
- (BOOL)verifyPreGapForTrack:(DRTrack *)track inBuffer:(const char *)buffer length:(uint32_t)bufferLength atAddress:(uint64_t)address blockSize:(uint32_t)blockSize ioFlags:(uint32_t *)flags;
- (BOOL)verifyDataForTrack:(DRTrack *)track inBuffer:(const char *)buffer length:(uint32_t)bufferLength atAddress:(uint64_t)address blockSize:(uint32_t)blockSize ioFlags:(uint32_t *)flags;
- (BOOL)cleanupTrackAfterVerification:(DRTrack *)track;
@end

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const DRTrackLengthKey API_AVAILABLE(macos(10.2));
extern NSString *const DRBlockSizeKey API_AVAILABLE(macos(10.2));
extern NSString *const DRBlockTypeKey API_AVAILABLE(macos(10.2));
extern NSString *const DRDataFormKey API_AVAILABLE(macos(10.2));
extern NSString *const DRSessionFormatKey API_AVAILABLE(macos(10.2));
extern NSString *const DRTrackModeKey API_AVAILABLE(macos(10.2));
extern NSString *const DRVerificationTypeKey API_AVAILABLE(macos(10.2));
extern NSString *const DRMaxBurnSpeedKey API_AVAILABLE(macos(10.2));
extern NSString *const DRPreGapLengthKey API_AVAILABLE(macos(10.2));
extern NSString *const DRPreGapIsRequiredKey API_AVAILABLE(macos(10.5));
extern NSString *const DRDVDTimestampKey API_AVAILABLE(macos(10.2));
extern NSString *const DRDVDCopyrightInfoKey API_AVAILABLE(macos(10.2));
extern NSString *const DRTrackISRCKey API_AVAILABLE(macos(10.3));
extern NSString *const DRIndexPointsKey API_AVAILABLE(macos(10.3));
extern NSString *const DRAudioPreEmphasisKey API_AVAILABLE(macos(10.3));
extern NSString *const DRAudioFourChannelKey API_AVAILABLE(macos(10.3));
extern NSString *const DRSerialCopyManagementStateKey API_AVAILABLE(macos(10.3));
extern NSString *const DRVerificationTypeProduceAgain API_AVAILABLE(macos(10.2));
extern NSString *const DRVerificationTypeReceiveData API_AVAILABLE(macos(10.2));
extern NSString *const DRVerificationTypeChecksum API_AVAILABLE(macos(10.4));
extern NSString *const DRVerificationTypeNone API_AVAILABLE(macos(10.2));
extern NSString *const DRSCMSCopyrightFree API_AVAILABLE(macos(10.3));
extern NSString *const DRSCMSCopyrightProtectedOriginal API_AVAILABLE(macos(10.3));
extern NSString *const DRSCMSCopyrightProtectedCopy API_AVAILABLE(macos(10.3));
extern NSString *const DRNextWritableAddressKey API_AVAILABLE(macos(10.3));
extern NSString *const DRTrackStartAddressKey API_AVAILABLE(macos(10.3));
extern NSString *const DRFreeBlocksKey API_AVAILABLE(macos(10.3));
extern NSString *const DRTrackNumberKey API_AVAILABLE(macos(10.3));
extern NSString *const DRSessionNumberKey API_AVAILABLE(macos(10.3));
extern NSString *const DRTrackTypeKey API_AVAILABLE(macos(10.3));
extern NSString *const DRTrackIsEmptyKey API_AVAILABLE(macos(10.3));
extern NSString *const DRTrackPacketTypeKey API_AVAILABLE(macos(10.3));
extern NSString *const DRTrackPacketSizeKey API_AVAILABLE(macos(10.3));
extern NSString *const DRTrackTypeInvisible API_AVAILABLE(macos(10.3));
extern NSString *const DRTrackTypeIncomplete API_AVAILABLE(macos(10.3));
extern NSString *const DRTrackTypeReserved API_AVAILABLE(macos(10.3));
extern NSString *const DRTrackTypeClosed API_AVAILABLE(macos(10.3));
extern NSString *const DRTrackPacketTypeFixed API_AVAILABLE(macos(10.3));
extern NSString *const DRTrackPacketTypeVariable API_AVAILABLE(macos(10.3));
extern NSString *const DRISOLevel API_AVAILABLE(macos(10.2));
extern NSString *const DRVolumeSet API_AVAILABLE(macos(10.2));
extern NSString *const DRPublisher API_AVAILABLE(macos(10.2));
extern NSString *const DRDataPreparer API_AVAILABLE(macos(10.2));
extern NSString *const DRApplicationIdentifier API_AVAILABLE(macos(10.2));
extern NSString *const DRSystemIdentifier API_AVAILABLE(macos(10.2));
extern NSString *const DRCopyrightFile API_AVAILABLE(macos(10.2));
extern NSString *const DRAbstractFile API_AVAILABLE(macos(10.2));
extern NSString *const DRBibliographicFile API_AVAILABLE(macos(10.2));
extern NSString *const DRBlockSize API_AVAILABLE(macos(10.2));
extern NSString *const DRDefaultDate API_AVAILABLE(macos(10.2));
extern NSString *const DRVolumeCreationDate API_AVAILABLE(macos(10.2));
extern NSString *const DRVolumeModificationDate API_AVAILABLE(macos(10.2));
extern NSString *const DRVolumeCheckedDate API_AVAILABLE(macos(10.2));
extern NSString *const DRVolumeExpirationDate API_AVAILABLE(macos(10.2));
extern NSString *const DRVolumeEffectiveDate API_AVAILABLE(macos(10.2));
extern NSString *const DRISOMacExtensions API_AVAILABLE(macos(10.2));
extern NSString *const DRISORockRidgeExtensions API_AVAILABLE(macos(10.2));
extern NSString *const DRSuppressMacSpecificFiles API_AVAILABLE(macos(10.3));

enum {
    DRFlagSubchannelDataRequested = (1 << 1)
};
extern NSString *const DRSubchannelDataFormKey API_AVAILABLE(macos(10.5));
extern NSString *const DRSubchannelDataFormNone API_AVAILABLE(macos(10.5));
extern NSString *const DRSubchannelDataFormPack API_AVAILABLE(macos(10.5));
extern NSString *const DRSubchannelDataFormRaw API_AVAILABLE(macos(10.5));

#ifdef __cplusplus
}
#endif
