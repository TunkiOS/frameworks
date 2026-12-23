#import "Fields.h"

static void ForEach(Fields fields, void (^body)(NSString *name, NSString *key, BOOL isOptional)) {
    for (NSString *field in fields) {
        BOOL isOptional = [field hasSuffix:@"?"];
        NSArray *parts = [(isOptional ? [field substringToIndex:field.length - 1] : field) componentsSeparatedByString:@"="];
        body(parts.firstObject, parts.lastObject, isOptional);
    }
}

id CopyFields(NSObject *object, Class type, Fields fields) {
    NSObject *copy = [(NSObject *)[type alloc] init];
    ForEach(fields, ^(NSString *name, NSString *key, BOOL isOptional) { [copy setValue:[object valueForKey:name] forKey:name]; });
    return copy;
}

BOOL HaveSameFields(NSObject *object, id other, Class type, Fields fields) {
    if (![other isKindOfClass:type]) return NO;
    __block BOOL isSame = YES;
    ForEach(fields, ^(NSString *name, NSString *key, BOOL isOptional) {
        id mine = [object valueForKey:name], theirs = [other valueForKey:name];
        isSame = isSame && (mine == theirs || [mine isEqual:theirs]);
    });
    return isSame;
}

NSUInteger HashFields(NSObject *object, Fields fields) {
    __block NSUInteger hash = 17;
    ForEach(fields, ^(NSString *name, NSString *key, BOOL isOptional) { hash = hash * 31 + [[object valueForKey:name] hash]; });
    return hash;
}

void EncodeFields(NSObject *object, NSCoder *coder, Fields fields) {
    ForEach(fields, ^(NSString *name, NSString *key, BOOL isOptional) {
        id value = [object valueForKey:name];
        if ([value isKindOfClass:NSNumber.class]) [coder encodeInteger:[value integerValue] forKey:key];
        else [coder encodeObject:value forKey:key];
    });
}

id DecodeFields(NSObject *object, NSCoder *coder, Fields fields, NSArray<Class> *classes) {
    NSSet *allowed = [[NSSet setWithObjects:NSString.class, NSData.class, NSArray.class, NSNumber.class, nil] setByAddingObjectsFromArray:classes];
    __block BOOL isComplete = YES;
    ForEach(fields, ^(NSString *name, NSString *key, BOOL isOptional) {
        // Only numbers have a value in an object that is still empty.
        if ([[object valueForKey:name] isKindOfClass:NSNumber.class]) {
            [object setValue:@([coder decodeIntegerForKey:key]) forKey:name];
            return;
        }
        id value = [coder decodeObjectOfClasses:allowed forKey:key];
        if (value) [object setValue:value forKey:name];
        else if (!isOptional) isComplete = NO;
    });
    return isComplete ? object : nil;
}
