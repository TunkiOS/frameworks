#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>
#import <PDFKit/PDFAction.h>

@class PDFActionResetFormPrivateVars;

#ifdef __cplusplus
extern "C" {
#endif

/// Puts the fields of a form back to what they were.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.5))
@interface PDFActionResetForm : PDFAction <NSCopying> {
@private
    PDFActionResetFormPrivateVars *_private2;
}
/// Makes an action for all fields.
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
/// The names of some fields.
@property (copy, nonatomic, nullable) NSArray<NSString *> *fields;
/// Whether it is those fields that are reset, or all others.
@property (nonatomic) BOOL fieldsIncludedAreCleared;
@end

#ifdef __cplusplus
}
#endif
