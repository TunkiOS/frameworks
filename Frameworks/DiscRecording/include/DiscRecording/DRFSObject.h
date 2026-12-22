#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <AvailabilityMacros.h>

@class DRFolder;
typedef UInt32 DRFilesystemInclusionMask;

#ifdef __cplusplus
extern "C" {
#endif

enum {
    DRFilesystemInclusionMaskISO9660 = (1 << 0),
    DRFilesystemInclusionMaskJoliet = (1 << 1),
    DRFilesystemInclusionMaskUDF = (1 << 2),
    DRFilesystemInclusionMaskHFSPlus = (1 << 3)
};

@interface DRFSObject : NSObject {
@private
    void *_ref;
}
- (BOOL)isVirtual;
- (NSString *)sourcePath;
- (DRFolder *)parent;
- (NSString *)baseName;
- (void)setBaseName:(NSString *)baseName;
- (NSString *)specificNameForFilesystem:(NSString *)filesystem;
- (NSDictionary *)specificNames;
- (void)setSpecificName:(NSString *)name forFilesystem:(NSString *)filesystem;
- (void)setSpecificNames:(NSDictionary *)specificNames;
- (NSString *)mangledNameForFilesystem:(NSString *)filesystem;
- (NSDictionary *)mangledNames;
- (id)propertyForKey:(NSString *)key inFilesystem:(NSString *)filesystem mergeWithOtherFilesystems:(BOOL)merge;
- (NSDictionary *)propertiesForFilesystem:(NSString *)filesystem mergeWithOtherFilesystems:(BOOL)merge;
- (void)setProperty:(id)property forKey:(NSString *)key inFilesystem:(NSString *)filesystem;
- (void)setProperties:(NSDictionary *)properties inFilesystem:(NSString *)filesystem;
- (DRFilesystemInclusionMask)explicitFilesystemMask;
- (void)setExplicitFilesystemMask:(DRFilesystemInclusionMask)mask;
- (DRFilesystemInclusionMask)effectiveFilesystemMask;
@end

extern NSString *const DRAllFilesystems API_AVAILABLE(macos(10.2));
extern NSString *const DRISO9660 API_AVAILABLE(macos(10.2));
extern NSString *const DRISO9660LevelOne API_AVAILABLE(macos(10.2));
extern NSString *const DRISO9660LevelTwo API_AVAILABLE(macos(10.2));
extern NSString *const DRJoliet API_AVAILABLE(macos(10.2));
extern NSString *const DRHFSPlus API_AVAILABLE(macos(10.2));
extern NSString *const DRUDF API_AVAILABLE(macos(10.4));
extern NSString *const DRISO9660VersionNumber API_AVAILABLE(macos(10.2));
extern NSString *const DRInvisible API_AVAILABLE(macos(10.2));
extern NSString *const DRCreationDate API_AVAILABLE(macos(10.2));
extern NSString *const DRContentModificationDate API_AVAILABLE(macos(10.2));
extern NSString *const DRAttributeModificationDate API_AVAILABLE(macos(10.2));
extern NSString *const DRAccessDate API_AVAILABLE(macos(10.2));
extern NSString *const DRBackupDate API_AVAILABLE(macos(10.2));
extern NSString *const DREffectiveDate API_AVAILABLE(macos(10.2));
extern NSString *const DRExpirationDate API_AVAILABLE(macos(10.2));
extern NSString *const DRRecordingDate API_AVAILABLE(macos(10.2));
extern NSString *const DRPosixFileMode API_AVAILABLE(macos(10.2));
extern NSString *const DRPosixUID API_AVAILABLE(macos(10.2));
extern NSString *const DRPosixGID API_AVAILABLE(macos(10.2));
extern NSString *const DRHFSPlusTextEncodingHint API_AVAILABLE(macos(10.2));
extern NSString *const DRHFSPlusCatalogNodeID API_AVAILABLE(macos(10.2));
extern NSString *const DRMacFileType API_AVAILABLE(macos(10.2));
extern NSString *const DRMacFileCreator API_AVAILABLE(macos(10.2));
extern NSString *const DRMacWindowBounds API_AVAILABLE(macos(10.2));
extern NSString *const DRMacIconLocation API_AVAILABLE(macos(10.2));
extern NSString *const DRMacScrollPosition API_AVAILABLE(macos(10.2));
extern NSString *const DRMacWindowView API_AVAILABLE(macos(10.2));
extern NSString *const DRMacFinderFlags API_AVAILABLE(macos(10.2));
extern NSString *const DRMacExtendedFinderFlags API_AVAILABLE(macos(10.2));
extern NSString *const DRMacFinderHideExtension API_AVAILABLE(macos(10.5));
extern NSString *const DRUDFWriteVersion API_AVAILABLE(macos(10.4));
extern NSString *const DRUDFVersion102 API_AVAILABLE(macos(10.4));
extern NSString *const DRUDFVersion150 API_AVAILABLE(macos(10.4));
extern NSString *const DRUDFPrimaryVolumeDescriptorNumber API_AVAILABLE(macos(10.4));
extern NSString *const DRUDFVolumeSequenceNumber API_AVAILABLE(macos(10.4));
extern NSString *const DRUDFMaxVolumeSequenceNumber API_AVAILABLE(macos(10.4));
extern NSString *const DRUDFInterchangeLevel API_AVAILABLE(macos(10.4));
extern NSString *const DRUDFMaxInterchangeLevel API_AVAILABLE(macos(10.4));
extern NSString *const DRUDFApplicationIdentifierSuffix API_AVAILABLE(macos(10.4));
extern NSString *const DRUDFVolumeSetIdentifier API_AVAILABLE(macos(10.4));
extern NSString *const DRUDFVolumeSetTimestamp API_AVAILABLE(macos(10.4));
extern NSString *const DRUDFVolumeSetImplementationUse API_AVAILABLE(macos(10.4));
extern NSString *const DRUDFRealTimeFile API_AVAILABLE(macos(10.4));
extern NSString *const DRUDFExtendedFilePermissions API_AVAILABLE(macos(10.4));

#ifdef __cplusplus
}
#endif
