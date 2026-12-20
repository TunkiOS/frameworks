import CoreImage
import Foundation

/// The classes under test are this framework's, not the system's with the same names.
func runLoadTests() {
    for cls in [CIVector.self, CIColor.self] as [AnyClass] {
        let path = Bundle(for: cls).bundlePath
        check(path.hasSuffix("CoreImage.framework") && !path.hasPrefix("/System/"), "\(cls) comes from the framework built here: \(path)")
    }
}
