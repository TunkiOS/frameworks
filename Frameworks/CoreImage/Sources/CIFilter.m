// Filters: built-in ones, which are rows of a table, and those that programs write as subclasses.
#import "Internal.h"
#import <objc/runtime.h>

static NSString *const Attribute = @"CIAttribute";

/// What a filter holds.
HIDDEN @interface CIFXState : NSObject
@property CIFXFilter *filter;
@property NSMutableDictionary<NSString *, id> *values;
@property NSString *name;
@property BOOL disabled;
@end

@implementation CIFXState
@end

/// The filters that programs have registered: a constructor and the attributes, by name.
static NSMutableDictionary<NSString *, NSArray *> *Registered(void) {
    static NSMutableDictionary *registered;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ registered = [NSMutableDictionary dictionary]; });
    return registered;
}

@implementation CIFilter

static CIFXState *State(CIFilter *filter) { return (__bridge CIFXState *)filter->_priv[0]; }

/// The key that an accessor stands for: `radius` is `inputRadius`.
static NSString *KeyOfAccessor(NSString *name) {
    return [name hasPrefix:@"input"] ? name : [NSString stringWithFormat:@"input%@%@", [name substringToIndex:1].uppercaseString, [name substringFromIndex:1]];
}

- (instancetype)init {
    if ((self = [super init])) {
        CIFXState *state = [CIFXState new];
        state.values = [NSMutableDictionary dictionary];
        // The class of a built-in filter is named after it.
        state.filter = objc_getAssociatedObject(self.class, "CIFX");
        _priv[0] = (void *)CFBridgingRetain(state);
    }
    return self;
}

- (void)dealloc { if (_priv[0]) CFRelease(_priv[0]); }

#pragma mark Classes of the built-in filters

/// Gives a class the accessors that a protocol declares, of the types that it declares.
static void AddAccessors(Class made, Protocol *protocol, NSSet<NSString *> *keys) {
    unsigned count = 0;
    objc_property_t *properties = protocol_copyPropertyList(protocol, &count);
    for (unsigned i = 0; i < count; i++) {
        NSString *name = @(property_getName(properties[i])), *key = KeyOfAccessor(name);
        char *type = property_copyAttributeValue(properties[i], "T");
        if (type && [keys containsObject:key]) {
            SEL get = NSSelectorFromString(name);
            SEL set = NSSelectorFromString([NSString stringWithFormat:@"set%@%@:", [name substringToIndex:1].uppercaseString, [name substringFromIndex:1]]);
            NSString *getter = [NSString stringWithFormat:@"%s@:", type], *setter = [NSString stringWithFormat:@"v@:%s", type];
#define ADD(kind, read, write) \
    class_addMethod(made, get, imp_implementationWithBlock(^kind(CIFilter *self) { id value = [self valueForKey:key]; (void)value; return read; }), getter.UTF8String); \
    class_addMethod(made, set, imp_implementationWithBlock(^(CIFilter *self, kind value) { [self setValue:write forKey:key]; }), setter.UTF8String)
            if (type[0] == '@') { ADD(id, value, value); }
            else if (!strcmp(type, @encode(float))) { ADD(float, [value floatValue], @(value)); }
            else if (!strcmp(type, @encode(BOOL)) || !strcmp(type, "c")) { ADD(BOOL, [value boolValue], @(value)); }
            else if (!strcmp(type, @encode(int))) { ADD(int, [value intValue], @(value)); }
            else if (!strcmp(type, @encode(NSInteger))) { ADD(NSInteger, [value integerValue], @(value)); }
            else if (!strcmp(type, @encode(CGPoint))) { ADD(CGPoint, [value CGPointValue], [CIVector vectorWithCGPoint:value]); }
            else if (!strcmp(type, @encode(CGRect))) { ADD(CGRect, [value CGRectValue], [CIVector vectorWithCGRect:value]); }
            else if (!strcmp(type, @encode(CGAffineTransform))) {
                ADD(CGAffineTransform, ({ NSAffineTransformStruct t = [value transformStruct]; CGAffineTransformMake(t.m11, t.m12, t.m21, t.m22, t.tX, t.tY); }), ({
                    NSAffineTransform *transform = [NSAffineTransform transform];
                    transform.transformStruct = (NSAffineTransformStruct){ value.a, value.b, value.c, value.d, value.tx, value.ty };
                    transform;
                }));
            }
        }
        free(type);
    }
    free(properties);
}

