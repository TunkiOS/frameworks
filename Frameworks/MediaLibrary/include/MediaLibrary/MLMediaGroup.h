#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <MediaLibrary/MLMediaTypes.h>

@class MLMediaLibrary;
@class MLMediaObject;
@class NSImage;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(10.9, 10.15))
@interface MLMediaGroup : NSObject
@property (readonly, assign, nullable) MLMediaLibrary *mediaLibrary API_DEPRECATED("No longer supported.", macos(10.9, 10.15));
@property (readonly, assign, nullable) MLMediaGroup *parent API_DEPRECATED("No longer supported.", macos(10.9, 10.15));
@property (readonly, copy) NSString * _Nonnull mediaSourceIdentifier API_DEPRECATED("No longer supported.", macos(10.9, 10.15));
@property (readonly, copy, nullable) NSString *name API_DEPRECATED("No longer supported.", macos(10.9, 10.15));
@property (readonly, copy) NSString * _Nonnull identifier API_DEPRECATED("No longer supported.", macos(10.9, 10.15));
@property (readonly, copy) NSString * _Nonnull typeIdentifier API_DEPRECATED("No longer supported.", macos(10.9, 10.15));
@property (readonly, copy) NSDictionary<NSString *,id> * _Nonnull attributes API_DEPRECATED("No longer supported.", macos(10.9, 10.15));
@property (readonly, copy, nullable) NSArray<MLMediaGroup *> *childGroups API_DEPRECATED("No longer supported.", macos(10.9, 10.15));
@property (readonly, copy, nullable) NSURL *URL API_DEPRECATED("No longer supported.", macos(10.9, 10.15));
@property (readonly, copy, nullable) NSDate *modificationDate API_DEPRECATED("No longer supported.", macos(10.9, 10.15));
@property (readonly, copy, nullable) NSImage *iconImage API_DEPRECATED("No longer supported.", macos(10.9, 10.15));
@property (readonly, copy, nullable) NSArray<MLMediaObject *> *mediaObjects API_DEPRECATED("No longer supported.", macos(10.9, 10.15));
@end

#ifdef __cplusplus
}
#endif
