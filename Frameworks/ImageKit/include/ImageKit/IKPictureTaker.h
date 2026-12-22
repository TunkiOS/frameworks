#pragma once
#include <os/availability.h>
#import <AppKit/AppKit.h>
#import <ImageKit/ImageKitBase.h>

@interface IKPictureTaker : NSPanel {
@private
    void *_ikReserved;
}
+ (IKPictureTaker *)pictureTaker __attribute__((swift_name("pictureTaker()")));
- (NSInteger)runModal;
- (void)beginPictureTakerWithDelegate:(id)delegate didEndSelector:(SEL)didEndSelector contextInfo:(void *)contextInfo;
- (void)beginPictureTakerSheetForWindow:(NSWindow *)aWindow withDelegate:(id)delegate didEndSelector:(SEL)didEndSelector contextInfo:(void *)contextInfo;
- (void)popUpRecentsMenuForView:(NSView *)aView withDelegate:(id)delegate didEndSelector:(SEL)didEndSelector contextInfo:(void *)contextInfo;
- (void)setInputImage:(NSImage *)image;
- (NSImage *)inputImage;
- (NSImage *)outputImage;
- (void)setMirroring:(BOOL)b;
- (BOOL)mirroring;
@end

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const IKPictureTakerAllowsVideoCaptureKey;
extern NSString *const IKPictureTakerAllowsFileChoosingKey;
extern NSString *const IKPictureTakerShowRecentPictureKey;
extern NSString *const IKPictureTakerUpdateRecentPictureKey;
extern NSString *const IKPictureTakerAllowsEditingKey;
extern NSString *const IKPictureTakerShowEffectsKey;
extern NSString *const IKPictureTakerInformationalTextKey;
extern NSString *const IKPictureTakerImageTransformsKey;
extern NSString *const IKPictureTakerOutputImageMaxSizeKey;
extern NSString *const IKPictureTakerShowAddressBookPictureKey;
extern NSString *const IKPictureTakerShowEmptyPictureKey;
extern NSString *const IKPictureTakerRemainOpenAfterValidateKey;

#ifdef __cplusplus
}
#endif
