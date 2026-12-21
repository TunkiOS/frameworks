import Foundation

@objc @implementation
extension NSPersistentContainer {
    @nonobjc final private var storedName: String = ""
    @nonobjc final private var storedModel: NSManagedObjectModel?
    @nonobjc final private var storedDescriptions: [NSPersistentStoreDescription] = []

    /// The container's name, which also names its default store file.
    @objc(name)
    var name: String { storedName }

    @objc(viewContext)
    var viewContext: NSManagedObjectContext { fatalError("not implemented") }

    /// The model the container's stores and contexts use.
    @objc(managedObjectModel)
    var managedObjectModel: NSManagedObjectModel {
        guard let model = storedModel else { fatalError("not implemented") }
        return model
    }

    @objc(persistentStoreCoordinator)
    var persistentStoreCoordinator: NSPersistentStoreCoordinator { fatalError("not implemented") }

    /// The stores the container loads; one SQLite store named after the container by default.
    @objc(persistentStoreDescriptions)
    var persistentStoreDescriptions: [NSPersistentStoreDescription] {
        get { storedDescriptions }
        set { storedDescriptions = newValue }
    }

    @objc(initWithName:)
    convenience init(name: String) {
        fatalError("not implemented")
    }

    @objc(initWithName:managedObjectModel:)
    /// Makes a container with the name and model, describing one SQLite store in the default directory.
    // QUIRK: the default store is "<name>.sqlite" in +defaultDirectoryURL. Observed on macOS 27 by
    // printing the URL of the only description of +persistentContainerWithName:managedObjectModel:;
    // pinned by the "container" block of Tests/main.swift.
    init(name: String, managedObjectModel model: NSManagedObjectModel) {
        storedName = name
        storedModel = model
        storedDescriptions = [NSPersistentStoreDescription(url: NSPersistentContainer.defaultDirectoryURL().appendingPathComponent("\(name).sqlite"))]
        super.init()
    }

    @objc(loadPersistentStoresWithCompletionHandler:)
    func loadPersistentStores(completionHandler block: @escaping (NSPersistentStoreDescription, (any Error)?) -> Void) {
        fatalError("not implemented")
    }

    @objc(newBackgroundContext)
    func newBackgroundContext() -> NSManagedObjectContext {
        fatalError("not implemented")
    }

    @objc(performBackgroundTask:)
    func performBackgroundTask(_ block: @escaping @Sendable (NSManagedObjectContext) -> Void) {
        fatalError("not implemented")
    }
}
