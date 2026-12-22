#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <FSKit/FSKitDefines.h>
#import <FSKit/FSItem.h>
#import <FSKit/FSFileName.h>
#import <FSKit/FSFreeSpace.h>

typedef uint64_t FSDirectoryVerifier;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) FSKernelCacheCoherencyType : NSInteger;
typedef enum FSKernelCacheCoherencyType FSKernelCacheCoherencyType;
enum FSKernelCacheCoherencyType : NSInteger;

API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSVolumeHandlerResult : NSObject
@property (readonly, nonatomic, strong, class) FSItemGetAttributesRequest * _Nonnull requestedAttributes;
@end

API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSActivateResult : FSVolumeHandlerResult
- (instancetype _Nullable)initWithRootItem:(nonnull FSItem *)rootItem __attribute__((objc_designated_initializer)) __attribute__((swift_name("init(rootItem:)")));
- (nonnull instancetype)init __attribute__((unavailable));
@end

API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSLookupItemResult : FSVolumeHandlerResult
- (instancetype _Nullable)initWithFoundItem:(nonnull FSItem *)foundItem itemName:(nonnull FSFileName *)itemName itemAttributes:(nonnull FSItemAttributes *)itemAttributes __attribute__((objc_designated_initializer)) __attribute__((swift_name("init(foundItem:itemName:itemAttributes:)")));
- (nonnull instancetype)init __attribute__((unavailable));
@end

API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSCreateItemResult : FSVolumeHandlerResult
- (instancetype _Nullable)initWithNewItem:(nonnull FSItem *)newItem newItemName:(nonnull FSFileName *)newItemName newItemAttributes:(nonnull FSItemAttributes *)newItemAttributes directoryAttributes:(nonnull FSItemAttributes *)directoryAttributes freeSpace:(FSFreeSpace * _Nullable)freeSpace __attribute__((objc_designated_initializer)) __attribute__((swift_name("init(newItem:newItemName:newItemAttributes:directoryAttributes:freeSpace:)")));
- (nonnull instancetype)init __attribute__((unavailable));
@end

API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSCreateSymlinkResult : FSCreateItemResult
@end

API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSCreateLinkResult : FSVolumeHandlerResult
- (instancetype _Nullable)initWithLinkName:(nonnull FSFileName *)linkName linkAttributes:(nonnull FSItemAttributes *)linkAttributes directoryAttributes:(nonnull FSItemAttributes *)directoryAttributes freeSpace:(FSFreeSpace * _Nullable)freeSpace __attribute__((objc_designated_initializer)) __attribute__((swift_name("init(linkName:linkAttributes:directoryAttributes:freeSpace:)")));
- (nonnull instancetype)init __attribute__((unavailable));
@end

API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSRenameItemResult : FSVolumeHandlerResult
- (instancetype _Nullable)initWithNewName:(nonnull FSFileName *)newName renamedItemAttributes:(nonnull FSItemAttributes *)renamedItemAttributes sourceDirectoryAttributes:(nonnull FSItemAttributes *)sourceDirectoryAttributes destinationDirectoryAttributes:(nonnull FSItemAttributes *)destinationDirectoryAttributes overItemAttributes:(FSItemAttributes * _Nullable)overItemAttributes freeSpace:(FSFreeSpace * _Nullable)freeSpace __attribute__((objc_designated_initializer)) __attribute__((swift_name("init(newName:renamedItemAttributes:sourceDirectoryAttributes:destinationDirectoryAttributes:overItemAttributes:freeSpace:)")));
- (nonnull instancetype)init __attribute__((unavailable));
@end

API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSRemoveItemResult : FSVolumeHandlerResult
- (instancetype _Nullable)initWithItemAttributes:(nonnull FSItemAttributes *)itemAttributes directoryAttributes:(nonnull FSItemAttributes *)directoryAttributes freeSpace:(FSFreeSpace * _Nullable)freeSpace __attribute__((objc_designated_initializer)) __attribute__((swift_name("init(itemAttributes:directoryAttributes:freeSpace:)")));
- (nonnull instancetype)init __attribute__((unavailable));
@end

API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSGetAttributesResult : FSVolumeHandlerResult
- (instancetype _Nullable)initWithAttributes:(nonnull FSItemAttributes *)attributes __attribute__((objc_designated_initializer)) __attribute__((swift_name("init(attributes:)")));
- (nonnull instancetype)init __attribute__((unavailable));
@end

API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSSetAttributesResult : FSVolumeHandlerResult
- (instancetype _Nullable)initWithAttributes:(nonnull FSItemAttributes *)attributes freeSpace:(FSFreeSpace * _Nullable)freeSpace __attribute__((objc_designated_initializer)) __attribute__((swift_name("init(attributes:freeSpace:)")));
- (nonnull instancetype)init __attribute__((unavailable));
@end

API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSEnumerateDirectoryResult : FSVolumeHandlerResult
- (instancetype _Nullable)initWithVerifier:(FSDirectoryVerifier)currentVerifier __attribute__((objc_designated_initializer)) __attribute__((swift_name("init(verifier:)")));
- (nonnull instancetype)init __attribute__((unavailable));
@end

