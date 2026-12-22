#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>

@class PDFActionPrivate;

#ifdef __cplusplus
extern "C" {
#endif

/// What a link, a field or an entry of the outline does. The subclasses are the kinds of actions.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.5))
@interface PDFAction : NSObject <NSCopying> {
@private
    PDFActionPrivate *_private;
}
/// The kind of action, as it is called in the file.
@property (readonly, nonatomic) NSString * _Nonnull type;
@end

#ifdef __cplusplus
}
#endif
