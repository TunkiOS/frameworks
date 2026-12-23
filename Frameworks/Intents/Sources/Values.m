#import "Values.h"
#import <objc/runtime.h>

/// Calls a block with each instance variable that holds an object or a number, by its name without the underscore. Those of an
/// app's subclasses are among them.
static void EachValue(id object, void (^block)(NSString *name, Ivar ivar, const char *type)) {
    NSMutableArray<Class> *classes = [NSMutableArray array];
    for (Class class = object_getClass(object); class && class != NSObject.class; class = class_getSuperclass(class)) [classes insertObject:class atIndex:0];
    for (Class class in classes) {
        unsigned count = 0;
        Ivar *ivars = class_copyIvarList(class, &count);
        for (unsigned index = 0; index < count; index++) {
            const char *name = ivar_getName(ivars[index]), *type = ivar_getTypeEncoding(ivars[index]);
            // Blocks are @?, and have no values to compare.
            if (strchr("@dBcqQ", type[0]) && type[0] && strcmp(type, "@?") != 0) block(@(name + (name[0] == '_')), ivars[index], type);
        }
        free(ivars);
    }
}

static void *Place(id object, Ivar ivar) { return (uint8_t *)(__bridge void *)object + ivar_getOffset(ivar); }

/// The object in an instance variable, or its number as one.
static id Value(id object, Ivar ivar, const char *type) {
    void *place = Place(object, ivar);
    switch (type[0]) {
    case '@': return object_getIvar(object, ivar);
    case 'd': return @(*(double *)place);
    case 'B': case 'c': return @(*(BOOL *)place);
    default: return @(*(NSInteger *)place);
    }
}

static void SetValue(id object, Ivar ivar, const char *type, id value) {
    void *place = Place(object, ivar);
    switch (type[0]) {
    case '@': object_setIvar(object, ivar, value); break;
    case 'd': *(double *)place = [value doubleValue]; break;
    case 'B': case 'c': *(BOOL *)place = [value boolValue]; break;
    default: *(NSInteger *)place = [value integerValue]; break;
    }
}

id INCopyValues(id object) {
    id copy = [[object_getClass(object) alloc] init];
    @synchronized(object) {
        EachValue(object, ^(NSString *name, Ivar ivar, const char *type) { SetValue(copy, ivar, type, Value(object, ivar, type)); });
    }
    return copy;
}

BOOL INSameValues(id one, id other) {
    if (one == other) return YES;
    if (object_getClass(one) != object_getClass(other)) return NO;
    __block BOOL isSame = YES;
    EachValue(one, ^(NSString *name, Ivar ivar, const char *type) {
        id value = Value(one, ivar, type), otherValue = Value(other, ivar, type);
        if (value != otherValue && ![value isEqual:otherValue]) isSame = NO;
    });
    return isSame;
}

NSUInteger INHashValues(id object) {
    __block NSUInteger hash = 0;
    EachValue(object, ^(NSString *name, Ivar ivar, const char *type) { hash = hash * 31 + [Value(object, ivar, type) hash]; });
    return hash;
}

NSString *INDescribeValues(id object) {
    NSMutableString *text = [NSMutableString stringWithFormat:@"<%@: %p> {\n", object_getClass(object), object];
    EachValue(object, ^(NSString *name, Ivar ivar, const char *type) {
        NSString *value = [Value(object, ivar, type) description] ?: @"<null>";
        [text appendFormat:@"    %@ = %@;\n", name, [value stringByReplacingOccurrencesOfString:@"\n" withString:@"\n    "]];
    });
    [text appendString:@"}"];
    return text;
}

/// What an archive may have in it: these classes, and the ones that the values are of.
static NSSet<Class> *ArchivedClasses(void) {
    static NSSet *classes;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        classes = [NSSet setWithObjects:NSArray.class, NSDictionary.class, NSString.class, NSNumber.class, NSDecimalNumber.class, NSDate.class, NSURL.class,
                                        NSData.class, NSUUID.class, NSDateComponents.class, NSDateInterval.class, NSPersonNameComponents.class, NSMeasurement.class,
                                        NSUnit.class, CLPlacemark.class, INIntent.class, INIntentResponse.class, INPerson.class, INPersonHandle.class,
                                        INSpeakableString.class, INObject.class, INObjectSection.class, INImage.class, INFile.class, INCallRecord.class,
                                        INReservation.class, INReservationAction.class, INSendMessageAttachment.class, INCurrencyAmount.class, INPaymentMethod.class,
                                        INDateComponentsRange.class, INShortcut.class, INIntentDonationMetadata.class, nil];
    });
    return classes;
}

void INEncodeValues(id object, NSCoder *coder) {
    EachValue(object, ^(NSString *name, Ivar ivar, const char *type) {
        id value = Value(object, ivar, type);
        if ([value conformsToProtocol:@protocol(NSSecureCoding)]) [coder encodeObject:value forKey:name];
    });
}

void INDecodeValues(id object, NSCoder *coder) {
    EachValue(object, ^(NSString *name, Ivar ivar, const char *type) {
        NSSet *classes = ArchivedClasses();
        // An object's encoding is @ and its class in quotes.
        Class class = type[0] == '@' && type[1] == '"' ? NSClassFromString([@(type + 2) componentsSeparatedByString:@"\""].firstObject) : Nil;
        if (class) classes = [classes setByAddingObject:class];
        id value = [coder decodeObjectOfClasses:classes forKey:name];
        if (value && (type[0] == '@' ? !class || [value isKindOfClass:class] : [value isKindOfClass:NSNumber.class])) SetValue(object, ivar, type, value);
    });
}

BOOL INResolveProperty(Class class, Class base, SEL selector) {
    NSString *wanted = NSStringFromSelector(selector);
    for (Class owner = class; owner && owner != base; owner = class_getSuperclass(owner)) {
        unsigned count = 0;
        objc_property_t *properties = class_copyPropertyList(owner, &count);
        BOOL isAdded = NO;
        for (unsigned index = 0; index < count && !isAdded; index++) {
            NSString *name = @(property_getName(properties[index]));
            NSArray *property = INReadProperty(name, @(property_getAttributes(properties[index]) ?: ""));
            BOOL isGetter = [property[0] isEqual:wanted];
            if (!property || (!isGetter && ![property[1] isEqual:wanted])) continue;
            id method;
            const char *type;
// A method that gives or takes a value, which is kept as an object.
#define METHOD(kind, letter, read, box) \
    type = isGetter ? letter "@:" : "v@:" letter; \
    method = isGetter ? (id)^kind(id<INKeepsValues> self) { id value = [self keptValueOf:name]; return read; } \
                      : (id)^(id<INKeepsValues> self, kind value) { [self keepValue:box of:name]; }; \
    break
            switch ((INPropertyKind)[property[2] integerValue]) {
            case INPropertyObject: { METHOD(id, "@", value, value); }
            case INPropertyInteger: { METHOD(NSInteger, "q", [value integerValue], @(value)); }
            case INPropertyBoolean: { METHOD(BOOL, "B", [value boolValue], @(value)); }
            case INPropertyDouble: { METHOD(double, "d", [value doubleValue], @(value)); }
            case INPropertyFloat: { METHOD(float, "f", [value floatValue], @(value)); }
            }
#undef METHOD
            isAdded = class_addMethod(owner, selector, imp_implementationWithBlock(method), type);
        }
        free(properties);
        if (isAdded) return YES;
    }
    return NO;
}
