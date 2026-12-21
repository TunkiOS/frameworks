import Foundation
import CoreDataPrivate

@objc @implementation
extension NSPersistentContainer {
    @nonobjc final private var storedName: String = ""
    @nonobjc final private var storedModel: NSManagedObjectModel?
    @nonobjc final private var storedDescriptions: [NSPersistentStoreDescription] = []
    @nonobjc final private var storedCoordinator: NSPersistentStoreCoordinator?
    @nonobjc final private var storedViewContext: NSManagedObjectContext?
    @nonobjc final private var containerLock = NSLock()

    /// The container's name, which also names its default store file.
    @objc(name)
    var name: String { storedName }

    /// The context for the main queue, made when first asked for.
    @objc(viewContext)
    var viewContext: NSManagedObjectContext {
        containerLock.lock()
        defer { containerLock.unlock() }
        if let storedViewContext { return storedViewContext }
        let context = NSManagedObjectContext(concurrencyType: .mainQueueConcurrencyType)
        context.persistentStoreCoordinator = persistentStoreCoordinator
        storedViewContext = context
        return context
    }

    /// The model the container's stores and contexts use.
    @objc(managedObjectModel)
    var managedObjectModel: NSManagedObjectModel {
        storedModel ?? NSManagedObjectModel()
    }

    /// The coordinator of the container's stores.
    @objc(persistentStoreCoordinator)
    var persistentStoreCoordinator: NSPersistentStoreCoordinator { storedCoordinator! }

    /// The stores the container loads; one SQLite store named after the container by default.
    @objc(persistentStoreDescriptions)
    var persistentStoreDescriptions: [NSPersistentStoreDescription] {
        get { storedDescriptions }
        set { storedDescriptions = newValue }
    }

    /// Makes a container whose model is the compiled model of the same name in the main bundle,
    /// or else the merge of the main bundle's models.
    @objc(initWithName:)
    convenience init(name: String) {
        let bundle = Bundle.main
        let url = bundle.url(forResource: name, withExtension: "momd") ?? bundle.url(forResource: name, withExtension: "mom")
        let model = url.flatMap(NSManagedObjectModel.init(contentsOf:)) ?? NSManagedObjectModel.mergedModel(from: nil)
        self.init(name: name, managedObjectModel: model ?? NSManagedObjectModel())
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
        storedCoordinator = NSPersistentStoreCoordinator(managedObjectModel: model)
        super.init()
    }

    /// Adds each described store to the coordinator, making the directory of a store file if
    /// needed, and calls the block once per store with its error, if any.
    @objc(loadPersistentStoresWithCompletionHandler:)
    func loadPersistentStores(completionHandler block: @escaping (NSPersistentStoreDescription, (any Error)?) -> Void) {
        for description in storedDescriptions {
            if let url = description.url, url.isFileURL, url.path != "/dev/null" {
                try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            }
            persistentStoreCoordinator.addPersistentStore(with: description, completionHandler: block)
        }
    }

    /// Makes a context of its own queue on the container's coordinator.
    @objc(newBackgroundContext)
    func newBackgroundContext() -> NSManagedObjectContext {
        let context = NSManagedObjectContext(concurrencyType: .privateQueueConcurrencyType)
        context.persistentStoreCoordinator = persistentStoreCoordinator
        return context
    }

    /// Runs a block on a new background context's queue.
    @objc(performBackgroundTask:)
    func performBackgroundTask(_ block: @escaping @Sendable (NSManagedObjectContext) -> Void) {
        let context = newBackgroundContext()
        context.perform { block(context) }
    }
}
