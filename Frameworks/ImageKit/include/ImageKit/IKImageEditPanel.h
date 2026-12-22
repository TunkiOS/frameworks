#pragma once
#include <os/availability.h>
#import <AppKit/NSPanel.h>
#import <ApplicationServices/ApplicationServices.h>
#import <ImageKit/ImageKitBase.h>

@class IKImageEditPanel;

@protocol IKImageEditPanelDataSource
@property (readonly, atomic) CGImageRef image;
- (void)setImage:(CGImageRef)image imageProperties:(NSDictionary *)metaData;
@optional
- (CGImageRef)thumbnailWithMaximumSize:(NSSize)size;
@property (readonly, copy, atomic) NSDictionary *imageProperties;
@property (readonly, atomic) BOOL hasAdjustMode;
@property (readonly, atomic) BOOL hasEffectsMode;
@property (readonly, atomic) BOOL hasDetailsMode;
@end

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.5))
@interface IKImageEditPanel : NSPanel {
@private
    void *_privateData;
}
@property (assign) id<IKImageEditPanelDataSource> dataSource;
@property (readonly) NSArray *filterArray;
+ (IKImageEditPanel *)sharedImageEditPanel;
- (void)reloadData;
@end

#ifdef __cplusplus
}
#endif
