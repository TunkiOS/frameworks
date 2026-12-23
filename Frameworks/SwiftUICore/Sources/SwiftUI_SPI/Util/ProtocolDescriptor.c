//
//  ProtocolDescriptor.c
//  SwiftUI_SPI
//
//  Audit for 6.5.4
//  Status: Complete

#include "ProtocolDescriptor.h"

// Swift symbols of the module's ABI name: SwiftUI when built to stand in for it.
#define SWIFTUI_MANGLED(name) $s7SwiftUI##name

void _SwiftUI_callVisitViewType(void *visitor_value,
                                    const void *view_type,
                                    const void *view_type2,
                                    const void *view_pwt);

SWIFTUI_EXPORT
const void *SWIFTUI_MANGLED(4ViewMp);

const void *_SwiftUI_viewProtocolDescriptor(void) {
    return &SWIFTUI_MANGLED(4ViewMp);
}

SWIFTUI_EXPORT
const void *SWIFTUI_MANGLED(12ViewModifierMp);

const void *_SwiftUI_viewModifierProtocolDescriptor(void) {
    return &SWIFTUI_MANGLED(12ViewModifierMp);
}

SWIFTUI_EXPORT
const void *SWIFTUI_MANGLED(7GestureMp);

const void *_SwiftUI_gestureProtocolDescriptor(void) {
    return &SWIFTUI_MANGLED(7GestureMp);
}

SWIFTUI_EXPORT
const void *SWIFTUI_MANGLED(15GestureModifierMp);

const void *_SwiftUI_gestureModifierProtocolDescriptor(void) {
    return &SWIFTUI_MANGLED(15GestureModifierMp);
}

SWIFTUI_EXPORT
const void *SWIFTUI_MANGLED(20DefaultStyleModifierMp);

const void *_SwiftUI_defaultStyleModifierProtocolDescriptor(void) {
    return &SWIFTUI_MANGLED(20DefaultStyleModifierMp);
}

SWIFTUI_EXPORT
const void *SWIFTUI_MANGLED(21StyleOverrideModifierMp);

const void *_SwiftUI_styleOverrideModifierProtocolDescriptor(void) {
    return &SWIFTUI_MANGLED(21StyleOverrideModifierMp);
}

SWIFTUI_EXPORT
const void *SWIFTUI_MANGLED(27StyleWriterOverrideModifierMp);

const void *_SwiftUI_styleWriterOverrideModifierProtocolDescriptor(void) {
    return &SWIFTUI_MANGLED(27StyleWriterOverrideModifierMp);
}

SWIFTUI_EXPORT
const void *SWIFTUI_MANGLED(12StyleContextMp);

const void *_SwiftUI_styleContextProtocolDescriptor(void) {
    return &SWIFTUI_MANGLED(12StyleContextMp);
}
