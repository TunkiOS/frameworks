// Copies, archives and compares objects by a list of their properties.
#import <Foundation/Foundation.h>

/// The properties of a class. Each is "name", or "name=key" when an archive has it under another key, with "?" at the end when it may
/// be nil.
typedef NSArray<NSString *> *Fields;

#pragma GCC visibility push(hidden)

/// An object of a class whose properties are those of another one.
id CopyFields(NSObject *object, Class type, Fields fields);
/// Whether an object is of a class and all properties are equal.
BOOL HaveSameFields(NSObject *object, id other, Class type, Fields fields);
NSUInteger HashFields(NSObject *object, Fields fields);
/// Writes the properties. Numbers are written as integers.
void EncodeFields(NSObject *object, NSCoder *coder, Fields fields);
/// Reads the properties into a new object, or gives nil when one that must be there isn't.
id DecodeFields(NSObject *object, NSCoder *coder, Fields fields, NSArray<Class> *classes);

#pragma GCC visibility pop
