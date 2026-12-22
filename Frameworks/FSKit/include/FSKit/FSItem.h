#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <FSKit/FSKitDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) FSItemAttribute : NSInteger;
typedef enum FSItemAttribute FSItemAttribute API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos);

enum __attribute__((swift_name("FSItem.Attribute"))) FSItemAttribute : NSInteger {
    FSItemAttributeType = 1UL << 0,
    FSItemAttributeMode = 1UL << 1,
    FSItemAttributeLinkCount = 1UL << 2,
    FSItemAttributeUID __attribute__((swift_name("uid"))) = 1UL << 3,
    FSItemAttributeGID __attribute__((swift_name("gid"))) = 1UL << 4,
    FSItemAttributeFlags = 1UL << 5,
    FSItemAttributeSize = 1UL << 6,
    FSItemAttributeAllocSize = 1UL << 7,
    FSItemAttributeFileID = 1UL << 8,
    FSItemAttributeParentID = 1UL << 9,
    FSItemAttributeAccessTime = 1UL << 10,
    FSItemAttributeModifyTime = 1UL << 11,
    FSItemAttributeChangeTime = 1UL << 12,
    FSItemAttributeBirthTime = 1UL << 13,
    FSItemAttributeBackupTime = 1UL << 14,
    FSItemAttributeAddedTime = 1UL << 15,
    FSItemAttributeSupportsLimitedXAttrs = 1UL << 16,
    FSItemAttributeInhibitKernelOffloadedIO = 1UL << 17
};
enum __attribute__((enum_extensibility(open))) FSItemType : NSInteger;
typedef enum FSItemType FSItemType API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos);

enum __attribute__((swift_name("FSItem.ItemType"))) FSItemType : NSInteger {
    FSItemTypeUnknown = 0,
    FSItemTypeFile,
    FSItemTypeDirectory,
    FSItemTypeSymlink,
    FSItemTypeFIFO __attribute__((swift_name("fifo"))),
    FSItemTypeCharDevice,
    FSItemTypeBlockDevice,
    FSItemTypeSocket
};
enum __attribute__((enum_extensibility(open))) FSItemID : UInt64;
typedef enum FSItemID FSItemID API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos);

enum __attribute__((swift_name("FSItem.Identifier"))) FSItemID : UInt64 {
    FSItemIDInvalid = 0,
    FSItemIDParentOfRoot = 1,
    FSItemIDRootDirectory = 2
};

API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSItem : NSObject
- (BOOL)tryReclaimWithBlock:(nonnull void (^)(void))reclaimBlock API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos);
@end

API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos) __attribute__((swift_name("FSItem.Attributes")))
@interface FSItemAttributes : NSObject <NSSecureCoding>
- (void)invalidateAllProperties;
@property (nonatomic) uint32_t uid;
@property (nonatomic) uint32_t gid;
@property (nonatomic) uint32_t mode;
@property (nonatomic) FSItemType type;
@property (nonatomic) uint32_t linkCount;
@property (nonatomic) uint32_t flags;
@property (nonatomic) uint64_t size;
@property (nonatomic) uint64_t allocSize;
@property (nonatomic) FSItemID fileID;
@property (nonatomic) FSItemID parentID;
@property (nonatomic) BOOL supportsLimitedXAttrs;
@property (nonatomic) BOOL inhibitKernelOffloadedIO;
@property (nonatomic) struct timespec modifyTime;
@property (nonatomic) struct timespec addedTime;
@property (nonatomic) struct timespec changeTime;
@property (nonatomic) struct timespec accessTime;
@property (nonatomic) struct timespec birthTime;
@property (nonatomic) struct timespec backupTime;
- (BOOL)isValid:(FSItemAttribute)attribute;
@end

API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos) __attribute__((swift_name("FSItem.SetAttributesRequest")))
@interface FSItemSetAttributesRequest : FSItemAttributes
@property (nonatomic) FSItemAttribute consumedAttributes;
- (BOOL)wasAttributeConsumed:(FSItemAttribute)attribute;
@end

API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos) __attribute__((swift_name("FSItem.GetAttributesRequest")))
@interface FSItemGetAttributesRequest : NSObject <NSSecureCoding>
@property (nonatomic) FSItemAttribute wantedAttributes;
- (BOOL)isAttributeWanted:(FSItemAttribute)attribute;
@end

#ifdef __cplusplus
}
#endif
