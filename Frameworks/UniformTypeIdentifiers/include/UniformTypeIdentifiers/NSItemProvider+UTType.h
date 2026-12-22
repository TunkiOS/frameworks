#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class UTType;

#ifdef __cplusplus
extern "C" {
#endif

/// Offering and loading data by type.
API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0))
@interface NSItemProvider(UTType)
/// Makes one for a file. Without a type, the file's extension decides.
- (nonnull instancetype)initWithContentsOfURL:(nonnull NSURL *)fileURL contentType:(UTType * _Nullable)contentType openInPlace:(BOOL)openInPlace coordinated:(BOOL)coordinated visibility:(NSItemProviderRepresentationVisibility)visibility API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
/// Offers data of a type. The block makes it when somebody asks.
- (void)registerDataRepresentationForContentType:(nonnull UTType *)contentType visibility:(NSItemProviderRepresentationVisibility)visibility loadHandler:(nonnull NSProgress * _Nullable (^)(void (^ _Nonnull)(NSData * _Nullable __strong, NSError * _Nullable)))loadHandler API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
/// Offers a file of a type. The block makes it when somebody asks.
- (void)registerFileRepresentationForContentType:(nonnull UTType *)contentType visibility:(NSItemProviderRepresentationVisibility)visibility openInPlace:(BOOL)openInPlace loadHandler:(nonnull NSProgress * _Nullable (^)(void (^ _Nonnull)(NSURL * _Nullable __strong, BOOL, NSError * _Nullable)))loadHandler API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
/// The types on offer, best first.
@property (readonly, copy, atomic) NSArray<UTType *> * _Nonnull registeredContentTypes API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0));
/// The types whose file can be used where it is.
@property (readonly, copy, atomic) NSArray<UTType *> * _Nonnull registeredContentTypesForOpenInPlace API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0));
/// The types on offer that are a kind of another.
- (nonnull NSArray<UTType *> *)registeredContentTypesConformingToContentType:(nonnull UTType *)contentType __attribute__((swift_name("registeredContentTypes(conformingTo:)"))) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0));
/// Loads data of a type, and calls the block with it.
- (nonnull NSProgress *)loadDataRepresentationForContentType:(nonnull UTType *)contentType completionHandler:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
/// Loads a file of a type, and calls the block with where it is.
- (nonnull NSProgress *)loadFileRepresentationForContentType:(nonnull UTType *)contentType openInPlace:(BOOL)openInPlace completionHandler:(nonnull void (^)(NSURL * _Nullable __strong, BOOL, NSError * _Nullable))completionHandler API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
