//
//  Resources.swift
//  SwiftUI
//
//  Status: Implemented
//
//  Images and colors from the resources asset catalogs generate symbols
//  for: by the name and bundle this implementation's DeveloperToolsSupport keeps.

#if os(macOS) || os(iOS) || os(visionOS)
@_spi(Resources) public import DeveloperToolsSupport
public import SwiftUICore

@available(SwiftUI_v5_0, *)
extension Image {
    /// Initialize an `Image` with an image resource.
    public init(_ resource: ImageResource) {
        self.init(resource.name, bundle: resource.bundle)
    }
}

@available(SwiftUI_v5_0, *)
extension Color {
    /// Initialize a `Color` with a color resource.
    public init(_ resource: ColorResource) {
        self.init(resource.name, bundle: resource.bundle)
    }
}
#endif
