import Foundation
import CoreDataPrivate

@objc @implementation
extension NSFetchedPropertyDescription {
    @nonobjc final private var storedFetchRequest: NSFetchRequest<any NSFetchRequestResult>?

    @objc(fetchRequest)
    var fetchRequest: NSFetchRequest<any NSFetchRequestResult>? {
        get { storedFetchRequest }
        set { storedFetchRequest = newValue }
    }
}

extension NSFetchedPropertyDescription {
    /// Archives the fetch request and the name of the entity it fetches.
    @nonobjc final func encodeFetchedSettings(with coder: NSCoder) {
        coder.encodeObject(fetchRequest, forKey: .fetchRequest)
        coder.encodeObject(fetchRequest?.entityName, forKey: .fetchRequestEntityName)
    }

    /// Reads the fetch request `encodeFetchedSettings(with:)` archives.
    @nonobjc final func decodeFetchedSettings(from coder: NSCoder) {
        fetchRequest = coder.decodeFetchRequest(.fetchRequest)
    }
}
