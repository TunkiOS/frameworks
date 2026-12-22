#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <ShazamKit/SHDefines.h>
#import <ShazamKit/SHMediaItem.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(12.0, 15.0), ios(15.0, 18.0), tvos(15.0, 18.0), watchos(8.0, 11.0))
@interface SHMediaLibrary : NSObject
@property (readonly, atomic, strong, class) SHMediaLibrary * _Nonnull defaultLibrary;
- (void)addMediaItems:(nonnull NSArray<SHMediaItem *> *)mediaItems completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
