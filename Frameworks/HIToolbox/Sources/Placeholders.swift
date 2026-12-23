// Placeholder bodies for the HIToolbox functions not written yet.
// Written by Scripts/hitoolbox-placeholders.py: do not edit.
// Each placeholder takes no parameters, since it reads none: under C's calling
// convention the caller pushes and pops the arguments, so a call with the
// header's arguments is unaffected. The headers declare the functions.
#if os(macOS) || !canImport(Darwin)

/// unimpErr: what a routine that is not implemented returns.
let unimplementedStatus: Int32 = -4

/// Stops the program in a routine that is not implemented.
func notImplemented(_ name: StaticString) -> Never {
    fatalError("HIToolbox: \(name) is not implemented")
}


#if !canImport(Darwin)
// Written for Apple platforms only so far.
@c(HIThemeGetButtonShape) public func placeholderHIThemeGetButtonShape() -> Int32 { unimplementedStatus }
@c(HIThemeGetMenuBackgroundShape) public func placeholderHIThemeGetMenuBackgroundShape() -> Int32 { unimplementedStatus }
@c(HIThemeGetTabDrawShape) public func placeholderHIThemeGetTabDrawShape() -> Int32 { unimplementedStatus }
@c(HIThemeGetTabPaneContentShape) public func placeholderHIThemeGetTabPaneContentShape() -> Int32 { unimplementedStatus }
@c(HIThemeGetTabPaneDrawShape) public func placeholderHIThemeGetTabPaneDrawShape() -> Int32 { unimplementedStatus }
@c(HIThemeGetTabShape) public func placeholderHIThemeGetTabShape() -> Int32 { unimplementedStatus }
@c(HIThemeGetTextDimensions) public func placeholderHIThemeGetTextDimensions() -> Int32 { unimplementedStatus }
@c(HIThemeGetTrackThumbShape) public func placeholderHIThemeGetTrackThumbShape() -> Int32 { unimplementedStatus }
@c(HIThemeGetWindowShape) public func placeholderHIThemeGetWindowShape() -> Int32 { unimplementedStatus }
#endif
#endif
