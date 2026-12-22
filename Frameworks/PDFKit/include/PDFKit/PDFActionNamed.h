#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>
#import <PDFKit/PDFAction.h>

@class PDFActionNamedPrivateVars;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) PDFActionNamedName : NSInteger;
typedef enum PDFActionNamedName PDFActionNamedName API_AVAILABLE(macos(10.5));

enum PDFActionNamedName : NSInteger {
    kPDFActionNamedNone = 0,
    kPDFActionNamedNextPage = 1,
    kPDFActionNamedPreviousPage = 2,
    kPDFActionNamedFirstPage = 3,
    kPDFActionNamedLastPage = 4,
    kPDFActionNamedGoBack = 5,
    kPDFActionNamedGoForward = 6,
    kPDFActionNamedGoToPage = 7,
    kPDFActionNamedFind = 8,
    kPDFActionNamedPrint = 9,
    kPDFActionNamedZoomIn = 10,
    kPDFActionNamedZoomOut = 11
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.5))
@interface PDFActionNamed : PDFAction <NSCopying> {
@private
    PDFActionNamedPrivateVars *_private2;
}
- (nonnull instancetype)initWithName:(PDFActionNamedName)name __attribute__((objc_designated_initializer));
@property (nonatomic) PDFActionNamedName name;
@end

#ifdef __cplusplus
}
#endif
