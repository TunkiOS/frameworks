// Copies and archives objects by their properties.
#import "Internal.h"

/// The instance variables behind a class's properties, and its superclasses' up to NSObject. Weak ones are left out.
static NSArray<NSString *> *StoredNames(Class cls) {
    static NSMutableDictionary<Class, NSArray *> *known;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ known = [NSMutableDictionary new]; });
    @synchronized (known) {
        NSArray *names = known[(id)cls];
        if (names) return names;
        NSMutableArray *found = [NSMutableArray array];
        for (Class c = cls; c && c != [NSObject class]; c = class_getSuperclass(c)) {
            unsigned count = 0;
            objc_property_t *properties = class_copyPropertyList(c, &count);
            for (unsigned i = 0; i < count; i++) {
                char *variable = property_copyAttributeValue(properties[i], "V"), *weak = property_copyAttributeValue(properties[i], "W");
                char *type = property_copyAttributeValue(properties[i], "T");
                char *strong = property_copyAttributeValue(properties[i], "&"), *copied = property_copyAttributeValue(properties[i], "C");
                char *readonly = property_copyAttributeValue(properties[i], "R");
                BOOL isObject = type && type[0] == '@', isOwned = strong || copied || readonly;
                // Blocks, and objects that aren't owned (delegates), belong to the program. Simd's vectors have no encoding.
                if (variable && !weak && type && *type && !(isObject && !isOwned) && strcmp(type, "@?") != 0 && strncmp(variable, "_scnx", 5) != 0) [found addObject:@(variable)];
                free(variable); free(weak); free(type); free(strong); free(copied); free(readonly);
            }
            free(properties);
        }
        known[(id)cls] = found;
        return found;
    }
}

void SCNXCopyState(id from, id to) {
    for (NSString *name in StoredNames([from class])) {
        id value = [from valueForKey:name];
        [to setValue:value forKey:name];
    }
}

static BOOL IsStruct(id value) { return [value isKindOfClass:[NSValue class]] && ![value isKindOfClass:[NSNumber class]]; }

static BOOL IsArchivable(id value) {
    CFTypeID type = CFGetTypeID((__bridge CFTypeRef)value);
    return type == CGColorGetTypeID() || type == CGImageGetTypeID() || [value conformsToProtocol:@protocol(NSCoding)];
}

/// Writes a value under a key. Collections are written item by item, each under a key of its own, since an unarchiver refuses collections that
/// are nested too deep, and structs as their bytes, since Foundation's coders don't take SceneKit's.
static void EncodeValue(NSCoder *coder, id value, NSString *key) {
    #define PART(name) [key stringByAppendingString:name]
    if (IsStruct(value)) {
        NSUInteger size = 0;
        NSGetSizeAndAlignment([value objCType], &size, NULL);
        NSMutableData *data = [NSMutableData dataWithLength:size];
        [value getValue:data.mutableBytes size:size];
        [coder encodeObject:@([value objCType]) forKey:PART(@".type")];
        [coder encodeObject:data forKey:PART(@".bytes")];
    } else if ([value isKindOfClass:[NSArray class]]) {
        value = [value filteredArrayUsingPredicate:[NSPredicate predicateWithBlock:^BOOL(id item, NSDictionary *bindings) { return IsArchivable(item); }]];
        [coder encodeInteger:[value count] forKey:PART(@".count")];
        [value enumerateObjectsUsingBlock:^(id item, NSUInteger index, BOOL *stop) {
            EncodeValue(coder, item, [NSString stringWithFormat:@"%@.%lu", key, (unsigned long)index]);
        }];
    } else if ([value isKindOfClass:[NSDictionary class]]) {
        NSArray *keys = [[value keysOfEntriesPassingTest:^BOOL(id each, id item, BOOL *stop) { return IsArchivable(each) && IsArchivable(item); }] allObjects];
        EncodeValue(coder, keys, PART(@".keys"));
        EncodeValue(coder, [value objectsForKeys:keys notFoundMarker:NSNull.null], PART(@".values"));
    } else {
        CFTypeID type = CFGetTypeID((__bridge CFTypeRef)value);
        if (type == CGColorGetTypeID()) value = [NSColor colorWithCGColor:(__bridge CGColorRef)value];
        else if (type == CGImageGetTypeID()) value = [[NSImage alloc] initWithCGImage:(__bridge CGImageRef)value size:NSZeroSize];
        if ([value conformsToProtocol:@protocol(NSCoding)]) [coder encodeObject:value forKey:key];
    }
}

void SCNXEncodeState(id object, NSCoder *coder) {
    for (NSString *name in StoredNames([object class])) {
        id value = [object valueForKey:name];
        if (value) EncodeValue(coder, value, [name substringFromIndex:1]);
    }
}

