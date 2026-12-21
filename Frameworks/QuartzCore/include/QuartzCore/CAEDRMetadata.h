#pragma once
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// Metadata describing extended dynamic range image content and its reference display.
API_AVAILABLE(macos(10.15), ios(16.0)) API_UNAVAILABLE(tvos, watchos)
@interface CAEDRMetadata : NSObject <NSCopying, NSSecureCoding>
{
@private
  struct _CAEDRMetadataPrivate *_priv;
}
+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;
/// Creates HDR10 metadata from mastering display and content information.
+ (CAEDRMetadata *)HDR10MetadataWithDisplayInfo:(nullable NSData *)displayData
                                    contentInfo:(nullable NSData *)contentData
                             opticalOutputScale:(float)scale NS_SWIFT_NAME(hdr10(displayInfo:contentInfo:opticalOutputScale:));
/// Creates HDR10 metadata with luminance limits.
+ (CAEDRMetadata *)HDR10MetadataWithMinLuminance:(float)minNits
                                    maxLuminance:(float)maxNits
                              opticalOutputScale:(float)scale NS_SWIFT_NAME(hdr10(minLuminance:maxLuminance:opticalOutputScale:));
/// Creates HLG metadata with an ambient viewing environment message.
+ (CAEDRMetadata *)HLGMetadataWithAmbientViewingEnvironment:(NSData *)data
    NS_SWIFT_NAME(hlg(ambientViewingEnvironment:)) API_AVAILABLE(macos(14.0), ios(17.0));
/// Default HLG metadata.
@property (class, readonly, retain) CAEDRMetadata *HLGMetadata;
/// Indicates whether the platform supports display processing of this metadata.
@property (class, readonly, getter=isAvailable) BOOL available API_AVAILABLE(macos(13.0), ios(16.0));
@end

NS_ASSUME_NONNULL_END
