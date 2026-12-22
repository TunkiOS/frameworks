#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>
#import <PDFKit/PDFAction.h>

@class PDFActionRemoteGoToPrivateVars;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.5))
@interface PDFActionRemoteGoTo : PDFAction <NSCopying> {
@private
    PDFActionRemoteGoToPrivateVars *_private2;
}
- (nonnull instancetype)initWithPageIndex:(NSUInteger)pageIndex atPoint:(NSPoint)point fileURL:(nonnull NSURL *)url __attribute__((objc_designated_initializer));
@property (nonatomic) NSUInteger pageIndex;
@property (nonatomic) NSPoint point;
@property (copy, nonatomic) NSURL * _Nonnull URL;
@end

#ifdef __cplusplus
}
#endif