/// The classes of ours that archives hold, by reference: another library of the same names may be in the process.
static NSArray<Class> *OwnClasses(void) {
    return @[
        [SCNNode class], [SCNReferenceNode class], [SCNGeometry class], [SCNGeometrySource class], [SCNGeometryElement class],
        [SCNGeometryTessellator class], [SCNPlane class], [SCNBox class], [SCNPyramid class], [SCNSphere class],
        [SCNCylinder class], [SCNCone class], [SCNTube class], [SCNCapsule class], [SCNTorus class], [SCNFloor class],
        [SCNText class], [SCNShape class], [SCNMaterial class], [SCNMaterialProperty class], [SCNLight class],
        [SCNCamera class], [SCNConstraint class], [SCNLookAtConstraint class], [SCNBillboardConstraint class],
        [SCNIKConstraint class], [SCNDistanceConstraint class], [SCNReplicatorConstraint class],
        [SCNAccelerationConstraint class], [SCNSliderConstraint class], [SCNTransformConstraint class],
        [SCNAvoidOccluderConstraint class], [SCNSkinner class], [SCNMorpher class], [SCNLevelOfDetail class],
        [SCNProgram class], [SCNTechnique class], [SCNTimingFunction class], [SCNAnimation class], [SCNAnimationPlayer class],
        [SCNAction class], [SCNAudioSource class], [SCNParticleSystem class], [SCNParticlePropertyController class],
        [SCNPhysicsBody class], [SCNPhysicsShape class], [SCNPhysicsField class], [SCNPhysicsWorld class],
        [SCNPhysicsBehavior class], [SCNPhysicsHingeJoint class], [SCNPhysicsBallSocketJoint class],
        [SCNPhysicsSliderJoint class], [SCNPhysicsConeTwistJoint class], [SCNPhysicsVehicle class],
        [SCNPhysicsVehicleWheel class], [SCNScene class],
    ];
}
static NSSet<Class> *ArchivedClasses(void) {
    static NSSet *classes;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        NSMutableSet *found = [NSMutableSet setWithArray:@[
            [NSString class], [NSNumber class], [NSValue class], [NSData class], [NSDate class], [NSArray class], [NSDictionary class], [NSSet class],
            [NSURL class], [NSColor class], [NSImage class], [NSFont class], [NSBezierPath class], [NSAttributedString class], [CAAnimation class],
            [CABasicAnimation class], [CAKeyframeAnimation class], [CAAnimationGroup class], [CAMediaTimingFunction class], [NSUUID class],
        ]];
        [found addObjectsFromArray:OwnClasses()];
        classes = found;
    });
    return classes;
}

/// The value EncodeValue wrote under a key; nil if there is none.
static id DecodeValue(NSCoder *coder, NSString *key) {
    if ([coder containsValueForKey:PART(@".type")]) {
        NSString *type = [coder decodeObjectOfClass:[NSString class] forKey:PART(@".type")];
        NSData *bytes = [coder decodeObjectOfClass:[NSData class] forKey:PART(@".bytes")];
        // Only the framework's own structs, and only whole.
        for (NSValue *known in @[SCNXValue(SCNVector3Zero), SCNXValue(SCNVector4Zero), SCNXValue(SCNMatrix4Identity), [NSValue valueWithPoint:NSZeroPoint],
                                 [NSValue valueWithSize:NSZeroSize], [NSValue valueWithRect:NSZeroRect], [NSValue valueWithRange:NSMakeRange(0, 0)]]) {
            NSUInteger size = 0;
            NSGetSizeAndAlignment(known.objCType, &size, NULL);
            if (type && strcmp(known.objCType, type.UTF8String) == 0 && size == bytes.length) return [NSValue valueWithBytes:bytes.bytes objCType:known.objCType];
        }
        return nil;
    }
    if ([coder containsValueForKey:PART(@".count")]) {
        NSInteger count = [coder decodeIntegerForKey:PART(@".count")];
        NSMutableArray *items = [NSMutableArray array];
        for (NSInteger index = 0; index < count && items.count == (NSUInteger)index; index++) {
            id item = DecodeValue(coder, [NSString stringWithFormat:@"%@.%ld", key, (long)index]);
            if (item) [items addObject:item];
        }
        return items;
    }
    NSString *keysKey = PART(@".keys");
    if ([coder containsValueForKey:[keysKey stringByAppendingString:@".count"]]) {
        NSArray *keys = DecodeValue(coder, keysKey), *values = DecodeValue(coder, PART(@".values"));
        return keys.count == values.count ? [NSMutableDictionary dictionaryWithObjects:values forKeys:keys] : nil;
    }
    return [coder containsValueForKey:key] ? [coder decodeObjectOfClasses:ArchivedClasses() forKey:key] : nil;
}

void SCNXDecodeState(id object, NSCoder *coder) {
    for (NSString *name in StoredNames([object class])) {
        id value = DecodeValue(coder, [name substringFromIndex:1]);
        Ivar ivar = class_getInstanceVariable([object class], name.UTF8String);
        const char *type = ivar ? ivar_getTypeEncoding(ivar) : NULL;
        if (!value || !type) continue;
        // An archive of another make may hold another kind of value under the key.
        if (type[0] == '@') {
            NSString *wanted = strlen(type) > 3 && type[1] == '"' && type[2] != '<' ? [[NSString alloc] initWithBytes:type + 2 length:strcspn(type + 2, "\"<") encoding:NSUTF8StringEncoding] : nil;
            Class cls = Nil;
            for (Class own in OwnClasses()) if (wanted && !strcmp(class_getName(own), wanted.UTF8String)) cls = own;
            if (wanted && !cls) cls = NSClassFromString(wanted);
            if (cls && ![value isKindOfClass:cls]) continue;
        } else if (type[0] == '{' ? !IsStruct(value) || strcmp([value objCType], type) != 0 : ![value isKindOfClass:[NSNumber class]]) {
            continue;
        }
        [object setValue:value forKey:name];
    }
}

id SCNXUnarchive(NSData *data, Class cls) {
    NSKeyedUnarchiver *reader = data ? [[NSKeyedUnarchiver alloc] initForReadingFromData:data error:NULL] : nil;
    reader.decodingFailurePolicy = NSDecodingFailurePolicySetErrorAndReturn;
    for (Class own in OwnClasses()) [reader setClass:own forClassName:NSStringFromClass(own)];
    id object = [reader decodeObjectOfClass:cls forKey:NSKeyedArchiveRootObjectKey];
    return reader.error ? nil : object;
}
