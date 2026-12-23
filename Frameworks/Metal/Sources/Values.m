// Copying, comparing and resetting objects that only keep values, by their instance variables.
#import "Internal.h"

/// Calls the block for each instance variable that Metal's classes added to an object.
static void EachVariable(id object, void (^NS_NOESCAPE block)(Ivar variable, const char *type, size_t size)) {
    for (Class class = object_getClass(object); class && class != NSObject.class; class = class_getSuperclass(class)) {
        unsigned count = 0;
        Ivar *variables = class_copyIvarList(class, &count);
        for (unsigned index = 0; index < count; index++) {
            const char *type = ivar_getTypeEncoding(variables[index]);
            NSUInteger size = 0;
            NSGetSizeAndAlignment(type, &size, NULL);
            block(variables[index], type, size);
        }
        free(variables);
    }
}

static void *Address(id object, Ivar variable) { return (char *)(__bridge void *)object + ivar_getOffset(variable); }

static NSDictionary *Elements(id object) {
    return [object respondsToSelector:@selector(_metalElements)] ? [object _metalElements] : nil;
}

/// A value for another object to have. Descriptors are copied, and the arrays of them with their elements.
static id Kept(id value) {
    if ([value isKindOfClass:NSMutableDictionary.class]) {
        NSMutableDictionary *copy = [NSMutableDictionary dictionary];
        [value enumerateKeysAndObjectsUsingBlock:^(id key, id element, BOOL *stop) { copy[key] = Kept(element); }];
        return copy;
    }
    if (Elements(value)) return MTLValueCopy(value);
    return [value conformsToProtocol:@protocol(NSCopying)] ? [value copy] : value;
}

static void Assign(id object, id source, BOOL copies) {
    EachVariable(object, ^(Ivar variable, const char *type, size_t size) {
        if (*type != '@') { memcpy(Address(object, variable), Address(source, variable), size); return; }
        id value = object_getIvar(source, variable);
        object_setIvarWithStrongDefault(object, variable, copies ? Kept(value) : value);
    });
}

id MTLValueCopy(id object) {
    id copy = [[[object class] alloc] init];
    Assign(copy, object, YES);
    return copy;
}

void MTLValueReset(id object) { Assign(object, [[[object class] alloc] init], NO); }

static BOOL SameElements(NSDictionary *elements, NSDictionary *others) {
    // An element that was only looked at is like one that was not.
    NSMutableSet *indexes = [NSMutableSet setWithArray:elements.allKeys];
    [indexes addObjectsFromArray:others.allKeys];
    for (NSNumber *index in indexes) {
        id element = elements[index], another = others[index];
        if (![element ?: [[another class] new] isEqual:another ?: [[element class] new]]) return NO;
    }
    return YES;
}

static BOOL Same(id value, id other) {
    if (value == other || [value isEqual:other]) return YES;
    // Not all of the arrays of descriptors say that they are equal, but what has them does.
    return Elements(value) && Elements(other) && SameElements(Elements(value), Elements(other));
}

BOOL MTLValueEqual(id object, id other) {
    if (object == other) return YES;
    if (!other || object_getClass(object) != object_getClass(other)) return NO;
    if (Elements(object)) return SameElements(Elements(object), Elements(other));
    __block BOOL equal = YES;
    EachVariable(object, ^(Ivar variable, const char *type, size_t size) {
        if (!equal) return;
        equal = *type == '@' ? Same(object_getIvar(object, variable), object_getIvar(other, variable))
                             : !memcmp(Address(object, variable), Address(other, variable), size);
    });
    return equal;
}

NSUInteger MTLValueHash(id object) {
    __block NSUInteger hash = 5381;
    if (Elements(object)) return hash;
    EachVariable(object, ^(Ivar variable, const char *type, size_t size) {
        if (*type == '@') {
            id value = object_getIvar(object, variable);
            hash = hash * 33 + (Elements(value) ? 1 : [value hash]);
            return;
        }
        const unsigned char *bytes = Address(object, variable);
        for (size_t index = 0; index < size; index++) hash = hash * 33 + bytes[index];
    });
    return hash;
}

void MTLCheckIndex(id object, SEL selector, NSUInteger index, NSUInteger limit) {
    if (index < limit) return;
    [NSException raise:NSRangeException format:@"-[%@ %@]: index %lu is past the %lu there are", [object class], NSStringFromSelector(selector), index, limit];
}
