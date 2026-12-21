import Foundation

@objc @implementation
extension NSFetchedPropertyDescription {
    @nonobjc final private var storedFetchRequest: NSFetchRequest<any NSFetchRequestResult>?

    @objc(fetchRequest)
    var fetchRequest: NSFetchRequest<any NSFetchRequestResult>? {
        get { storedFetchRequest }
        set { storedFetchRequest = newValue }
    }
}