API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSReadSymlinkResult : FSVolumeHandlerResult
- (instancetype _Nullable)initWithContents:(nonnull FSFileName *)contents symlinkAttributes:(nonnull FSItemAttributes *)attributes __attribute__((objc_designated_initializer)) __attribute__((swift_name("init(contents:symlinkAttributes:)")));
- (nonnull instancetype)init __attribute__((unavailable));
@end

API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSGetXattrResult : FSVolumeHandlerResult
- (instancetype _Nullable)initWithXattrValue:(nonnull NSData *)value __attribute__((objc_designated_initializer)) __attribute__((swift_name("init(xattrValue:)")));
- (nonnull instancetype)init __attribute__((unavailable));
@end

API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSSetXattrResult : FSVolumeHandlerResult
- (instancetype _Nullable)initWithFreeSpace:(FSFreeSpace * _Nullable)freeSpace __attribute__((objc_designated_initializer)) __attribute__((swift_name("init(freeSpace:)")));
- (nonnull instancetype)init __attribute__((unavailable));
@end

API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSListXattrsResult : FSVolumeHandlerResult
- (instancetype _Nullable)initWithXattrNames:(nonnull NSArray<FSFileName *> *)xattrNames __attribute__((objc_designated_initializer)) __attribute__((swift_name("init(xattrNames:)")));
- (nonnull instancetype)init __attribute__((unavailable));
@end

API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSReadFileResult : FSVolumeHandlerResult
- (instancetype _Nullable)initWithBytesRead:(size_t)actuallyRead itemAttributes:(nonnull FSItemAttributes *)attributes __attribute__((objc_designated_initializer)) __attribute__((swift_name("init(bytesRead:itemAttributes:)")));
- (nonnull instancetype)init __attribute__((unavailable));
@end

API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSWriteFileResult : FSVolumeHandlerResult
- (instancetype _Nullable)initWithBytesWritten:(size_t)actuallyWritten itemAttributes:(nonnull FSItemAttributes *)attributes freeSpace:(FSFreeSpace * _Nullable)freeSpace __attribute__((objc_designated_initializer)) __attribute__((swift_name("init(bytesWritten:itemAttributes:freeSpace:)")));
- (nonnull instancetype)init __attribute__((unavailable));
@end

API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSCheckAccessResult : FSVolumeHandlerResult
- (instancetype _Nullable)initWithAccessAllowed:(BOOL)accessAllowed __attribute__((objc_designated_initializer)) __attribute__((swift_name("init(accessAllowed:)")));
- (nonnull instancetype)init __attribute__((unavailable));
@end

API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSVolumeRenameResult : FSVolumeHandlerResult
- (instancetype _Nullable)initWithNewName:(nonnull FSFileName *)newName __attribute__((objc_designated_initializer)) __attribute__((swift_name("init(newName:)")));
- (nonnull instancetype)init __attribute__((unavailable));
@end

API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSPreallocateResult : FSVolumeHandlerResult
- (instancetype _Nullable)initWithBytesAllocated:(size_t)bytesAllocated itemAttributes:(nonnull FSItemAttributes *)attributes freeSpace:(FSFreeSpace * _Nullable)freeSpace __attribute__((objc_designated_initializer)) __attribute__((swift_name("init(bytesAllocated:itemAttributes:freeSpace:)")));
- (nonnull instancetype)init __attribute__((unavailable));
@end

API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSDeactivateItemResult : FSVolumeHandlerResult
- (instancetype _Nullable)initWithFreeSpace:(FSFreeSpace * _Nullable)freeSpace __attribute__((objc_designated_initializer)) __attribute__((swift_name("init(freeSpace:)")));
- (nonnull instancetype)init __attribute__((unavailable));
@end

API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSSeekRegionResult : FSVolumeHandlerResult
- (nonnull instancetype)initWithReturnedOffset:(off_t)returnedOffset __attribute__((objc_designated_initializer)) __attribute__((swift_name("init(returnedOffset:)")));
- (nonnull instancetype)init __attribute__((unavailable));
@end

API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSBlockmapResult : FSVolumeHandlerResult
- (instancetype _Nullable)initWithFreeSpace:(FSFreeSpace * _Nullable)freeSpace __attribute__((objc_designated_initializer)) __attribute__((swift_name("init(freeSpace:)")));
- (nonnull instancetype)init __attribute__((unavailable));
@end

API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSCompleteIOResult : FSVolumeHandlerResult
- (instancetype _Nullable)initWithAttributes:(nonnull FSItemAttributes *)attributes __attribute__((objc_designated_initializer)) __attribute__((swift_name("init(itemAttributes:)")));
- (nonnull instancetype)init __attribute__((unavailable));
@end

API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSCreateFileKOIOResult : FSCreateItemResult
@end

API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSLookupItemKOIOResult : FSLookupItemResult
@end

API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSPreallocateKOIOResult : FSPreallocateResult
@end

API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSOpenItemResult : FSVolumeHandlerResult
- (nonnull instancetype)initWithGrantedCoherency:(FSKernelCacheCoherencyType)grantedCoherency __attribute__((objc_designated_initializer)) __attribute__((swift_name("init(grantedCoherency:)")));
- (nonnull instancetype)init __attribute__((unavailable));
@end

API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSUpgradeItemResult : FSVolumeHandlerResult
- (nonnull instancetype)initWithGrantedCoherency:(FSKernelCacheCoherencyType)grantedCoherency __attribute__((objc_designated_initializer)) __attribute__((swift_name("init(grantedCoherency:)")));
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
