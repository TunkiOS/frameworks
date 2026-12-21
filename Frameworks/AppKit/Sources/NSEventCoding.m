#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

// Archiving and copying of events. An event is written as its kind, time, window
// and flags, and the details of its kind, under the keys the system uses
// (observed by archiving events of each kind on macOS 27.0.1); reading one
// back, or copying one, makes a new event through the factory for its kind.

static BOOL isMouseButtonType(NSEventType type) {
    switch (type) {
    case NSEventTypeLeftMouseDown: case NSEventTypeLeftMouseUp: case NSEventTypeRightMouseDown: case NSEventTypeRightMouseUp:
    case NSEventTypeOtherMouseDown: case NSEventTypeOtherMouseUp: case NSEventTypeLeftMouseDragged:
    case NSEventTypeRightMouseDragged: case NSEventTypeOtherMouseDragged:
        return YES;
    default:
        return NO;
    }
}

static BOOL isOtherType(NSEventType type) {
    return type == NSEventTypeAppKitDefined || type == NSEventTypeSystemDefined || type == NSEventTypeApplicationDefined || type == NSEventTypePeriodic;
}

static BOOL isEnterExitType(NSEventType type) {
    return type == NSEventTypeMouseEntered || type == NSEventTypeMouseExited || type == NSEventTypeCursorUpdate;
}

// The event of the kind given with the details given, through the factory for the kind.
static NSEvent *makeEvent(NSEventType type, NSPoint location, NSEventModifierFlags flags, NSTimeInterval time, NSInteger windowNumber,
                          NSInteger number, NSInteger clicks, float pressure, NSString *keys, NSString *unmodifiedKeys, BOOL repeat,
                          unsigned short keyCode, short subtype, NSInteger data1, NSInteger data2, NSInteger trackingNumber, void *userData) {
    if (type == NSEventTypeMouseMoved || isMouseButtonType(type)) {
        return [NSEvent mouseEventWithType:type location:location modifierFlags:flags timestamp:time windowNumber:windowNumber context:nil
                               eventNumber:number clickCount:clicks pressure:pressure];
    }
    if (type == NSEventTypeKeyDown || type == NSEventTypeKeyUp || type == NSEventTypeFlagsChanged) {
        return [NSEvent keyEventWithType:type location:location modifierFlags:flags timestamp:time windowNumber:windowNumber context:nil
                              characters:keys ?: @"" charactersIgnoringModifiers:unmodifiedKeys ?: @"" isARepeat:repeat keyCode:keyCode];
    }
    if (isEnterExitType(type)) {
        return [NSEvent enterExitEventWithType:type location:location modifierFlags:flags timestamp:time windowNumber:windowNumber context:nil
                                   eventNumber:number trackingNumber:trackingNumber userData:userData];
    }
    return [NSEvent otherEventWithType:isOtherType(type) ? type : NSEventTypeApplicationDefined location:location modifierFlags:flags timestamp:time
                          windowNumber:windowNumber context:nil subtype:subtype data1:data1 data2:data2];
}

@implementation NSEvent (NSEventCoding)

- (void)encodeWithCoder:(NSCoder *)coder {
    NSEventType type = self.type;
    [coder encodeInteger:type forKey:@"NSType"];
    if (!NSEqualPoints(self.locationInWindow, NSZeroPoint) && type != NSEventTypeFlagsChanged) {
        [coder encodePoint:self.locationInWindow forKey:@"NSLocation"];
    }
    if (self.modifierFlags != 0) [coder encodeInteger:(NSInteger)self.modifierFlags forKey:@"NSModifierFlags"];
    [coder encodeDouble:self.timestamp forKey:@"NSTimestamp"];
    // The time in sixtieths of a second as well.
    [coder encodeInteger:(NSInteger)(self.timestamp * 60) forKey:@"NSWSTimestamp"];
    [coder encodeConditionalObject:self.window forKey:@"NSWindow"];
    [coder encodeInteger:self.windowNumber forKey:@"NSWindowNumber"];
    if (isMouseButtonType(type)) {
        [coder encodeInteger:self.eventNumber forKey:@"NSEventNumber"];
        [coder encodeInteger:self.clickCount forKey:@"NSClickCount"];
        if (self.pressure != 0) [coder encodeFloat:self.pressure forKey:@"NSPressure"];
    } else if (type == NSEventTypeKeyDown || type == NSEventTypeKeyUp) {
        [coder encodeObject:self.characters forKey:@"NSKeys"];
        [coder encodeObject:self.charactersIgnoringModifiers forKey:@"NSUnmodKeys"];
        [coder encodeInteger:self.keyCode forKey:@"NSKeyCode"];
        if (self.isARepeat) [coder encodeBool:YES forKey:@"NSIsARepeat"];
    } else if (isEnterExitType(type)) {
        [coder encodeInteger:self.eventNumber forKey:@"NSEventNumber"];
        [coder encodeInteger:self.trackingNumber forKey:@"NSTrackingNumber"];
        [coder encodeInteger:(NSInteger)self.userData forKey:@"NSUserData"];
    } else if (isOtherType(type)) {
        [coder encodeInteger:self.subtype forKey:@"NSSubtype"];
        [coder encodeInteger:self.data1 forKey:@"NSData1"];
        [coder encodeInteger:self.data2 forKey:@"NSData2"];
    }
}

