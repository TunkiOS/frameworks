import CoreImage
import Foundation

/// Round-trips an object through a secure keyed archive. The system's Core Image is loaded too and finds classes by
/// name first, so the archive's class names are mapped to this framework's classes.
func roundTrip<T: NSObject & NSSecureCoding>(_ object: T) -> T? {
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: true)
        let unarchiver = try NSKeyedUnarchiver(forReadingFrom: data)
        unarchiver.requiresSecureCoding = true
        let ours: [AnyClass] = [CIVector.self, CIColor.self]
        for cls in ours { unarchiver.setClass(cls, forClassName: NSStringFromClass(cls).components(separatedBy: ".").last!) }
        defer { unarchiver.finishDecoding() }
        return unarchiver.decodeObject(of: ours + [NSNumber.self, NSString.self, NSArray.self, NSDictionary.self, NSValue.self, NSData.self],
                                       forKey: NSKeyedArchiveRootObjectKey) as? T
    } catch {
        return nil
    }
}
