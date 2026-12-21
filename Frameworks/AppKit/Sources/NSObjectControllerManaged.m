#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>
#import <objc/runtime.h>

// A controller keeps the entity name it is given. There is no managed object
// context, so a fetch does nothing.

static const void *NSObjectControllerEntityNameKey = &NSObjectControllerEntityNameKey;

@implementation NSObjectController (NSManagedController)

- (NSManagedObjectContext *)managedObjectContext {
    return nil;
}

- (void)setManagedObjectContext:(NSManagedObjectContext *)context {
}

- (NSString *)entityName {
    return objc_getAssociatedObject(self, NSObjectControllerEntityNameKey);
}

- (void)setEntityName:(NSString *)name {
    objc_setAssociatedObject(self, NSObjectControllerEntityNameKey, name, OBJC_ASSOCIATION_COPY);
}

- (void)fetch:(id)sender {
}

@end
#endif
