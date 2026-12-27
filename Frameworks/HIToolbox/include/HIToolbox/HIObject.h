/// HIObject: the base class of HIToolbox objects, with subclass registration.
#ifndef __HIOBJECT__
#define __HIOBJECT__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/CarbonEventsCore.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The opaque struct behind an HI object class ref reference.
struct OpaqueHIObjectClassRef;

/// An opaque reference to an HI object class.
typedef struct OpaqueHIObjectClassRef *HIObjectClassRef;

/// The opaque struct behind an HI object ref reference.
struct OpaqueHIObjectRef;

/// An opaque reference to an HI object.
typedef struct OpaqueHIObjectRef *HIObjectRef;

/// Hi object values.
enum {
    /// Error: hi object class exists.
    hiObjectClassExistsErr = -22080,
    /// Error: hi object class has instances.
    hiObjectClassHasInstancesErr = -22081,
    /// Error: hi object class has subclasses.
    hiObjectClassHasSubclassesErr = -22082,
    /// Error: hi object class is abstract.
    hiObjectClassIsAbstractErr = -22083,
    /// Error: hi object cannot subclass singleton.
    hiObjectCannotSubclassSingletonErr = -22084,
    /// Error: hi object delegate already exists.
    hiObjectDelegateAlreadyExistsErr = -22090,
    /// Error: hi object delegate not found.
    hiObjectDelegateNotFoundErr = -22091
};

/// Constants.
enum {
    /// HI class option singleton.
    kHIClassOptionSingleton = 1 << 0
};

/// Constants.
enum {
    /// Event class HI object.
    kEventClassHIObject = 'hiob'
};

/// Constants.
enum {
    /// Event param HI object instance.
    kEventParamHIObjectInstance = 'hioi',
    /// Event param HI archive.
    kEventParamHIArchive = 'hiac',
    /// Event param before delegates.
    kEventParamBeforeDelegates = 'bdel',
    /// Event param after delegates.
    kEventParamAfterDelegates = 'adel',
    /// Event param decoding for editor.
    kEventParamDecodingForEditor = 'defe',
    /// Event param init parameters.
    kEventParamInitParameters = 'para',
    /// Type HI object ref.
    typeHIObjectRef = 'hiob'
};

/// HI object init param user name.
extern const CFStringRef kHIObjectInitParamUserName AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// HI object init param description.
extern const CFStringRef kHIObjectInitParamDescription AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// HI object init param event name.
extern const CFStringRef kHIObjectInitParamEventName AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// HI object init param event type.
extern const CFStringRef kHIObjectInitParamEventType AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// Constants.
enum {
    /// Event HI object construct.
    kEventHIObjectConstruct = 1
};

/// Constants.
enum {
    /// Event HI object initialize.
    kEventHIObjectInitialize = 2
};

/// Constants.
enum {
    /// Event HI object destruct.
    kEventHIObjectDestruct = 3
};

/// Constants.
enum {
    /// Event HI object is equal.
    kEventHIObjectIsEqual = 4
};

/// Constants.
enum {
    /// Event HI object print debug info.
    kEventHIObjectPrintDebugInfo = 5
};

/// Constants.
enum {
    /// Event HI object encode.
    kEventHIObjectEncode = 6
};

/// Constants.
enum {
    /// Event HI object created from archive.
    kEventHIObjectCreatedFromArchive = 7
};

/// Constants.
enum {
    /// Event HI object get init parameters.
    kEventHIObjectGetInitParameters = 8
};

/// Event values.
enum {
    /// Event: class delegate.
    kEventClassDelegate = 'dele',
    /// Event: param delegate target.
    kEventParamDelegateTarget = 'delt',
    /// Event: param delegate target classes.
    kEventParamDelegateTargetClasses = 'trgc',
    /// Event: param delegate group classes.
    kEventParamDelegateGroupClasses = 'grpc',
    /// Event: param delegate group parameters.
    kEventParamDelegateGroupParameters = 'grpp'
};

/// Constants.
enum {
    /// Event delegate installed.
    kEventDelegateInstalled = 1
};

/// Constants.
enum {
    /// Event delegate removed.
    kEventDelegateRemoved = 2
};

/// Constants.
enum {
    /// Event delegate get target classes.
    kEventDelegateGetTargetClasses = 3
};

/// Constants.
enum {
    /// Event delegate is group.
    kEventDelegateIsGroup = 4
};

/// Constants.
enum {
    /// Event delegate get group classes.
    kEventDelegateGetGroupClasses = 5
};

/// Registers subclass (HI object).
extern OSStatus HIObjectRegisterSubclass(CFStringRef inClassID, CFStringRef inBaseClassID, OptionBits inOptions, EventHandlerUPP inConstructProc, ItemCount inNumEvents, const EventTypeSpec *inEventList, void *inConstructData, HIObjectClassRef *outClassRef) AVAILABLE_MAC_OS_X_VERSION_10_2_AND_LATER;

/// Unregisters class (HI object).
extern OSStatus HIObjectUnregisterClass(HIObjectClassRef inClassRef) AVAILABLE_MAC_OS_X_VERSION_10_2_AND_LATER;

