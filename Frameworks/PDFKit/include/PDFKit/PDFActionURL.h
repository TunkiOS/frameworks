#pragma once
#include <os/availability.h>
#import <PDFKit/PDFAction.h>

@class PDFActionURLPrivateVars;

#ifdef __cplusplus
extern "C" {
#endif

/// Opens a URL.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.5))
@interface PDFActionURL : PDFAction <NSCopying> {
@private
    PDFActionURLPrivateVars *_private2;
}
/// Makes an action that opens a URL.
- (nonnull instancetype)initWithURL:(nonnull NSURL *)url __attribute__((objc_designated_initializer));
/// The URL.
@property (copy, nonatomic, nullable) NSURL *URL;
@end

#ifdef __cplusplus
}
#endif
