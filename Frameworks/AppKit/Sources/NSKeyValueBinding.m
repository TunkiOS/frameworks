#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

// NSObject's binding methods. Swift cannot implement a category of the root
// class, so this one hands each call to the Swift class that keeps the
// bindings (NSKeyValueBinding.swift), found by its runtime name.

@interface NSObject (AppKitBindingSupport)
+ (void)exposeBinding:(NSString *)binding onClass:(Class)cls;
+ (NSArray<NSString *> *)exposedBindingsOf:(id)object;
+ (nullable Class)valueClassForBinding:(NSString *)binding of:(id)object;
+ (void)bind:(NSString *)binding of:(id)receiver toObject:(id)observable withKeyPath:(NSString *)keyPath options:(nullable NSDictionary *)options;
+ (void)unbind:(NSString *)binding of:(id)receiver;
+ (nullable NSDictionary *)infoForBinding:(NSString *)binding of:(id)receiver;
@end

/// The Swift class that keeps the bindings.
static Class BindingSupport(void) {
    static Class support;
    if (support == Nil) support = NSClassFromString(@"_AppKitBindingSupport");
    return support;
}

@implementation NSObject (NSKeyValueBindingCreation)

+ (void)exposeBinding:(NSBindingName)binding {
    [BindingSupport() exposeBinding:binding onClass:self];
}

- (NSArray<NSBindingName> *)exposedBindings {
    return [BindingSupport() exposedBindingsOf:self];
}

- (nullable Class)valueClassForBinding:(NSBindingName)binding {
    return [BindingSupport() valueClassForBinding:binding of:self];
}

- (void)bind:(NSBindingName)binding toObject:(id)observable withKeyPath:(NSString *)keyPath options:(nullable NSDictionary<NSBindingOption, id> *)options {
    [BindingSupport() bind:binding of:self toObject:observable withKeyPath:keyPath options:options];
}

- (void)unbind:(NSBindingName)binding {
    [BindingSupport() unbind:binding of:self];
}

- (nullable NSDictionary<NSBindingInfoKey, id> *)infoForBinding:(NSBindingName)binding {
    return [BindingSupport() infoForBinding:binding of:self];
}

- (NSArray<NSAttributeDescription *> *)optionDescriptionsForBinding:(NSBindingName)binding {
    return @[];
}

@end
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"

BOOL NSIsControllerMarker(id object) {
    if (object == nil) return NO;
    if (object == NSMultipleValuesMarker || object == NSNoSelectionMarker || object == NSNotApplicableMarker) return YES;
    return [object isKindOfClass:[NSBindingSelectionMarker class]];
}

#pragma clang diagnostic pop
#endif
