#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>
#import <PDFKit/PDFAction.h>

@class PDFDestination;
@class PDFActionGoToPrivateVars;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.5))
@interface PDFActionGoTo : PDFAction <NSCopying> {
@private
    PDFActionGoToPrivateVars *_private2;
}
- (nonnull instancetype)initWithDestination:(nonnull PDFDestination *)destination __attribute__((objc_designated_initializer));
@property (nonatomic, strong) PDFDestination * _Nonnull destination;
@end

#ifdef __cplusplus
}
#endif
