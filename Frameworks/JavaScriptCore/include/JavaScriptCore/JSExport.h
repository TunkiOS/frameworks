#pragma once
#include <os/availability.h>
#include <JavaScriptCore/JavaScriptCore.h>
#ifdef __OBJC__

/// What a protocol of a program's builds on, so that scripts can use the methods and properties in it.
@protocol JSExport
@end

/// Declares a method that takes arguments under a name of its own in JavaScript. An optional method that nothing implements
/// carries the name.
#define JSExportAs(PropertyName, Selector) \
    @optional Selector __JS_EXPORT_AS__##PropertyName:(id)argument; @required Selector

#endif
