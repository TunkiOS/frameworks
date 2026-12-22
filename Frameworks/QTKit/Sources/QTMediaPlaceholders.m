// The members of QTMedia.h that are not written yet. Each stops the program when it is called.
#import <AppKit/AppKit.h>
#import <QTKit/QTKit.h>

extern void QTKitPlaceholder(const char *name) __attribute__((noreturn, visibility("hidden")));

@implementation QTMedia

- (QTTrack *)track { QTKitPlaceholder("-[QTMedia track]"); }
- (NSDictionary *)mediaAttributes { QTKitPlaceholder("-[QTMedia mediaAttributes]"); }
- (void)setMediaAttributes:(NSDictionary *)attributes { QTKitPlaceholder("-[QTMedia setMediaAttributes:]"); }
- (id)attributeForKey:(NSString *)attributeKey { QTKitPlaceholder("-[QTMedia attributeForKey:]"); }
- (void)setAttribute:(id)value forKey:(NSString *)attributeKey { QTKitPlaceholder("-[QTMedia setAttribute:forKey:]"); }
- (BOOL)hasCharacteristic:(NSString *)characteristic { QTKitPlaceholder("-[QTMedia hasCharacteristic:]"); }

@end
