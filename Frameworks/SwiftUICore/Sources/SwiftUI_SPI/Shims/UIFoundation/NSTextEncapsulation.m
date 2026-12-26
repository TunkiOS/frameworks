//
//  NSTextEncapsulation.m
//  SwiftUI_SPI
//
//  Audited for 6.5.4
//  Status: Complete

#include "NSTextEncapsulation.h"

#if SWIFTUI_TARGET_OS_DARWIN

#include <dlfcn.h>

// The class and the attribute's name are looked up each time they are needed.
// Linking them would bind this library to the one library the SDK names,
// which differs between systems, and to UIKit on some, which is over this
// library and may be loaded after it or not at all. Where nothing has them,
// nothing draws an encapsulation either, and the text goes without.

id<NSTextEncapsulation> _SwiftUIMakeTextEncapsulation(void) {
    return [[NSClassFromString(@"NSTextEncapsulation") alloc] init];
}

NSAttributedStringKey _SwiftUITextEncapsulationAttributeName(void) {
    void *address = dlsym(RTLD_DEFAULT, "NSTextEncapsulationAttributeName");
    return address ? (__bridge NSAttributedStringKey)*(void *const *)address : nil;
}

#endif
