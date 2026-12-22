#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <FileProvider/NSFileProviderManager.h>
#import <FileProvider/NSFileProviderReplicatedExtension.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) NSFileProviderTestingOperationType : NSInteger;
typedef enum NSFileProviderTestingOperationType NSFileProviderTestingOperationType;

enum API_AVAILABLE(macos(11.3), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst) NSFileProviderTestingOperationType : NSInteger {
    NSFileProviderTestingOperationTypeIngestion = 0,
    NSFileProviderTestingOperationTypeLookup = 1,
    NSFileProviderTestingOperationTypeCreation = 2,
    NSFileProviderTestingOperationTypeModification = 3,
    NSFileProviderTestingOperationTypeDeletion = 4,
    NSFileProviderTestingOperationTypeContentFetch = 5,
    NSFileProviderTestingOperationTypeChildrenEnumeration = 6,
    NSFileProviderTestingOperationTypeCollisionResolution = 7
};
@protocol NSFileProviderTestingIngestion;
@protocol NSFileProviderTestingLookup;
@protocol NSFileProviderTestingCreation;
@protocol NSFileProviderTestingModification;
@protocol NSFileProviderTestingDeletion;
@protocol NSFileProviderTestingContentFetch;
@protocol NSFileProviderTestingChildrenEnumeration;
@protocol NSFileProviderTestingCollisionResolution;

API_AVAILABLE(ios(16.0), macos(11.3)) API_UNAVAILABLE(macCatalyst, tvos, watchos)
@protocol NSFileProviderTestingOperation <NSObject>
@property (readonly, nonatomic) NSFileProviderTestingOperationType type;
- (nullable id<NSFileProviderTestingIngestion>)asIngestion NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (nullable id<NSFileProviderTestingLookup>)asLookup NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (nullable id<NSFileProviderTestingCreation>)asCreation NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (nullable id<NSFileProviderTestingModification>)asModification NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (nullable id<NSFileProviderTestingDeletion>)asDeletion NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (nullable id<NSFileProviderTestingContentFetch>)asContentFetch NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (nullable id<NSFileProviderTestingChildrenEnumeration>)asChildrenEnumeration NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (nullable id<NSFileProviderTestingCollisionResolution>)asCollisionResolution NS_SWIFT_UNAVAILABLE("Not available in Swift.");
@end

@interface NSFileProviderManager(TestingModeInteractive)
- (nullable NSArray<id<NSFileProviderTestingOperation>> *)listAvailableTestingOperationsWithError:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(11.3), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst);
- (nullable NSDictionary<id<NSFileProviderTestingOperation>,NSError *> *)runTestingOperations:(nonnull NSArray<id<NSFileProviderTestingOperation>> *)operations error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(11.3), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst);
@end

enum __attribute__((enum_extensibility(open))) NSFileProviderTestingOperationSide : NSUInteger;
typedef enum NSFileProviderTestingOperationSide NSFileProviderTestingOperationSide;

enum API_AVAILABLE(macos(11.3), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst) NSFileProviderTestingOperationSide : NSUInteger {
    NSFileProviderTestingOperationSideDisk = 0,
    NSFileProviderTestingOperationSideFileProvider = 1
};

API_AVAILABLE(ios(16.0), macos(11.3)) API_UNAVAILABLE(macCatalyst, tvos, watchos)
@protocol NSFileProviderTestingIngestion <NSFileProviderTestingOperation>
@property (readonly, nonatomic) NSFileProviderTestingOperationSide side;
@property (readonly, nonatomic) NSFileProviderItemIdentifier _Nonnull itemIdentifier;
@property (readonly, nonatomic, nullable) NSFileProviderItem item;
@end

API_AVAILABLE(ios(16.0), macos(11.3)) API_UNAVAILABLE(macCatalyst, tvos, watchos)
@protocol NSFileProviderTestingLookup <NSFileProviderTestingOperation>
@property (readonly, nonatomic) NSFileProviderTestingOperationSide side;
@property (readonly, nonatomic) NSFileProviderItemIdentifier _Nonnull itemIdentifier;
@end

API_AVAILABLE(ios(16.0), macos(11.3)) API_UNAVAILABLE(macCatalyst, tvos, watchos)
@protocol NSFileProviderTestingCreation <NSFileProviderTestingOperation>
@property (readonly, nonatomic) NSFileProviderTestingOperationSide targetSide;
@property (readonly, nonatomic) NSFileProviderItem _Nonnull sourceItem;
@property (readonly, nonatomic, nullable) NSFileProviderDomainVersion *domainVersion;
@end

API_AVAILABLE(ios(16.0), macos(11.3)) API_UNAVAILABLE(macCatalyst, tvos, watchos)
@protocol NSFileProviderTestingModification <NSFileProviderTestingOperation>
@property (readonly, nonatomic) NSFileProviderTestingOperationSide targetSide;
@property (readonly, nonatomic) NSFileProviderItem _Nonnull sourceItem;
@property (readonly, nonatomic) NSFileProviderItemIdentifier _Nonnull targetItemIdentifier;
@property (readonly, nonatomic) NSFileProviderItemVersion * _Nonnull targetItemBaseVersion;
@property (readonly, nonatomic) NSFileProviderItemFields changedFields;
@property (readonly, nonatomic, nullable) NSFileProviderDomainVersion *domainVersion;
@end

API_AVAILABLE(ios(16.0), macos(11.3)) API_UNAVAILABLE(macCatalyst, tvos, watchos)
@protocol NSFileProviderTestingDeletion <NSFileProviderTestingOperation>
@property (readonly, nonatomic) NSFileProviderTestingOperationSide targetSide;
@property (readonly, nonatomic) NSFileProviderItemIdentifier _Nonnull sourceItemIdentifier;
@property (readonly, nonatomic) NSFileProviderItemIdentifier _Nonnull targetItemIdentifier;
@property (readonly, nonatomic) NSFileProviderItemVersion * _Nonnull targetItemBaseVersion;
@property (readonly, nonatomic, nullable) NSFileProviderDomainVersion *domainVersion;
@end

API_AVAILABLE(ios(16.0), macos(11.3)) API_UNAVAILABLE(macCatalyst, tvos, watchos)
@protocol NSFileProviderTestingContentFetch <NSFileProviderTestingOperation>
@property (readonly, nonatomic) NSFileProviderTestingOperationSide side;
@property (readonly, nonatomic) NSFileProviderItemIdentifier _Nonnull itemIdentifier;
@end

API_AVAILABLE(ios(16.0), macos(11.3)) API_UNAVAILABLE(macCatalyst, tvos, watchos)
@protocol NSFileProviderTestingChildrenEnumeration <NSFileProviderTestingOperation>
@property (readonly, nonatomic) NSFileProviderTestingOperationSide side;
@property (readonly, nonatomic) NSFileProviderItemIdentifier _Nonnull itemIdentifier;
@end

API_AVAILABLE(ios(16.0), macos(11.3)) API_UNAVAILABLE(macCatalyst, tvos, watchos)
@protocol NSFileProviderTestingCollisionResolution <NSFileProviderTestingOperation>
@property (readonly, nonatomic) NSFileProviderTestingOperationSide side;
@property (readonly, nonatomic) NSFileProviderItem _Nonnull renamedItem;
@end

#ifdef __cplusplus
}
#endif
