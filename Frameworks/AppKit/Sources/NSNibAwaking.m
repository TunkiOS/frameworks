// The messages a nib sends its objects once they are loaded. They are a
// category on the root class, which Swift's @implementation cannot provide.
#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

@implementation NSObject (NSNibAwaking)

// Told once every object of the nib is made and connected; nothing to do here.
- (void)awakeFromNib {
}

// Told when Interface Builder draws the object; nothing to do here.
- (void)prepareForInterfaceBuilder {
}

@end
#endif