/// Creates the HI object.
extern OSStatus HIObjectCreate(CFStringRef inClassID, EventRef inConstructData, HIObjectRef *outObject) AVAILABLE_MAC_OS_X_VERSION_10_2_AND_LATER;

/// Gets event target (HI object).
extern EventTargetRef HIObjectGetEventTarget(HIObjectRef inObject) AVAILABLE_MAC_OS_X_VERSION_10_2_AND_LATER;

/// Performs the HI object print debug info operation.
extern void HIObjectPrintDebugInfo(HIObjectRef inObject) AVAILABLE_MAC_OS_X_VERSION_10_2_AND_LATER;

/// Copies class ID (HI object).
extern CFStringRef HIObjectCopyClassID(HIObjectRef inObject) AVAILABLE_MAC_OS_X_VERSION_10_2_AND_LATER;

/// Reports whether of class (HI object).
extern Boolean HIObjectIsOfClass(HIObjectRef inObject, CFStringRef inObjectClassID) AVAILABLE_MAC_OS_X_VERSION_10_2_AND_LATER;

/// Performs the HI object dynamic cast operation.
extern void *HIObjectDynamicCast(HIObjectRef inObject, CFStringRef inClassID) AVAILABLE_MAC_OS_X_VERSION_10_2_AND_LATER;

/// Creates from bundle (HI object).
extern OSStatus HIObjectCreateFromBundle(CFBundleRef inBundle, HIObjectRef *outObject) AVAILABLE_MAC_OS_X_VERSION_10_2_AND_LATER;

/// Performs the HI object from event target operation.
extern HIObjectRef HIObjectFromEventTarget(EventTargetRef inTarget) AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// Reports whether archiving ignored (HI object).
extern Boolean HIObjectIsArchivingIgnored(HIObjectRef inObject) AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// HI object custom data parameter names key.
extern const CFStringRef kHIObjectCustomDataParameterNamesKey AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// HI object custom data parameter types key.
extern const CFStringRef kHIObjectCustomDataParameterTypesKey AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// HI object custom data parameter values key.
extern const CFStringRef kHIObjectCustomDataParameterValuesKey AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// HI object custom data class ID key.
extern const CFStringRef kHIObjectCustomDataClassIDKey AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// HI object custom data super class ID key.
extern const CFStringRef kHIObjectCustomDataSuperClassIDKey AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// HI object custom data CDEF proc ID key.
extern const CFStringRef kHIObjectCustomDataCDEFProcIDKey AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// HI object custom data delegate group parameters key.
extern const CFStringRef kHIObjectCustomDataDelegateGroupParametersKey AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// The HI delegate position type.
typedef UInt32 HIDelegatePosition;

/// HI delegate values.
enum {
    /// HI delegate: all.
    kHIDelegateAll = 0,
    /// HI delegate: before.
    kHIDelegateBefore = 1,
    /// HI delegate: after.
    kHIDelegateAfter = 2
};

/// HI delegate before key.
extern const CFStringRef kHIDelegateBeforeKey AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// HI delegate after key.
extern const CFStringRef kHIDelegateAfterKey AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// Adds delegate (HI object).
extern OSStatus HIObjectAddDelegate(HIObjectRef inObject, HIObjectRef inDelegate, HIDelegatePosition inPosition) AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// Removes delegate (HI object).
extern OSStatus HIObjectRemoveDelegate(HIObjectRef inObject, HIObjectRef inDelegate, HIDelegatePosition inPosition) AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// Copies delegates (HI object).
extern OSStatus HIObjectCopyDelegates(HIObjectRef inObject, CFDictionaryRef *outDelegates) AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// Gets event handler object (HI object).
extern HIObjectRef HIObjectGetEventHandlerObject(EventHandlerCallRef inRef) AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// The opaque struct behind a control ref reference.
struct OpaqueControlRef;

/// An opaque reference to a control.
typedef struct OpaqueControlRef *ControlRef;

/// The control handle type.
typedef ControlRef ControlHandle;

/// The HI view ref type.
typedef ControlRef HIViewRef;

#if !__LP64__
/// Sets whether the object is left out of archives, as objects are until told otherwise.
extern OSStatus HIObjectSetArchivingIgnored(HIObjectRef inObject, Boolean inIgnored);

/// Sets the dictionary archived with the object; NULL for none.
extern OSStatus HIObjectSetCustomArchiveData(HIObjectRef inObject, CFDictionaryRef inCustomData);

/// Gives the dictionary archived with the object, which the caller releases, or NULL.
extern OSStatus HIObjectCopyCustomArchiveData(HIObjectRef inObject, CFDictionaryRef *outCustomData);

/// Sets whether assistive programs are kept from seeing the object.
extern OSStatus HIObjectSetAccessibilityIgnored(HIObjectRef inObject, Boolean inIgnored);

/// Whether assistive programs are kept from seeing the object.
extern Boolean HIObjectIsAccessibilityIgnored(HIObjectRef inObject);
#endif /* !__LP64__ */

#ifdef __cplusplus
}
#endif

#endif /* __HIOBJECT__ */
