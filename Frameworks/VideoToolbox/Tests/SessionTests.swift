import CoreFoundation
import VideoToolbox

/// Calls the property functions with an object that is no session.
func runSessionTests() {
    let string = "not a session" as CFString
    var dictionary: CFDictionary?
    precondition(VTSessionCopySupportedPropertyDictionary(string, supportedPropertyDictionaryOut: &dictionary) == kVTParameterErr)
    precondition(dictionary == nil)
    precondition(VTSessionSetProperty(string, key: kVTCompressionPropertyKey_RealTime, value: kCFBooleanTrue) == kVTParameterErr)
    precondition(kVTCompressionPropertyKey_RealTime as String == "RealTime")
}
