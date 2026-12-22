#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>

@class PDFActionPrivate;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.5))
@interface PDFAction : NSObject <NSCopying> {
@private
    PDFActionPrivate *_private;
}
@property (readonly, nonatomic) NSString * _Nonnull type;
@end

#ifdef __cplusplus
}
#endif