+ (CIFilter *)cifxFilter:(NSString *)name {
    static NSMutableDictionary<NSString *, Class> *classes;
    CIFXFilter *found = [CIFXFilter named:name];
    if (!found) return nil;
    Class made;
    @synchronized (CIFilter.class) {
        if (!classes) classes = [NSMutableDictionary dictionary];
        made = classes[name];
        if (!made) {
            // The name may be taken, by a class of the program or of another library.
            made = objc_allocateClassPair(CIFilter.class, name.UTF8String, 0)
                ?: objc_allocateClassPair(CIFilter.class, [@"CIFX_" stringByAppendingString:name].UTF8String, 0);
            objc_registerClassPair(made);
            objc_setAssociatedObject(made, "CIFX", found, OBJC_ASSOCIATION_RETAIN);
            classes[name] = made;
        }
    }
    CIFilter *filter = [made new];
    [filter setDefaults];
    return filter;
}

// QUIRK: the accessors are there only once a constructor of the filter's own has been called, and then for all of its instances.
// Seen on macOS 27; pinned by typedFilterTests.
+ (CIFilter *)cifxFilter:(NSString *)name protocol:(Protocol *)protocol {
    CIFilter *filter = [self cifxFilter:name];
    if (!filter) return nil;
    @synchronized (CIFilter.class) {
        if (!objc_getAssociatedObject(filter.class, "accessors")) {
            AddAccessors(filter.class, protocol, [NSSet setWithArray:filter.inputKeys]);
            objc_setAssociatedObject(filter.class, "accessors", @YES, OBJC_ASSOCIATION_RETAIN);
        }
    }
    return filter;
}

+ (CIFilter *)filterWithName:(NSString *)name {
    if (!name) return nil;
    NSArray *registered;
    @synchronized (Registered()) { registered = Registered()[name]; }
    if (registered) return [registered[0] filterWithName:name];
    CIFilter *filter = [self cifxFilter:name];
    if (filter) return filter;
    Class class = NSClassFromString(name);
    if (![class isSubclassOfClass:CIFilter.class] || class == CIFilter.class) return nil;
    filter = [class new];
    [filter setDefaults];
    return filter;
}

+ (CIFilter *)filterWithName:(NSString *)name withInputParameters:(NSDictionary<NSString *, id> *)params {
    CIFilter *filter = [self filterWithName:name];
    [params enumerateKeysAndObjectsUsingBlock:^(NSString *key, id value, BOOL *stop) { [filter setValue:value forKey:key]; }];
    return filter;
}

+ (CIFilter *)filterWithName:(NSString *)name keysAndValues:(id)key0, ... {
    CIFilter *filter = [self filterWithName:name];
    va_list list;
    va_start(list, key0);
    for (NSString *key = key0; key; key = va_arg(list, id)) [filter setValue:va_arg(list, id) forKey:key];
    va_end(list);
    return filter;
}

#pragma mark Inputs

/// A row of the table of inputs, or nil.
static NSDictionary *Input(CIFilter *filter, NSString *key) {
    for (NSDictionary *input in State(filter).filter.inputs) if ([input[@"key"] isEqual:key]) return input;
    return nil;
}

/// The value of an input that a row of the table has numbers for.
static id Default(NSDictionary *input) {
    NSString *kind = input[@"kind"];
    NSArray<NSNumber *> *n = input[@"default"];
    if ([kind isEqual:@"transform"]) return [NSAffineTransform transform];
    if ([kind isEqual:@"color"]) return [CIColor colorWithRed:n[0].doubleValue green:n[1].doubleValue blue:n[2].doubleValue alpha:n[3].doubleValue];
    if (![kind isEqual:@"vector"]) return n;
    CGFloat values[n.count + 1];
    for (NSUInteger i = 0; i < n.count; i++) values[i] = n[i].doubleValue;
    return [CIVector vectorWithValues:values count:n.count];
}

