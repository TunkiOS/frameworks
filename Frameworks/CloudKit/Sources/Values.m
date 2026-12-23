#import "Values.h"
#import <objc/runtime.h>

/// Calls a block with each instance variable that holds an object or a number, by its name without the underscore.
static void EachValue(id object, void (^block)(NSString *name, Ivar ivar, const char *type)) {
    NSMutableArray<Class> *classes = [NSMutableArray array];
    for (Class class = object_getClass(object); class && class != NSObject.class; class = class_getSuperclass(class)) [classes insertObject:class atIndex:0];
    for (Class class in classes) {
        unsigned count = 0;
        Ivar *ivars = class_copyIvarList(class, &count);
        for (unsigned index = 0; index < count; index++) {
            const char *name = ivar_getName(ivars[index]), *type = ivar_getTypeEncoding(ivars[index]);
            // Blocks are @?, and have no values to compare.
            if (type[0] && strchr("@dBcqQ", type[0]) && strcmp(type, "@?") != 0) block(@(name + (name[0] == '_')), ivars[index], type);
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
    case '@': object_setIvarWithStrongDefault(object, ivar, value); break;
    case 'd': *(double *)place = [value doubleValue]; break;
    case 'B': case 'c': *(BOOL *)place = [value boolValue]; break;
    default: *(NSInteger *)place = [value integerValue]; break;
    }
}

id CKCopyValues(id object) {
    // The values are all there is to set up, and some classes have no init of their own.
    id copy = [object_getClass(object) alloc];
    EachValue(object, ^(NSString *name, Ivar ivar, const char *type) { SetValue(copy, ivar, type, Value(object, ivar, type)); });
    return copy;
}

BOOL CKSameValues(id one, id other) {
    if (one == other) return YES;
    if (object_getClass(one) != object_getClass(other)) return NO;
    __block BOOL isSame = YES;
    EachValue(one, ^(NSString *name, Ivar ivar, const char *type) {
        id value = Value(one, ivar, type), otherValue = Value(other, ivar, type);
        if (value != otherValue && ![value isEqual:otherValue]) isSame = NO;
    });
    return isSame;
}

NSUInteger CKHashValues(id object) {
    __block NSUInteger hash = 0;
    EachValue(object, ^(NSString *name, Ivar ivar, const char *type) { hash = hash * 31 + [Value(object, ivar, type) hash]; });
    return hash;
}

NSString *CKDescribeValues(id object) {
    NSMutableArray<NSString *> *values = [NSMutableArray array];
    EachValue(object, ^(NSString *name, Ivar ivar, const char *type) {
        id value = Value(object, ivar, type);
        if (value) [values addObject:[NSString stringWithFormat:@"%@=%@", name, value]];
    });
    return [NSString stringWithFormat:@"<%@: %p; %@>", object_getClass(object), object, [values componentsJoinedByString:@", "]];
}

NSSet<Class> *CKArchivedClasses(void) {
    static NSSet *classes;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        classes = [NSSet setWithObjects:NSArray.class, NSDictionary.class, NSSet.class, NSString.class, NSNumber.class, NSDate.class, NSURL.class, NSData.class,
                                        NSPersonNameComponents.class, NSPredicate.class, NSSortDescriptor.class, CLLocation.class, CKRecordZoneID.class,
                                        CKRecordID.class, CKReference.class, CKAsset.class, CKShareParticipant.class, CKUserIdentity.class,
                                        CKUserIdentityLookupInfo.class, CKNotificationInfo.class, CKServerChangeToken.class, nil];
    });
    return classes;
}

void CKEncodeValues(id object, NSCoder *coder) {
    EachValue(object, ^(NSString *name, Ivar ivar, const char *type) {
        id value = Value(object, ivar, type);
        if ([value conformsToProtocol:@protocol(NSSecureCoding)]) [coder encodeObject:value forKey:name];
    });
}

void CKDecodeValues(id object, NSCoder *coder) {
    EachValue(object, ^(NSString *name, Ivar ivar, const char *type) {
        NSSet *classes = CKArchivedClasses();
        // An object's encoding is @ and its class in quotes.
        Class class = type[0] == '@' && type[1] == '"' ? NSClassFromString([@(type + 2) componentsSeparatedByString:@"\""].firstObject) : Nil;
        if (class) classes = [classes setByAddingObject:class];
        id value = [coder decodeObjectOfClasses:classes forKey:name];
        if (value && (type[0] == '@' ? !class || [value isKindOfClass:class] : [value isKindOfClass:NSNumber.class])) SetValue(object, ivar, type, value);
    });
}

void CKCheckName(NSString *name, NSString *label, CKNameRule rule) {
    NSString *problem = CKNameProblem(name, label, rule);
    if (problem) [NSException raise:rule == CKNameField ? NSInvalidArgumentException : @"CKException" format:@"%@", problem];
}

NSError *CKFailure(CKErrorCode code) {
    return [NSError errorWithDomain:CKErrorDomain code:code userInfo:@{NSLocalizedDescriptionKey: CKFailureReason(code) ?: @""}];
}
