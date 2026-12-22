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

/// A value that an archive takes: structs as their bytes, Core Graphics' colors and images as AppKit's. Nil for others.
static id Boxed(id value) {
    if (IsStruct(value)) {
        NSUInteger size = 0;
        NSGetSizeAndAlignment([value objCType], &size, NULL);
        NSMutableData *data = [NSMutableData dataWithLength:size];
        [value getValue:data.mutableBytes size:size];
        return @{@"scnx.type": @([value objCType]), @"scnx.bytes": data};
    }
    if ([value isKindOfClass:[NSArray class]]) {
        NSMutableArray *boxed = [NSMutableArray array];
        for (id item in value) { id made = Boxed(item); if (made) [boxed addObject:made]; }
        return boxed;
    }
    if ([value isKindOfClass:[NSDictionary class]]) {
        NSMutableDictionary *boxed = [NSMutableDictionary dictionary];
        for (id key in value) { id made = Boxed(value[key]); if (made) boxed[key] = made; }
        return boxed;
    }
    CFTypeID type = CFGetTypeID((__bridge CFTypeRef)value);
    if (type == CGColorGetTypeID()) return [NSColor colorWithCGColor:(__bridge CGColorRef)value];
    if (type == CGImageGetTypeID()) return [[NSImage alloc] initWithCGImage:(__bridge CGImageRef)value size:NSZeroSize];
    return [value conformsToProtocol:@protocol(NSCoding)] ? value : nil;
}

static id Unboxed(id value) {
    if ([value isKindOfClass:[NSArray class]]) {
        NSMutableArray *items = [NSMutableArray array];
        for (id item in value) [items addObject:Unboxed(item)];
        return items;
    }
    if (![value isKindOfClass:[NSDictionary class]]) return value;
    NSString *type = value[@"scnx.type"];
    NSData *bytes = value[@"scnx.bytes"];
    if ([type isKindOfClass:[NSString class]] && [bytes isKindOfClass:[NSData class]]) {
        // Only the framework's own structs, and only whole.
        for (NSValue *known in @[SCNXValue(SCNVector3Zero), SCNXValue(SCNVector4Zero), SCNXValue(SCNMatrix4Identity), [NSValue valueWithPoint:NSZeroPoint],
                                 [NSValue valueWithSize:NSZeroSize], [NSValue valueWithRect:NSZeroRect], [NSValue valueWithRange:NSMakeRange(0, 0)]]) {
            NSUInteger size = 0;
            NSGetSizeAndAlignment(known.objCType, &size, NULL);
            if (strcmp(known.objCType, type.UTF8String) == 0 && size == bytes.length) return [NSValue valueWithBytes:bytes.bytes objCType:known.objCType];
        }
        return @0;
    }
    NSMutableDictionary *items = [NSMutableDictionary dictionary];
    for (id key in value) items[key] = Unboxed(value[key]);
    return items;
}

void SCNXEncodeState(id object, NSCoder *coder) {
    for (NSString *name in StoredNames([object class])) {
        id value = [object valueForKey:name];
        Ivar ivar = class_getInstanceVariable([object class], name.UTF8String);
        const char *type = ivar ? ivar_getTypeEncoding(ivar) : "@";
        if (!value || !type || !*type) continue;
        id boxed = Boxed(value);
        if (boxed) [coder encodeObject:boxed forKey:[name substringFromIndex:1]];
    }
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
        for (NSString *name in @[@"Node", @"ReferenceNode", @"Geometry", @"GeometrySource", @"GeometryElement", @"GeometryTessellator", @"Plane", @"Box",
                                 @"Pyramid", @"Sphere", @"Cylinder", @"Cone", @"Tube", @"Capsule", @"Torus", @"Floor", @"Text", @"Shape", @"Material",
                                 @"MaterialProperty", @"Light", @"Camera", @"Constraint", @"LookAtConstraint", @"BillboardConstraint", @"IKConstraint",
                                 @"DistanceConstraint", @"ReplicatorConstraint", @"AccelerationConstraint", @"SliderConstraint", @"TransformConstraint",
                                 @"AvoidOccluderConstraint", @"Skinner", @"Morpher", @"LevelOfDetail", @"Program", @"Technique", @"TimingFunction",
                                 @"Animation", @"AnimationPlayer", @"Action", @"AudioSource", @"ParticleSystem", @"ParticlePropertyController",
                                 @"PhysicsBody", @"PhysicsShape", @"PhysicsField", @"PhysicsWorld", @"PhysicsBehavior", @"PhysicsHingeJoint",
                                 @"PhysicsBallSocketJoint", @"PhysicsSliderJoint", @"PhysicsConeTwistJoint", @"PhysicsVehicle", @"PhysicsVehicleWheel",
                                 @"Scene"]) {
            Class cls = objc_getClass([@"SCN" stringByAppendingString:name].UTF8String);
            if (cls) [found addObject:cls];
        }
        classes = found;
    });
    return classes;
}

void SCNXDecodeState(id object, NSCoder *coder) {
    for (NSString *name in StoredNames([object class])) {
        NSString *key = [name substringFromIndex:1];
        if (![coder containsValueForKey:key]) continue;
        id value = Unboxed([coder decodeObjectOfClasses:ArchivedClasses() forKey:key]);
        Ivar ivar = class_getInstanceVariable([object class], name.UTF8String);
        const char *type = ivar ? ivar_getTypeEncoding(ivar) : NULL;
        if (!value || !type) continue;
        // An archive of another make may hold another kind of value under the key.
        if (type[0] == '@') {
            NSString *wanted = strlen(type) > 3 && type[1] == '"' && type[2] != '<' ? [[NSString alloc] initWithBytes:type + 2 length:strcspn(type + 2, "\"<") encoding:NSUTF8StringEncoding] : nil;
            Class cls = wanted ? NSClassFromString(wanted) : Nil;
            if (cls && ![value isKindOfClass:cls]) continue;
        } else if (type[0] == '{' ? !IsStruct(value) || strcmp([value objCType], type) != 0 : ![value isKindOfClass:[NSNumber class]]) {
            continue;
        }
        [object setValue:value forKey:name];
    }
}