/// The names of the variables and properties that a program's class has for its inputs, in their order.
static NSArray<NSString *> *OwnKeys(Class class) {
    NSMutableOrderedSet *keys = [NSMutableOrderedSet orderedSet];
    for (; class && class != CIFilter.class; class = class_getSuperclass(class)) {
        NSMutableArray *own = [NSMutableArray array];
        unsigned count = 0;
        Ivar *variables = class_copyIvarList(class, &count);
        for (unsigned i = 0; i < count; i++) [own addObject:@(ivar_getName(variables[i]) ?: "")];
        free(variables);
        objc_property_t *properties = class_copyPropertyList(class, &count);
        for (unsigned i = 0; i < count; i++) [own addObject:@(property_getName(properties[i]))];
        free(properties);
        NSUInteger place = 0;
        for (NSString *name in own) {
            NSString *key = [name hasPrefix:@"_"] ? [name substringFromIndex:1] : name;
            if ([key hasPrefix:@"input"] && ![keys containsObject:key]) [keys insertObject:key atIndex:place++];
        }
    }
    return keys.array;
}

- (NSArray<NSString *> *)inputKeys {
    CIFXFilter *filter = State(self).filter;
    return filter ? [filter.inputs valueForKey:@"key"] : OwnKeys(self.class);
}

- (NSArray<NSString *> *)outputKeys { return @[kCIOutputImageKey]; }

/// What a program's class says of itself.
static NSDictionary *Custom(CIFilter *filter) {
    return [filter.class respondsToSelector:@selector(customAttributes)] ? [filter.class customAttributes] : nil;
}

- (void)setDefaults {
    CIFXState *state = State(self);
    if (state.filter) {
        for (NSDictionary *input in state.filter.inputs) if (input[@"default"] || [input[@"kind"] isEqual:@"transform"]) state.values[input[@"key"]] = Default(input);
        return;
    }
    NSDictionary *custom = Custom(self);
    for (NSString *key in self.inputKeys) {
        NSDictionary *input = custom[key];
        id value = [input isKindOfClass:NSDictionary.class] ? input[kCIAttributeDefault] : nil;
        if (value) [self setValue:value forKey:key];
    }
}

/// Whether a key is only the name of an accessor. QUIRK: a filter may answer `radius`, but it has no value for the key `radius`.
/// Seen on macOS 27; pinned by typedFilterTests.
static BOOL IsAccessor(CIFilter *filter, NSString *key) { return State(filter).filter && !Input(filter, key) && Input(filter, KeyOfAccessor(key)); }

- (id)valueForKey:(NSString *)key {
    if (Input(self, key)) return State(self).values[key];
    return IsAccessor(self, key) ? [self valueForUndefinedKey:key] : [super valueForKey:key];
}

- (void)setValue:(id)value forKey:(NSString *)key {
    if (Input(self, key)) State(self).values[key] = value;
    else if (IsAccessor(self, key)) [self setValue:value forUndefinedKey:key];
    else [super setValue:value forKey:key];
}

#pragma mark Output

- (CIImage *)outputImage {
    CIFXState *state = State(self);
    if (!state.filter) return nil;
    NSMutableDictionary *values = [NSMutableDictionary dictionary];
    [state.values enumerateKeysAndObjectsUsingBlock:^(NSString *key, id value, BOOL *stop) {
        // The table takes recipes, numbers and lists of numbers.
        if ([value isKindOfClass:CIImage.class]) values[key] = [value cifxNode];
        else if ([value isKindOfClass:NSNumber.class]) values[key] = value;
        else if ([value isKindOfClass:CIColor.class]) values[key] = [value cifxComponents];
        else if ([value isKindOfClass:CIVector.class]) {
            NSMutableArray *list = [NSMutableArray array];
            for (size_t i = 0; i < [value count]; i++) [list addObject:@([value valueAtIndex:i])];
            values[key] = list;
        } else if ([value isKindOfClass:NSAffineTransform.class]) {
            NSAffineTransformStruct t = [value transformStruct];
            values[key] = @[@(t.m11), @(t.m12), @(t.m21), @(t.m22), @(t.tX), @(t.tY)];
        } else if ([value isKindOfClass:NSValue.class] && !strcmp([value objCType], @encode(CGAffineTransform))) {
            CGAffineTransform t;
            [value getValue:&t size:sizeof t];
            values[key] = @[@(t.a), @(t.b), @(t.c), @(t.d), @(t.tx), @(t.ty)];
        }
    }];
    return [CIImage cifxImage:[state.filter output:values]];
}

