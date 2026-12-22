#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreGraphics/CGImage.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(18.0)) API_UNAVAILABLE(watchos, tvos)
@interface PKAddPassMetadataPreview : NSObject
- (nonnull instancetype)initWithPassThumbnail:(nonnull CGImageRef)passThumbnail localizedDescription:(nonnull NSString *)description;
+ (nonnull instancetype)previewWithPassThumbnail:(nonnull CGImageRef)passThumbnail localizedDescription:(nonnull NSString *)description;
- (null_unspecified instancetype)init __attribute__((unavailable));
+ (null_unspecified instancetype)new __attribute__((unavailable));
@property (readonly, assign, nonatomic, nullable) CGImageRef passThumbnailImage;
@property (readonly, nonatomic, strong, nullable) NSString *localizedDescription;
@end

API_AVAILABLE(ios(13.4)) API_UNAVAILABLE(watchos, tvos)
@interface PKAddSecureElementPassConfiguration : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSString *issuerIdentifier;
@property (copy, nonatomic, nullable) NSString *localizedDescription;
@end

#ifdef __cplusplus
}
#endif
