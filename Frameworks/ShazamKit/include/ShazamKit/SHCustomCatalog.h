#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <ShazamKit/SHDefines.h>
#import <ShazamKit/SHSignature.h>
#import <ShazamKit/SHMediaItem.h>
#import <ShazamKit/SHCatalog.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0))
@interface SHCustomCatalog : SHCatalog
@property (readonly, atomic, strong) NSData * _Nonnull dataRepresentation API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0));
- (BOOL)addReferenceSignature:(nonnull SHSignature *)signature representingMediaItems:(nonnull NSArray<SHMediaItem *> *)mediaItems error:(NSError * _Nullable * _Nullable)error;
- (BOOL)addCustomCatalogFromURL:(nonnull NSURL *)customCatalogURL error:(NSError * _Nullable * _Nullable)error;
- (BOOL)writeToURL:(nonnull NSURL *)destinationURL error:(NSError * _Nullable * _Nullable)error API_DEPRECATED("No longer supported.", macos(12.0, 15.0), ios(15.0, 18.0), tvos(15.0, 18.0), watchos(8.0, 11.0));
+ (nonnull instancetype)new API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0)) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (nonnull instancetype)init API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0));
- (nullable instancetype)initWithDataRepresentation:(nonnull NSData *)dataRepresentation error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0));
@end

#ifdef __cplusplus
}
#endif