- (CIImage *)apply:(CIKernel *)k arguments:(NSArray *)args options:(NSDictionary<NSString *, id> *)dict {
    if ([k isKindOfClass:CIBlendKernel.class] && args.count == 2) {
        CIImage *images[2];
        for (int i = 0; i < 2; i++) {
            images[i] = [args[i] isKindOfClass:CISampler.class] ? [CIImage cifxImage:[(CIImage *)[args[i] valueForKey:@"cifxImage"] cifxNode]] : args[i];
            if (![images[i] isKindOfClass:CIImage.class]) return nil;
        }
        return [(CIBlendKernel *)k applyWithForeground:images[0] background:images[1]];
    }
    return nil;
}

- (CIImage *)apply:(CIKernel *)k, ... {
    // The list has the kernel's arguments, then options as keys and values, then nil.
    if (![k isKindOfClass:CIBlendKernel.class]) return nil;
    va_list list;
    va_start(list, k);
    NSMutableArray *args = [NSMutableArray array];
    for (id value; args.count < 2 && (value = va_arg(list, id));) [args addObject:value];
    va_end(list);
    return [self apply:k arguments:args options:nil];
}

#pragma mark About a filter

- (NSString *)name { return State(self).name ?: State(self).filter.name ?: NSStringFromClass(self.class); }
- (void)setName:(NSString *)name { State(self).name = [name copy]; }
- (BOOL)isEnabled { return !State(self).disabled; }
- (void)setEnabled:(BOOL)enabled { State(self).disabled = !enabled; }

static NSString *Documentation(NSString *name) {
    return [@"http://developer.apple.com/library/mac/documentation/GraphicsImaging/Reference/CoreImageFilterReference/index.html#//apple_ref/doc/filter/ci/" stringByAppendingString:name];
}

- (NSDictionary<NSString *, id> *)attributes {
    CIFXFilter *filter = State(self).filter;
    NSMutableDictionary *all = [NSMutableDictionary dictionary];
    if (filter) {
        all[kCIAttributeFilterName] = filter.name;
        all[kCIAttributeFilterDisplayName] = filter.displayName;
        all[kCIAttributeFilterCategories] = filter.categories;
        all[kCIAttributeReferenceDocumentation] = Documentation(filter.name);
        for (NSDictionary *input in filter.inputs) {
            NSMutableDictionary *one = [NSMutableDictionary dictionary];
            for (NSString *key in input) if ([key characterAtIndex:0] < 'a') one[[Attribute stringByAppendingString:key]] = input[key];
            id value = Default(input);
            if (value) one[kCIAttributeDefault] = value;
            if (input[@"same"]) one[kCIAttributeIdentity] = value;
            all[input[@"key"]] = one;
        }
        return all;
    }
    NSString *name = NSStringFromClass(self.class);
    all[kCIAttributeFilterName] = all[kCIAttributeFilterDisplayName] = name;
    all[kCIAttributeFilterCategories] = @[];
    for (NSString *key in self.inputKeys) {
        NSMutableDictionary *one = [NSMutableDictionary dictionary];
        // The variable says the class of its values.
        Ivar variable = class_getInstanceVariable(self.class, key.UTF8String) ?: class_getInstanceVariable(self.class, [@"_" stringByAppendingString:key].UTF8String);
        NSString *type = variable ? @(ivar_getTypeEncoding(variable)) : @"";
        if ([type hasPrefix:@"@\""]) one[kCIAttributeClass] = [type substringWithRange:NSMakeRange(2, type.length - 3)];
        if ([one[kCIAttributeClass] isEqual:@"CIImage"]) one[kCIAttributeType] = kCIAttributeTypeImage;
        one[kCIAttributeDisplayName] = [CIFXFilter words:[key substringFromIndex:5]];
        all[key] = one;
    }
    [Custom(self) enumerateKeysAndObjectsUsingBlock:^(NSString *key, id value, BOOL *stop) {
        if ([value isKindOfClass:NSDictionary.class] && all[key]) [all[key] addEntriesFromDictionary:value];
        else all[key] = value;
    }];
    return all;
}

- (NSString *)description {
    NSMutableString *text = [NSMutableString stringWithFormat:@"<%@: %p", State(self).filter.name ?: NSStringFromClass(self.class), self];
    for (NSString *key in self.inputKeys) [text appendFormat:@" %@=%@", key, [self valueForKey:key] ?: @"nil"];
    return [text stringByAppendingString:@">\n"];
}

