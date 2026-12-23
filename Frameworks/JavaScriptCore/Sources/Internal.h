#import <Foundation/Foundation.h>
#import <JavaScriptCore/JavaScriptCore.h>

// What the files of this framework give each other.

#define HIDDEN __attribute__((visibility("hidden")))

// MARK: Bridge.swift

extern HIDDEN NSArray<NSString *> *JSCEnginePaths(NSString *framework);
/// The name in JavaScript of a method.
extern HIDDEN NSString *JSCExportedName(NSString *selector);
/// The selector that JSExportAs renames and its name, or nil.
extern HIDDEN NSArray<NSString *> *JSCRenaming(NSString *selector);
extern HIDDEN BOOL JSCIsInitializer(NSString *selector);
extern HIDDEN BOOL JSCReturnsOwned(NSString *selector);
extern HIDDEN int32_t JSCToInt32(double number);
extern HIDDEN int64_t JSCToClampedInt64(double number);
extern HIDDEN uint64_t JSCToClampedUInt64(double number);
extern HIDDEN NSArray<NSString *> *JSCEncodings(NSString *method);
/// A letter for a type: those of encodings for numbers, void and objects, with the class if it is known, P for a point,
/// Z a size, R a rectangle and N a range. 0 is for the types that JavaScript has nothing for.
extern HIDDEN char JSCKind(NSString *encoding, NSString *__autoreleasing *className);

// MARK: Conversion.m

/// The value for an object: undefined for nil.
extern HIDDEN JSValueRef JSCValueFromObject(JSContext *context, id object);
extern HIDDEN id JSCObjectFromValue(JSContext *context, JSValueRef value);
/// An array or a dictionary of the properties a value has, or nil for null and undefined. Other values that aren't objects
/// give an exception.
extern HIDDEN NSArray *JSCArrayFromValue(JSContext *context, JSValueRef value, JSValueRef *exception);
extern HIDDEN NSDictionary *JSCDictionaryFromValue(JSContext *context, JSValueRef value, JSValueRef *exception);
extern HIDDEN NSString *JSCStringFromValue(JSContextRef context, JSValueRef value, JSValueRef *exception);
extern HIDDEN JSValueRef JSCGetProperty(JSContextRef context, JSValueRef object, NSString *name);
extern HIDDEN JSValueRef JSCMakeString(JSContextRef context, NSString *string);
extern HIDDEN JSValueRef JSCMakeTypeError(JSContextRef context, NSString *message);

// MARK: Wrappers.m

/// The objects of a context that stand for Objective-C's. What it has is protected until it is invalidated.
HIDDEN @interface JSCWrappers : NSObject
- (instancetype)initWithContext:(JSContext *)context;
- (JSObjectRef)wrapperForObject:(id)object;
- (JSObjectRef)functionForBlock:(id)block;
/// A reference that doesn't keep an object, which is protected itself, or NULL if the engine has none.
- (JSObjectRef)newWeakReferenceTo:(JSObjectRef)object;
- (JSObjectRef)targetOfWeakReference:(JSObjectRef)reference;
- (void)invalidate;
@end

/// The object that a wrapper or a block's function stands for, or nil for any other value.
extern HIDDEN id JSCWrappedObject(JSContextRef context, JSValueRef value);
/// Releases the objects of wrappers that were collected.
extern HIDDEN void JSCReleaseCollected(void);

/// A call from JavaScript that is running on this thread.
typedef struct JSCFrame {
    struct JSCFrame *previous;
    __unsafe_unretained JSContext *context;
    JSObjectRef callee, thisObject;
    size_t count;
    const JSValueRef *arguments;
} JSCFrame;
extern HIDDEN JSCFrame *JSCCurrentFrame(void);

// MARK: The classes

@interface JSContext (Internal)
@property (readonly) JSCWrappers *wrappers;
/// The value's object, which is the same one as long as somebody has it, or nil for NULL.
- (JSValue *)valueWithRef:(JSValueRef)ref;
- (void)forgetValueWithRef:(JSValueRef)ref;
/// Gives an exception to the handler. Answers whether there was one.
- (BOOL)handle:(JSValueRef)exception;
/// Runs what JavaScript calls, and gives it the exception that is left.
- (JSValueRef)callWithFrame:(JSCFrame *)frame exception:(JSValueRef *)exception body:(JSValueRef (^)(JSValueRef *exception))body;
@end

@interface JSVirtualMachine (Internal)
@property (readonly) JSContextGroupRef group;
+ (JSVirtualMachine *)virtualMachineWithGroup:(JSContextGroupRef)group;
@end

@interface JSManagedValue (Internal)
/// Keeps the value until it was called as many times to not keep it.
- (void)keep;
- (void)stopKeeping;
@end
