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

#ifdef __cplusplus
}
#endif

#endif /* __HIACCESSIBILITY__ */