- (NSUInteger)hash { return State(self).filter ? State(self).filter.name.hash : super.hash; }

- (BOOL)isEqual:(id)object {
    if (object == self) return YES;
    if (!State(self).filter || object_getClass(object) != object_getClass(self)) return NO;
    return [State(self).values isEqual:State(object).values];
}

- (id)copyWithZone:(NSZone *)zone {
    CIFilter *copy = [self.class new];
    State(copy).name = State(self).name;
    State(copy).disabled = State(self).disabled;
    if (State(self).filter) [State(copy).values setDictionary:State(self).values];
    else for (NSString *key in self.inputKeys) [copy setValue:[self valueForKey:key] forKey:key];
    return copy;
}

+ (BOOL)supportsSecureCoding { return YES; }
- (Class)classForCoder { return State(self).filter ? CIFilter.class : self.class; }

- (void)encodeWithCoder:(NSCoder *)coder {
    NSMutableDictionary *values = [NSMutableDictionary dictionary];
    for (NSString *key in self.inputKeys) {
        id value = [self valueForKey:key];
        if ([value conformsToProtocol:@protocol(NSCoding)]) values[key] = value;
    }
    [coder encodeObject:State(self).filter.name forKey:@"filter"];
    [coder encodeObject:values forKey:@"values"];
    [coder encodeObject:State(self).name forKey:@"name"];
    [coder encodeBool:self.enabled forKey:@"enabled"];
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    NSString *name = [coder decodeObjectOfClass:NSString.class forKey:@"filter"];
    CIFilter *filter = name ? [CIFilter cifxFilter:name] : [self init];
    NSSet *classes = [NSSet setWithObjects:NSDictionary.class, NSArray.class, NSString.class, NSNumber.class, NSData.class, NSValue.class, NSAffineTransform.class,
                                           CIImage.class, CIColor.class, CIVector.class, nil];
    NSDictionary *values = [coder decodeObjectOfClasses:classes forKey:@"values"];
    if (![values isKindOfClass:NSDictionary.class]) return nil;
    for (NSString *key in filter.inputKeys) if (values[key]) [filter setValue:values[key] forKey:key];
    NSString *given = [coder decodeObjectOfClass:NSString.class forKey:@"name"];
    if (given) filter.name = given;
    filter.enabled = [coder decodeBoolForKey:@"enabled"];
    return filter;
}

#pragma mark The registry

+ (void)registerFilterName:(NSString *)name constructor:(id<CIFilterConstructor>)anObject classAttributes:(NSDictionary<NSString *, id> *)attributes {
    if (!name || !anObject) return;
    @synchronized (Registered()) { Registered()[name] = @[anObject, [attributes copy] ?: @{}]; }
}

+ (NSArray<NSString *> *)filterNamesInCategory:(NSString *)category { return [self filterNamesInCategories:category ? @[category] : nil]; }

+ (NSArray<NSString *> *)filterNamesInCategories:(NSArray<NSString *> *)categories {
    NSMutableArray *names = [[CIFXFilter namesIn:categories ?: @[]] mutableCopy];
    @synchronized (Registered()) {
        [Registered() enumerateKeysAndObjectsUsingBlock:^(NSString *name, NSArray *entry, BOOL *stop) {
            id own = entry[1][kCIAttributeFilterCategories];
            NSSet *all = [NSSet setWithArray:[own isKindOfClass:NSArray.class] ? own : @[]];
            if ([[NSSet setWithArray:categories ?: @[]] isSubsetOfSet:all] && ![names containsObject:name]) [names addObject:name];
        }];
    }
    return [names sortedArrayUsingSelector:@selector(caseInsensitiveCompare:)];
}

+ (NSString *)localizedNameForFilterName:(NSString *)filterName { return [CIFXFilter named:filterName ?: @""].displayName; }
+ (NSString *)localizedDescriptionForFilterName:(NSString *)filterName { return [CIFXFilter named:filterName ?: @""].summary; }

+ (NSString *)localizedNameForCategory:(NSString *)category {
    return [category hasPrefix:@"CICategory"] ? [CIFXFilter words:[category substringFromIndex:10]] : category;
}

+ (NSURL *)localizedReferenceDocumentationForFilterName:(NSString *)filterName {
    return [CIFXFilter named:filterName ?: @""] ? [NSURL URLWithString:Documentation(filterName)] : nil;
}

