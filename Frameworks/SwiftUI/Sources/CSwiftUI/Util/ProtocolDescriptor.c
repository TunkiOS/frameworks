//
//  ProtocolDescriptor.c
//  CSwiftUI
//
//  Audit for 6.5.4
//  Status: Complete

#include "ProtocolDescriptor.h"

// Swift symbols of the module's ABI name: SwiftUI when built to stand in for it.
#define SWIFTUI_MANGLED(name) $s7SwiftUI##name

SWIFTUI_EXPORT
const void *SWIFTUI_MANGLED(5SceneMp);

SWIFTUI_EXPORT
const void *SWIFTUI_MANGLED(8CommandsMp);

SWIFTUI_EXPORT
const void *SWIFTUI_MANGLED(14ToolbarContentMp);

SWIFTUI_EXPORT
const void *SWIFTUI_MANGLED(15PreviewProviderMp);

const void *_sceneProtocolDescriptor(void) {
    return &SWIFTUI_MANGLED(5SceneMp);
}

const void *_commandsProtocolDescriptor(void) {
    return &SWIFTUI_MANGLED(8CommandsMp);
}

const void *_toolbarContentProtocolDescriptor(void) {
    return &SWIFTUI_MANGLED(14ToolbarContentMp);
}

const void *_previewProviderProtocolDescriptor(void) {
    return &SWIFTUI_MANGLED(15PreviewProviderMp);
}

SWIFTUI_EXPORT
const void *$s7Combine16ObservableObjectMp;

const void *_observableObjectProtocolDescriptor(void) {
    return &$s7Combine16ObservableObjectMp;
}
