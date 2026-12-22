#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>
#import <PDFKit/PDFAction.h>

@class PDFActionResetFormPrivateVars;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.5))
@interface PDFActionResetForm : PDFAction <NSCopying> {
@private
    PDFActionResetFormPrivateVars *_private2;
}
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
@property (copy, nonatomic, nullable) NSArray<NSString *> *fields;
@property (nonatomic) BOOL fieldsIncludedAreCleared;
@end

#ifdef __cplusplus
}
#endif
