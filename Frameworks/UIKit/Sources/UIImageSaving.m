#import <UIKit/UIKit.h>
#import <objc/message.h>

// Saving to the photo library. There is no photo library here, so the save
// fails and the completion selector hears so, on the main queue.

void UIImageWriteToSavedPhotosAlbum(UIImage *image, id completionTarget, SEL completionSelector, void *contextInfo) {
    if (completionTarget == nil || completionSelector == NULL) return;
    NSError *error = [NSError errorWithDomain:NSCocoaErrorDomain code:NSFeatureUnsupportedError
                                     userInfo:@{NSLocalizedDescriptionKey: @"There is no photo library to save to."}];
    dispatch_async(dispatch_get_main_queue(), ^{
        ((void (*)(id, SEL, UIImage *, NSError *, void *))objc_msgSend)(completionTarget, completionSelector, image, error, contextInfo);
    });
}

BOOL UIVideoAtPathIsCompatibleWithSavedPhotosAlbum(NSString *videoPath) { return NO; }

void UISaveVideoAtPathToSavedPhotosAlbum(NSString *videoPath, id completionTarget, SEL completionSelector, void *contextInfo) {
    if (completionTarget == nil || completionSelector == NULL) return;
    NSError *error = [NSError errorWithDomain:NSCocoaErrorDomain code:NSFeatureUnsupportedError
                                     userInfo:@{NSLocalizedDescriptionKey: @"There is no photo library to save to."}];
    dispatch_async(dispatch_get_main_queue(), ^{
        ((void (*)(id, SEL, NSString *, NSError *, void *))objc_msgSend)(completionTarget, completionSelector, videoPath, error, contextInfo);
    });
}
