#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class UTType;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0))
@interface NSItemProvider(UTType)
- (nonnull instancetype)initWithContentsOfURL:(nonnull NSURL *)fileURL contentType:(UTType * _Nullable)contentType openInPlace:(BOOL)openInPlace coordinated:(BOOL)coordinated visibility:(NSItemProviderRepresentationVisibility)visibility API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
- (void)registerDataRepresentationForContentType:(nonnull UTType *)contentType visibility:(NSItemProviderRepresentationVisibility)visibility loadHandler:(nonnull NSProgress * _Nullable (^)(void (^ _Nonnull)(NSData * _Nullable __strong, NSError * _Nullable)))loadHandler API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
- (void)registerFileRepresentationForContentType:(nonnull UTType *)contentType visibility:(NSItemProviderRepresentationVisibility)visibility openInPlace:(BOOL)openInPlace loadHandler:(nonnull NSProgress * _Nullable (^)(void (^ _Nonnull)(NSURL * _Nullable __strong, BOOL, NSError * _Nullable)))loadHandler API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
@property (readonly, copy, atomic) NSArray<UTType *> * _Nonnull registeredContentTypes API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0));
@property (readonly, copy, atomic) NSArray<UTType *> * _Nonnull registeredContentTypesForOpenInPlace API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0));
- (nonnull NSArray<UTType *> *)registeredContentTypesConformingToContentType:(nonnull UTType *)contentType __attribute__((swift_name("registeredContentTypes(conformingTo:)"))) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0));
- (nonnull NSProgress *)loadDataRepresentationForContentType:(nonnull UTType *)contentType completionHandler:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
- (nonnull NSProgress *)loadFileRepresentationForContentType:(nonnull UTType *)contentType openInPlace:(BOOL)openInPlace completionHandler:(nonnull void (^)(NSURL * _Nullable __strong, BOOL, NSError * _Nullable))completionHandler API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
