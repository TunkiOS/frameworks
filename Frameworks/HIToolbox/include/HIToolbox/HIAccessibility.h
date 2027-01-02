/// Accessibility elements that stand for HIToolbox objects and their parts.
#ifndef __HIACCESSIBILITY__
#define __HIACCESSIBILITY__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/CarbonEvents.h>
#include <HIToolbox/Events.h>
#include <HIToolbox/Menus.h>
#include <HIToolbox/Controls.h>
#include <HIToolbox/MacWindows.h>
#include <HIToolbox/HIObject.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Constants.
enum {
    /// Event accessible get child at point.
    kEventAccessibleGetChildAtPoint = 1
};

/// Constants.
enum {
    /// Event accessible get focused child.
    kEventAccessibleGetFocusedChild = 2
};

/// Constants.
enum {
    /// Event accessible get all attribute names.
    kEventAccessibleGetAllAttributeNames = 21
};

/// Constants.
enum {
    /// Event accessible get all parameterized attribute names.
    kEventAccessibleGetAllParameterizedAttributeNames = 25
};

/// Constants.
enum {
    /// Event accessible get named attribute.
    kEventAccessibleGetNamedAttribute = 22
};

/// Constants.
enum {
    /// Event accessible set named attribute.
    kEventAccessibleSetNamedAttribute = 23
};

/// Constants.
enum {
    /// Event accessible is named attribute settable.
    kEventAccessibleIsNamedAttributeSettable = 24
};

/// Constants.
enum {
    /// Event accessible get all action names.
    kEventAccessibleGetAllActionNames = 41
};

/// Constants.
enum {
    /// Event accessible perform named action.
    kEventAccessiblePerformNamedAction = 42
};

/// Constants.
enum {
    /// Event accessible get named action description.
    kEventAccessibleGetNamedActionDescription = 44
};

#if !__LP64__
/// What a role, with a subrole or NULL, is called for the user; the caller releases it. NULL if it isn't known.
extern CFStringRef HICopyAccessibilityRoleDescription(CFStringRef inRole, CFStringRef inSubrole);

/// What an action is called for the user; the caller releases it. NULL if it isn't known.
extern CFStringRef HICopyAccessibilityActionDescription(CFStringRef inAction);

/// A new element for the accessible object that an object and an identifier name, which the caller releases; NULL
/// without an object. Two elements of the same object and identifier are equal to CFEqual.
extern AXUIElementRef AXUIElementCreateWithHIObjectAndIdentifier(HIObjectRef inHIObject, UInt64 inIdentifier);

/// The object of an element made with AXUIElementCreateWithHIObjectAndIdentifier; NULL for any other.
extern HIObjectRef AXUIElementGetHIObject(AXUIElementRef inUIElement);

/// Writes the identifier of an element made with AXUIElementCreateWithHIObjectAndIdentifier; 0 for any other.
extern void AXUIElementGetIdentifier(AXUIElementRef inUIElement, UInt64 *outIdentifier);

/// Tells whoever watches the interface that something happened to the accessible object that an object and an
/// identifier name.
extern void AXNotificationHIObjectNotify(CFStringRef inNotification, HIObjectRef inHIObject, UInt64 inIdentifier);

/// Keeps a value for a named attribute of the accessible object that an object and an identifier name, zero
/// for the object as a whole, in place of any it had; NULL takes the attribute away. The name and the value
/// are retained. paramErr for what isn't an object.
extern OSStatus HIObjectSetAuxiliaryAccessibilityAttribute(HIObjectRef inHIObject, UInt64 inIdentifier, CFStringRef inAttributeName,
                                                           CFTypeRef inAttributeData);

/// Has an object give these elements as its accessibility parent, window and top-level element; NULL for one
/// goes back to the object's own. The caller still releases the elements. paramErr for what isn't an object.
extern OSStatus HIObjectOverrideAccessibilityContainment(HIObjectRef inHIObject, AXUIElementRef inDesiredParent, AXUIElementRef inDesiredWindow,
                                                         AXUIElementRef inDesiredTopLevelUIElement);
#endif /* !__LP64__ */

#ifdef __cplusplus
}
#endif

#endif /* __HIACCESSIBILITY__ */
