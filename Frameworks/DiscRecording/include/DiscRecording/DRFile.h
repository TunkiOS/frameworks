#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <DiscRecording/DRFSObject.h>
#import <AvailabilityMacros.h>

@interface DRFile : DRFSObject
+ (DRFile *)fileWithPath:(NSString *)path;
- (id)initWithPath:(NSString *)path;
@end

@interface DRFile(VirtualFiles)
+ (DRFile *)virtualFileWithName:(NSString *)name data:(NSData *)data;
+ (DRFile *)virtualFileWithName:(NSString *)name dataProducer:(id)producer;
- (id)initWithName:(NSString *)name data:(NSData *)data;
- (id)initWithName:(NSString *)name dataProducer:(id)producer;
@end

@interface DRFile(VirtualLinks)
+ (DRFile *)hardLinkPointingTo:(DRFile *)original inFilesystem:(NSString *)filesystem;
+ (DRFile *)symLinkPointingTo:(DRFSObject *)original inFilesystem:(NSString *)filesystem;
+ (DRFile *)finderAliasPointingTo:(DRFSObject *)original inFilesystem:(NSString *)filesystem;
- (id)initWithLinkType:(NSString *)linkType pointingTo:(DRFSObject *)original inFilesystem:(NSString *)filesystem;
@end

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const DRLinkTypeHardLink API_AVAILABLE(macos(10.2));
extern NSString *const DRLinkTypeSymbolicLink API_AVAILABLE(macos(10.2));
extern NSString *const DRLinkTypeFinderAlias API_AVAILABLE(macos(10.2));
typedef UInt32 DRFileFork;

enum {
    DRFileForkData = 0,
    DRFileForkResource = 1
};

@protocol DRFileDataProduction
- (uint64_t)calculateSizeOfFile:(DRFile *)file fork:(DRFileFork)fork estimating:(BOOL)estimate;
- (BOOL)prepareFileForBurn:(DRFile *)file;
- (uint32_t)produceFile:(DRFile *)file fork:(DRFileFork)fork intoBuffer:(char *)buffer length:(uint32_t)bufferLength atAddress:(uint64_t)address blockSize:(uint32_t)blockSize;
- (BOOL)prepareFileForVerification:(DRFile *)file;
- (void)cleanupFileAfterBurn:(DRFile *)file;
@end

#ifdef __cplusplus
}
#endif
