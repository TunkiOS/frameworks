// The members of QTCaptureDevice.h that are not written yet. Each stops the program when it is called.
#import <AppKit/AppKit.h>
#import <QTKit/QTKit.h>

extern void QTKitPlaceholder(const char *name) __attribute__((noreturn, visibility("hidden")));

@implementation QTCaptureDevice

+ (NSArray *)inputDevices { QTKitPlaceholder("+[QTCaptureDevice inputDevices]"); }
+ (NSArray *)inputDevicesWithMediaType:(NSString *)mediaType { QTKitPlaceholder("+[QTCaptureDevice inputDevicesWithMediaType:]"); }
+ (QTCaptureDevice *)defaultInputDeviceWithMediaType:(NSString *)mediaType { QTKitPlaceholder("+[QTCaptureDevice defaultInputDeviceWithMediaType:]"); }
+ (QTCaptureDevice *)deviceWithUniqueID:(NSString *)deviceUniqueID { QTKitPlaceholder("+[QTCaptureDevice deviceWithUniqueID:]"); }
- (NSString *)uniqueID { QTKitPlaceholder("-[QTCaptureDevice uniqueID]"); }
- (NSString *)modelUniqueID { QTKitPlaceholder("-[QTCaptureDevice modelUniqueID]"); }
- (NSString *)localizedDisplayName { QTKitPlaceholder("-[QTCaptureDevice localizedDisplayName]"); }
- (NSArray *)formatDescriptions { QTKitPlaceholder("-[QTCaptureDevice formatDescriptions]"); }
- (BOOL)hasMediaType:(NSString *)mediaType { QTKitPlaceholder("-[QTCaptureDevice hasMediaType:]"); }
- (NSDictionary *)deviceAttributes { QTKitPlaceholder("-[QTCaptureDevice deviceAttributes]"); }
- (void)setDeviceAttributes:(NSDictionary *)deviceAttributes { QTKitPlaceholder("-[QTCaptureDevice setDeviceAttributes:]"); }
- (BOOL)attributeIsReadOnly:(NSString *)attributeKey { QTKitPlaceholder("-[QTCaptureDevice attributeIsReadOnly:]"); }
- (id)attributeForKey:(NSString *)attributeKey { QTKitPlaceholder("-[QTCaptureDevice attributeForKey:]"); }
- (void)setAttribute:(id)attribute forKey:(NSString *)attributeKey { QTKitPlaceholder("-[QTCaptureDevice setAttribute:forKey:]"); }
- (BOOL)isConnected { QTKitPlaceholder("-[QTCaptureDevice isConnected]"); }
- (BOOL)isInUseByAnotherApplication { QTKitPlaceholder("-[QTCaptureDevice isInUseByAnotherApplication]"); }
- (BOOL)isOpen { QTKitPlaceholder("-[QTCaptureDevice isOpen]"); }
- (BOOL)open:(NSError **)errorPtr { QTKitPlaceholder("-[QTCaptureDevice open:]"); }
- (void)close { QTKitPlaceholder("-[QTCaptureDevice close]"); }
- (void)encodeWithCoder:(NSCoder *)coder { QTKitPlaceholder("-[QTCaptureDevice encodeWithCoder:]"); }
- (instancetype)initWithCoder:(NSCoder *)coder { QTKitPlaceholder("-[QTCaptureDevice initWithCoder:]"); }

@end
