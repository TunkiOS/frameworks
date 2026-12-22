#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <os/log.h>
#import <FSKit/FSKitDefines.h>
#import <FSKit/FSKitFunctions.h>
#import <FSKit/FSKitTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

extern double FSKitVersionNumber;
extern const unsigned char FSKitVersionString[];

#ifdef __cplusplus
}
#endif

#import <FSKit/FSClient.h>
#import <FSKit/FSContainer.h>
#import <FSKit/FSEntityIdentifier.h>
#import <FSKit/FSMutableFileDataBuffer.h>
#import <FSKit/FSFileName.h>
#import <FSKit/FSFreeSpace.h>
#import <FSKit/FSItem.h>
#import <FSKit/FSKitError.h>
#import <FSKit/FSModuleIdentity.h>
#import <FSKit/FSResource.h>
#import <FSKit/FSTask.h>
#import <FSKit/FSTaskOptions.h>
#import <FSKit/FSVolume.h>
#import <FSKit/FSVolumeDataCacheHandler.h>
#import <FSKit/FSVolumeExtent.h>
#import <FSKit/FSVolumeHandlerResult.h>
#import <FSKit/FSFileSystemBase.h>
#import <FSKit/FSFileSystem.h>
#import <FSKit/FSUnaryFileSystem.h>
