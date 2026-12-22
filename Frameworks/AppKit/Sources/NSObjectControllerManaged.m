#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>
#import <objc/runtime.h>

// A controller keeps the entity name, fetch predicate and lazy-fetching
// setting it is given. There is no managed object context, so a fetch does
// nothing, and the calls that need a context raise.

static const void *NSObjectControllerEntityNameKey = &NSObjectControllerEntityNameKey;
static const void *NSObjectControllerFetchPredicateKey = &NSObjectControllerFetchPredicateKey;
static const void *NSObjectControllerLazyFetchingKey = &NSObjectControllerLazyFetchingKey;

// QUIRK: without a managed object context, -defaultFetchRequest and
// -fetchWithRequest:merge:error: raise NSInternalInconsistencyException;
// observed on macOS 27.0.1 through NSObjectController, pinned by
// ControllerFetchTests.
static void NSObjectControllerRaiseWithoutContext(void) {
    [NSException raise:NSInternalInconsistencyException format:@"a managed object context is needed to fetch, and the controller has none"];
}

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

- (NSPredicate *)fetchPredicate {
    return objc_getAssociatedObject(self, NSObjectControllerFetchPredicateKey);
}

- (void)setFetchPredicate:(NSPredicate *)predicate {
    objc_setAssociatedObject(self, NSObjectControllerFetchPredicateKey, predicate, OBJC_ASSOCIATION_RETAIN);
}

- (BOOL)usesLazyFetching {
    return [objc_getAssociatedObject(self, NSObjectControllerLazyFetchingKey) boolValue];
}

- (void)setUsesLazyFetching:(BOOL)flag {
    objc_setAssociatedObject(self, NSObjectControllerLazyFetchingKey, flag ? @YES : nil, OBJC_ASSOCIATION_RETAIN);
}

- (BOOL)fetchWithRequest:(NSFetchRequest *)fetchRequest merge:(BOOL)merge error:(NSError **)error {
    NSObjectControllerRaiseWithoutContext();
    return NO;
}

- (NSFetchRequest *)defaultFetchRequest {
    NSObjectControllerRaiseWithoutContext();
    return nil;
}

@end
#endif
