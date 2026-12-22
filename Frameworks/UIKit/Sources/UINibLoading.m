#import <UIKit/UINibLoading.h>

// The nib option keys, which programs compare by value, and the messages
// every object a nib makes can be sent. NSObject is a root class, which
// Swift cannot add an Objective-C category implementation to, so these
// are written here.

UINibOptionsKey const UINibExternalObjects = @"UINibExternalObjects";

@implementation NSObject (UINibLoadingAdditions)

- (void)awakeFromNib {
}

- (void)prepareForInterfaceBuilder {
}

@end
