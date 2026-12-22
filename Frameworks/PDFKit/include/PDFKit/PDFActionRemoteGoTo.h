#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>
#import <PDFKit/PDFAction.h>

@class PDFActionRemoteGoToPrivateVars;

#ifdef __cplusplus
extern "C" {
#endif

/// Goes to a place in another document.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.5))
@interface PDFActionRemoteGoTo : PDFAction <NSCopying> {
@private
    PDFActionRemoteGoToPrivateVars *_private2;
}
/// Makes an action that goes to a point on a page of a file.
- (nonnull instancetype)initWithPageIndex:(NSUInteger)pageIndex atPoint:(NSPoint)point fileURL:(nonnull NSURL *)url __attribute__((objc_designated_initializer));
/// The page, from 0.
@property (nonatomic) NSUInteger pageIndex;
/// The point on the page.
@property (nonatomic) NSPoint point;
/// The file.
@property (copy, nonatomic) NSURL * _Nonnull URL;
@end

#ifdef __cplusplus
}
#endif
