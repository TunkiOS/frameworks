import Foundation
import IntentsPrivate

// The functions of Values.h that the private module answers, in Foundation's types.

/// The names of a dynamic property's getter and setter, which is empty if it has none, and its kind. nil if it isn't dynamic.
@_cdecl("INReadProperty")
func readProperty(_ name: NSString, _ attributes: NSString) -> Unmanaged<AnyObject>? {
    guard let property = DynamicProperty(name: name as String, attributes: attributes as String) else { return nil }
    return .passRetained([property.getter, property.setter ?? "", property.kind.rawValue] as NSArray)
}

@_cdecl("INHandlingStatus")
func handlingStatus(_ code: Int, _ continuesInApp: Bool, _ last: Int) -> Int {
    HandlingStatus(code: code, continuesInApp: continuesInApp, last: last).rawValue
}

@_cdecl("INShownName")
func shownName(_ name: NSString?, _ components: NSString?, _ handle: NSString?) -> Unmanaged<AnyObject> {
    .passRetained(PersonName.shown(name as String?, components: components as String?, handle: handle as String?) as NSString)
}

@_cdecl("INFormatCount")
func formatCount(_ format: NSString) -> Int { DeferredFormat.count(format as String) }

@_cdecl("INFormat")
func format(_ format: NSString, _ arguments: NSArray) -> Unmanaged<AnyObject> {
    .passRetained(DeferredFormat.text(format as String, arguments.map { "\($0)" }) as NSString)
}
