#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>
#import <PDFKit/PDFAction.h>

@class PDFDestination;
@class PDFActionGoToPrivateVars;

#ifdef __cplusplus
extern "C" {
#endif

/// Goes to a place in the document.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.5))
@interface PDFActionGoTo : PDFAction <NSCopying> {
@private
    PDFActionGoToPrivateVars *_private2;
}
/// Makes an action that goes to a place.
- (nonnull instancetype)initWithDestination:(nonnull PDFDestination *)destination __attribute__((objc_designated_initializer));
/// The place.
@property (nonatomic, strong) PDFDestination * _Nonnull destination;
@end

#ifdef __cplusplus
}
#endif