#pragma mark XMP

/// The filters that a file's XMP lists by name with their numbers.
static BOOL IsListed(NSString *name) {
    return [name isEqual:@"CIExposureAdjust"] || [name isEqual:@"CISepiaTone"] || [name hasPrefix:@"CIPhotoEffect"];
}

+ (NSData *)serializedXMPFromFilters:(NSArray<CIFilter *> *)filters inputImageExtent:(CGRect)extent {
    CGMutableImageMetadataRef metadata = CGImageMetadataCreateMutable();
    CFStringRef space = CFSTR("http://ns.apple.com/adjustment-settings/1.0/"), prefix = CFSTR("aas");
    CGImageMetadataRegisterNamespaceForPrefix(metadata, space, prefix, NULL);
    NSMutableArray *list = [NSMutableArray array];
    for (CIFilter *filter in filters) {
        NSString *name = State(filter).filter.name;
        if (!IsListed(name)) continue;
        NSMutableString *line = [name mutableCopy];
        for (NSString *key in filter.inputKeys) {
            id value = [filter valueForKey:key];
            if ([value isKindOfClass:NSNumber.class]) [line appendFormat:@",%@=%@", [key substringFromIndex:5], value];
        }
        [list addObject:line];
    }
    if (list.count) {
        CGImageMetadataTagRef tag = CGImageMetadataTagCreate(space, prefix, CFSTR("Filters"), kCGImageMetadataTypeArrayOrdered, (__bridge CFTypeRef)list);
        CGImageMetadataSetTagWithPath(metadata, NULL, CFSTR("aas:Filters"), tag);
        CFRelease(tag);
    }
    NSData *data = CFBridgingRelease(CGImageMetadataCreateXMPData(metadata, NULL));
    CFRelease(metadata);
    return data;
}

+ (NSArray<CIFilter *> *)filterArrayFromSerializedXMP:(NSData *)xmpData inputImageExtent:(CGRect)extent error:(NSError **)outError {
    NSMutableArray *filters = [NSMutableArray array];
    CGImageMetadataRef metadata = xmpData ? CGImageMetadataCreateFromXMPData((__bridge CFDataRef)xmpData) : NULL;
    if (!metadata) return filters;
    CGImageMetadataTagRef tag = CGImageMetadataCopyTagWithPath(metadata, NULL, CFSTR("aas:Filters"));
    NSArray *list = tag ? CFBridgingRelease(CGImageMetadataTagCopyValue(tag)) : nil;
    for (id item in [list isKindOfClass:NSArray.class] ? list : @[]) {
        NSString *line = CFGetTypeID((__bridge CFTypeRef)item) == CGImageMetadataTagGetTypeID() ? CFBridgingRelease(CGImageMetadataTagCopyValue((__bridge CGImageMetadataTagRef)item)) : item;
        if (![line isKindOfClass:NSString.class]) continue;
        NSArray<NSString *> *parts = [line componentsSeparatedByString:@","];
        CIFilter *filter = IsListed(parts[0]) ? [CIFilter cifxFilter:parts[0]] : nil;
        if (!filter) continue;
        for (NSString *part in [parts subarrayWithRange:NSMakeRange(1, parts.count - 1)]) {
            NSArray<NSString *> *pair = [part componentsSeparatedByString:@"="];
            NSString *key = [@"input" stringByAppendingString:pair[0]];
            if (pair.count == 2 && Input(filter, key)) [filter setValue:@(pair[1].doubleValue) forKey:key];
        }
        [filters addObject:filter];
    }
    if (tag) CFRelease(tag);
    CFRelease(metadata);
    return filters;
}

@end

@implementation CIFilter (CIRAWFilter)

// No raw format is decoded here.
+ (CIFilter *)filterWithImageURL:(NSURL *)url options:(NSDictionary<CIRAWFilterOption, id> *)options { return nil; }
+ (CIFilter *)filterWithImageData:(NSData *)data options:(NSDictionary<CIRAWFilterOption, id> *)options { return nil; }
+ (CIFilter *)filterWithCVPixelBuffer:(CVPixelBufferRef)pixelBuffer properties:(NSDictionary *)properties options:(NSDictionary<CIRAWFilterOption, id> *)options { return nil; }
+ (NSArray<NSString *> *)supportedRawCameraModels { return @[]; }

@end
