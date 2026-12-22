#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <FSKit/FSResource.h>
#import <FSKit/FSVolume.h>
#import <FSKit/FSVolumeHandlerResult.h>
#import <FSKit/FSContext.h>

typedef NSUInteger FSOperationID API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos) __attribute__((swift_wrapper(struct)));

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos) __attribute__((visibility("default"))) extern const FSOperationID FSOperationIDUnspecified;
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) FSBlockmapFlags : NSUInteger;
typedef enum FSBlockmapFlags FSBlockmapFlags API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos);

enum FSBlockmapFlags : NSUInteger {
    FSBlockmapFlagsRead = 256,
    FSBlockmapFlagsWrite = 512
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) FSCompleteIOFlags : NSUInteger;
typedef enum FSCompleteIOFlags FSCompleteIOFlags API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos);

enum FSCompleteIOFlags : NSUInteger {
    FSCompleteIOFlagsRead = FSBlockmapFlagsRead,
    FSCompleteIOFlagsWrite = FSBlockmapFlagsWrite,
    FSCompleteIOFlagsAsync = 1024
};
enum __attribute__((enum_extensibility(open))) FSExtentType : NSInteger;
typedef enum FSExtentType FSExtentType API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos);

enum FSExtentType : NSInteger {
    FSExtentTypeData = 0,
    FSExtentTypeZeroFill = 1,
    FSExtentTypeReadOnly API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos) = 2
};

API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSExtentPacker : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
- (BOOL)packExtentWithResource:(nonnull FSBlockDeviceResource *)resource type:(FSExtentType)type logicalOffset:(off_t)logicalOffset physicalOffset:(off_t)physicalOffset length:(size_t)length __attribute__((swift_name("packExtent(resource:type:logicalOffset:physicalOffset:length:)")));
@end

API_DEPRECATED("No longer supported.", macos(15.4, 27.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@protocol FSVolumeKernelOffloadedIOOperations <NSObject>
- (void)blockmapFile:(nonnull FSItem *)file offset:(off_t)offset length:(size_t)length flags:(FSBlockmapFlags)flags operationID:(FSOperationID)operationID packer:(nonnull FSExtentPacker *)packer replyHandler:(nonnull void (^)(NSError * _Nullable))reply;
- (void)completeIOForFile:(nonnull FSItem *)file offset:(off_t)offset length:(size_t)length status:(nonnull NSError *)status flags:(FSCompleteIOFlags)flags operationID:(FSOperationID)operationID replyHandler:(nonnull void (^)(NSError * _Nullable))reply __attribute__((swift_name("completeIO(for:offset:length:status:flags:operationID:replyHandler:)")));
- (void)createFileNamed:(nonnull FSFileName *)name inDirectory:(nonnull FSItem *)directory attributes:(nonnull FSItemSetAttributesRequest *)attributes packer:(nonnull FSExtentPacker *)packer replyHandler:(nonnull void (^)(FSItem * _Nullable __strong, FSFileName * _Nullable __strong, NSError * _Nullable))reply __attribute__((swift_name("createFile(name:in:attributes:packer:replyHandler:)")));
- (void)lookupItemNamed:(nonnull FSFileName *)name inDirectory:(nonnull FSItem *)directory packer:(nonnull FSExtentPacker *)packer replyHandler:(nonnull void (^)(FSItem * _Nullable __strong, FSFileName * _Nullable __strong, NSError * _Nullable))reply __attribute__((swift_name("lookupItem(name:in:packer:replyHandler:)")));
@optional
- (void)preallocateSpaceForFile:(nonnull FSItem *)file atOffset:(off_t)offset length:(size_t)length flags:(FSPreallocateFlags)flags packer:(nonnull FSExtentPacker *)packer replyHandler:(nonnull void (^)(size_t, NSError * _Nullable))reply __attribute__((swift_name("preallocateSpace(for:at:length:flags:packer:replyHandler:)")));
@end

API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@protocol FSVolumeKernelOffloadedIOHandler <NSObject>
- (void)blockmapFile:(nonnull FSItem *)file offset:(off_t)offset length:(size_t)length flags:(FSBlockmapFlags)flags operationID:(FSOperationID)operationID packer:(nonnull FSExtentPacker *)packer replyHandler:(nonnull void (^)(FSBlockmapResult * _Nullable __strong, NSError * _Nullable))reply;
- (void)completeIOForFile:(nonnull FSItem *)file offset:(off_t)offset length:(size_t)length status:(nonnull NSError *)status flags:(FSCompleteIOFlags)flags operationID:(FSOperationID)operationID replyHandler:(nonnull void (^)(FSCompleteIOResult * _Nullable __strong, NSError * _Nullable))reply __attribute__((swift_name("completeIO(for:offset:length:status:flags:operationID:replyHandler:)")));
- (void)createFileNamed:(nonnull FSFileName *)name inDirectory:(nonnull FSItem *)directory attributes:(nonnull FSItemSetAttributesRequest *)newAttributes packer:(nonnull FSExtentPacker *)packer context:(nonnull FSContext *)context replyHandler:(nonnull void (^)(FSCreateFileKOIOResult * _Nullable __strong, NSError * _Nullable))reply __attribute__((swift_name("createFile(named:in:attributes:packer:context:replyHandler:)")));
- (void)lookupItemNamed:(nonnull FSFileName *)name inDirectory:(nonnull FSItem *)directory packer:(nonnull FSExtentPacker *)packer context:(nonnull FSContext *)context replyHandler:(nonnull void (^)(FSLookupItemKOIOResult * _Nullable __strong, NSError * _Nullable))reply __attribute__((swift_name("lookupItem(named:in:packer:context:replyHandler:)")));
@optional
- (void)preallocateSpaceForFile:(nonnull FSItem *)file atOffset:(off_t)offset length:(size_t)length flags:(FSPreallocateFlags)flags packer:(nonnull FSExtentPacker *)packer context:(nonnull FSContext *)context replyHandler:(nonnull void (^)(FSPreallocateKOIOResult * _Nullable __strong, NSError * _Nullable))reply __attribute__((swift_name("preallocateSpace(for:at:length:flags:packer:context:replyHandler:)")));
@end

#ifdef __cplusplus
}
#endif