// QUIRK: a modifier-change event's key code is not written, so it reads back as 0, as with the
// system (observed on macOS 27.0.1); pinned by EventDetailTests.
- (instancetype)initWithCoder:(NSCoder *)coder {
    NSEventType type = (NSEventType)[coder decodeIntegerForKey:@"NSType"];
    NSPoint location = [coder containsValueForKey:@"NSLocation"] ? [coder decodePointForKey:@"NSLocation"] : NSZeroPoint;
    NSString *keys = [coder decodeObjectOfClass:[NSString class] forKey:@"NSKeys"];
    NSString *unmodified = [coder decodeObjectOfClass:[NSString class] forKey:@"NSUnmodKeys"];
    return makeEvent(type, location, (NSEventModifierFlags)[coder decodeIntegerForKey:@"NSModifierFlags"],
                     [coder decodeDoubleForKey:@"NSTimestamp"], [coder decodeIntegerForKey:@"NSWindowNumber"],
                     [coder decodeIntegerForKey:@"NSEventNumber"], [coder decodeIntegerForKey:@"NSClickCount"],
                     [coder decodeFloatForKey:@"NSPressure"], keys, unmodified, [coder decodeBoolForKey:@"NSIsARepeat"],
                     (unsigned short)[coder decodeIntegerForKey:@"NSKeyCode"], (short)[coder decodeIntegerForKey:@"NSSubtype"],
                     [coder decodeIntegerForKey:@"NSData1"], [coder decodeIntegerForKey:@"NSData2"],
                     [coder decodeIntegerForKey:@"NSTrackingNumber"], (void *)[coder decodeIntegerForKey:@"NSUserData"]);
}

// QUIRK: a copy is a new event, not the same object (observed on macOS 27.0.1); pinned by EventDetailTests.
- (id)copyWithZone:(NSZone *)zone {
    NSEventType type = self.type;
    BOOL key = type == NSEventTypeKeyDown || type == NSEventTypeKeyUp;
    BOOL mouse = type == NSEventTypeMouseMoved || isMouseButtonType(type);
    BOOL enterExit = isEnterExitType(type);
    BOOL other = !key && !mouse && !enterExit && type != NSEventTypeFlagsChanged;
    return makeEvent(type, self.locationInWindow, self.modifierFlags, self.timestamp, self.windowNumber,
                     (mouse || enterExit) ? self.eventNumber : 0, mouse ? self.clickCount : 0, mouse ? self.pressure : 0,
                     key ? self.characters : nil, key ? self.charactersIgnoringModifiers : nil, key && self.isARepeat,
                     (key || type == NSEventTypeFlagsChanged) ? self.keyCode : 0, other ? self.subtype : 0,
                     other ? self.data1 : 0, other ? self.data2 : 0, enterExit ? self.trackingNumber : 0, enterExit ? self.userData : NULL);
}

// Archives name NSEvent rather than the class the event was made as.
- (Class)classForCoder {
    return [NSEvent class];
}

+ (NSEvent *)eventWithEventRef:(const void *)eventRef {
    return nil;
}

@end
#endif
