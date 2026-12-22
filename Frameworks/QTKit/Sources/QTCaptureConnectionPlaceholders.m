// The members of QTCaptureConnection.h that are not written yet. Each stops the program when it is called.
#import <AppKit/AppKit.h>
#import <QTKit/QTKit.h>

extern void QTKitPlaceholder(const char *name) __attribute__((noreturn, visibility("hidden")));

@implementation QTCaptureConnection

- (id)owner { QTKitPlaceholder("-[QTCaptureConnection owner]"); }
- (NSString *)mediaType { QTKitPlaceholder("-[QTCaptureConnection mediaType]"); }
- (QTFormatDescription *)formatDescription { QTKitPlaceholder("-[QTCaptureConnection formatDescription]"); }
- (BOOL)isEnabled { QTKitPlaceholder("-[QTCaptureConnection isEnabled]"); }
- (void)setEnabled:(BOOL)enabled { QTKitPlaceholder("-[QTCaptureConnection setEnabled:]"); }
- (NSDictionary *)connectionAttributes { QTKitPlaceholder("-[QTCaptureConnection connectionAttributes]"); }
- (void)setConnectionAttributes:(NSDictionary *)connectionAttributes { QTKitPlaceholder("-[QTCaptureConnection setConnectionAttributes:]"); }
- (BOOL)attributeIsReadOnly:(NSString *)attributeKey { QTKitPlaceholder("-[QTCaptureConnection attributeIsReadOnly:]"); }
- (id)attributeForKey:(NSString *)attributeKey { QTKitPlaceholder("-[QTCaptureConnection attributeForKey:]"); }
- (void)setAttribute:(id)attribute forKey:(NSString *)key { QTKitPlaceholder("-[QTCaptureConnection setAttribute:forKey:]"); }

@end
