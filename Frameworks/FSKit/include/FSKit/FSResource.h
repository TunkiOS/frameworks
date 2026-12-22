#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <FSKit/FSContainer.h>
#import <FSKit/FSKitDefines.h>
#import <FSKit/FSKitTypes.h>
#import <FSKit/FSTask.h>
#import <FSKit/FSTaskOptions.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) FSMatchResult : NSInteger;
typedef enum FSMatchResult FSMatchResult API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos);

enum FSMatchResult : NSInteger {
    FSMatchResultNotRecognized = 0,
    FSMatchResultRecognized,
    FSMatchResultUsableButLimited,
    FSMatchResultUsable
};

API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSResource : NSObject <NSSecureCoding>
@property (readonly, getter=isRevoked, nonatomic) BOOL revoked;
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)makeProxy;
- (void)revoke;
@end

@interface FSMetadataRange : NSObject
@property (readonly) off_t startOffset;
@property (readonly) uint64_t segmentLength;
@property (readonly) uint64_t segmentCount;
- (nonnull instancetype)initWithOffset:(off_t)startOffset segmentLength:(uint64_t)segmentLength segmentCount:(uint64_t)segmentCount;
+ (nonnull instancetype)rangeWithOffset:(off_t)startOffset segmentLength:(uint64_t)segmentLength segmentCount:(uint64_t)segmentCount;
- (nonnull instancetype)init __attribute__((unavailable));
@end

API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSBlockDeviceResource : FSResource
@property (readonly, copy) NSString * _Nonnull BSDName;
@property (readonly, getter=isWritable) BOOL writable;
@property (readonly) uint64_t blockSize;
@property (readonly) uint64_t blockCount;
@property (readonly) uint64_t physicalBlockSize;
- (nonnull instancetype)init __attribute__((unavailable));
- (void)readInto:(nonnull void *)buffer startingAt:(off_t)offset length:(size_t)length completionHandler:(nonnull void (^)(size_t, NSError * _Nullable))completionHandler API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos) __attribute__((swift_private));
- (size_t)readInto:(nonnull void *)buffer startingAt:(off_t)offset length:(size_t)length error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos) __attribute__((swift_private));
- (void)writeFrom:(nonnull void *)buffer startingAt:(off_t)offset length:(size_t)length completionHandler:(nonnull void (^)(size_t, NSError * _Nullable))completionHandler API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos) __attribute__((swift_private));
- (size_t)writeFrom:(nonnull void *)buffer startingAt:(off_t)offset length:(size_t)length error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos) __attribute__((swift_private));
- (BOOL)metadataReadInto:(nonnull void *)buffer startingAt:(off_t)offset length:(size_t)length error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos) __attribute__((swift_private));
- (BOOL)metadataWriteFrom:(nonnull void *)buffer startingAt:(off_t)offset length:(size_t)length error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos) __attribute__((swift_private));
- (BOOL)delayedMetadataWriteFrom:(nonnull void *)buffer startingAt:(off_t)offset length:(size_t)length error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos) __attribute__((swift_private));
- (BOOL)metadataFlushWithError:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos);
- (BOOL)asynchronousMetadataFlushWithError:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos);
- (BOOL)metadataClear:(nonnull NSArray<FSMetadataRange *> *)rangesToClear withDelayedWrites:(BOOL)withDelayedWrites error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos);
- (BOOL)metadataPurge:(nonnull NSArray<FSMetadataRange *> *)rangesToPurge error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos);
@end

API_AVAILABLE(macos(26.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSGenericURLResource : FSResource
@property (readonly, copy) NSURL * _Nonnull url;
- (nonnull instancetype)initWithURL:(nonnull NSURL *)url;
- (nonnull instancetype)init __attribute__((unavailable));
@end

API_AVAILABLE(macos(26.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSPathURLResource : FSResource
@property (readonly, copy) NSURL * _Nonnull url;
- (nonnull instancetype)initWithURL:(nonnull NSURL *)URL writable:(BOOL)writable;
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, getter=isWritable) BOOL writable;
@end

API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@protocol FSManageableResourceMaintenanceOperations <NSObject>
- (NSProgress * _Nullable)startCheckWithTask:(nonnull FSTask *)task options:(nonnull FSTaskOptions *)options error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos) __attribute__((swift_name("startCheck(task:options:)")));
- (NSProgress * _Nullable)startFormatWithTask:(nonnull FSTask *)task options:(nonnull FSTaskOptions *)options error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos) __attribute__((swift_name("startFormat(task:options:)")));
@end

API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSProbeResult : NSObject <NSSecureCoding>
@property (readonly) FSMatchResult result;
@property (readonly, copy, nullable) NSString *name;
@property (readonly, nullable) FSContainerIdentifier *containerID;
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, class) FSProbeResult * _Nonnull notRecognizedProbeResult;
+ (nonnull instancetype)recognizedProbeResultWithName:(nonnull NSString *)name containerID:(nonnull FSContainerIdentifier *)containerID __attribute__((swift_name("recognized(name:containerID:)")));
@property (readonly, class) FSProbeResult * _Nonnull usableButLimitedProbeResult;
+ (nonnull instancetype)usableButLimitedProbeResultWithName:(nonnull NSString *)name containerID:(nonnull FSContainerIdentifier *)containerID __attribute__((swift_name("usableButLimited(name:containerID:)")));
+ (nonnull instancetype)usableProbeResultWithName:(nonnull NSString *)name containerID:(nonnull FSContainerIdentifier *)containerID __attribute__((swift_name("usable(name:containerID:)")));
@end

#ifdef __cplusplus
}
#endif
