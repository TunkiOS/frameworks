import Foundation
import CoreData

// Classes and a model for the end-to-end tests: authors with to-many books (cascading), and books
// whose properties are dynamic, as a subclass declares them for Core Data to implement.

@objc(CDTAuthor)
final class Author: NSManagedObject {
    @NSManaged var name: String?
    @NSManaged var age: Int64
    @NSManaged var books: NSSet?
    @objc(addBooksObject:) @NSManaged func addToBooks(_ book: Book)
    @objc(removeBooksObject:) @NSManaged func removeFromBooks(_ book: Book)

    var awokenFromInsert = false

    override func awakeFromInsert() {
        super.awakeFromInsert()
        awokenFromInsert = true
        setPrimitiveValue("Anonymous", forKey: "name")
    }
}

@objc(CDTBook)
final class Book: NSManagedObject {
    @NSManaged var title: String?
    @NSManaged var pages: Int32
    @NSManaged var rating: Double
    @NSManaged var isFavorite: Bool
    @NSManaged var published: Date?
    @NSManaged var author: Author?

    var savedCount = 0

    override func didSave() {
        super.didSave()
        savedCount += 1
    }
}

func attribute(_ name: String, _ type: NSAttributeDescription.AttributeType, optional: Bool = true) -> NSAttributeDescription {
    let attribute = NSAttributeDescription()
    attribute.name = name
    attribute.type = type
    attribute.isOptional = optional
    return attribute
}

/// Authors and books, built in code.
func libraryModel() -> NSManagedObjectModel {
    let author = NSEntityDescription()
    author.name = "Author"
    author.managedObjectClassName = "CDTAuthor"
    let book = NSEntityDescription()
    book.name = "Book"
    book.managedObjectClassName = "CDTBook"

    let books = NSRelationshipDescription()
    books.name = "books"
    books.destinationEntity = book
    books.minCount = 0
    books.maxCount = 0
    books.deleteRule = .cascadeDeleteRule
    let writer = NSRelationshipDescription()
    writer.name = "author"
    writer.destinationEntity = author
    writer.maxCount = 1
    writer.deleteRule = .nullifyDeleteRule
    books.inverseRelationship = writer
    writer.inverseRelationship = books

    author.properties = [attribute("name", .string), attribute("age", .integer64), books]
    book.properties = [attribute("title", .string), attribute("pages", .integer32), attribute("rating", .double),
                       attribute("isFavorite", .boolean), attribute("published", .date), writer]
    let model = NSManagedObjectModel()
    model.entities = [author, book]
    return model
}

/// A new directory for store files.
func scratchDirectory() -> URL {
    let directory = FileManager.default.temporaryDirectory.appendingPathComponent("CoreDataTests-\(UUID().uuidString)")
    try! FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    return directory
}

/// Collects the notifications of a name from an object.
final class NotificationLog {
    private(set) var notifications: [Notification] = []
    private var token: NSObjectProtocol?

    init(_ name: Notification.Name, from object: AnyObject?) {
        token = NotificationCenter.default.addObserver(forName: name, object: object, queue: nil) { [unowned self] in
            notifications.append($0)
        }
    }

    deinit {
        if let token { NotificationCenter.default.removeObserver(token) }
    }
}

/// Records what a fetched results controller reports.
final class ResultsLog: NSObject, NSFetchedResultsControllerDelegate {
    var events: [String] = []

    func controllerWillChangeContent(_ controller: NSFetchedResultsController<any NSFetchRequestResult>) {
        events.append("will")
    }

    func controller(_ controller: NSFetchedResultsController<any NSFetchRequestResult>, didChange anObject: Any,
                    at indexPath: IndexPath?, for type: NSFetchedResultsChangeType, newIndexPath: IndexPath?) {
        let path = { (path: IndexPath?) in path.map { "\($0[0]).\($0[1])" } ?? "-" }
        events.append("\(type.rawValue):\(path(indexPath))>\(path(newIndexPath))")
    }

    func controller(_ controller: NSFetchedResultsController<any NSFetchRequestResult>, didChange sectionInfo: any NSFetchedResultsSectionInfo,
                    atSectionIndex sectionIndex: UInt, for type: NSFetchedResultsChangeType) {
        events.append("section \(type.rawValue):\(sectionIndex)")
    }

    func controllerDidChangeContent(_ controller: NSFetchedResultsController<any NSFetchRequestResult>) {
        events.append("did")
    }
}

/// Runs the main queue for a moment, for work a context schedules there.
func spinMainQueue() {
    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.2))
}

extension NSManagedObject {
    /// Makes an object of the class with -initWithContext:, sent as a message the way a program
    /// built against the SDK sends it. (A Swift subclass built against this framework's own module
    /// does not inherit `init(context:)`, which the module declares in an extension.)
    static func made(in context: NSManagedObjectContext) -> Self {
        typealias Initializer = @convention(c) (AnyObject, Selector, NSManagedObjectContext) -> Unmanaged<AnyObject>
        let selector = NSSelectorFromString("initWithContext:")
        let initializer = unsafeBitCast(class_getMethodImplementation(self, selector)!, to: Initializer.self)
        let allocated = (self as AnyObject).perform(NSSelectorFromString("alloc"))!.takeUnretainedValue()
        return initializer(allocated, selector, context).takeRetainedValue() as! Self
    }
}

// The test process also loads the system's Core Data, whose classes share these classes' names,
// and Swift finds generic Objective-C classes (NSFetchRequest, NSFetchedResultsController) by name,
// which can give the system's. These helpers make objects of this framework's own classes.

/// This framework's own class of a name.
func ownClass(_ name: String) -> AnyClass {
    let image = class_getImageName(NSEntityDescription.self)!
    let handle = dlopen(image, RTLD_LAZY | RTLD_NOLOAD)!
    return unsafeBitCast(dlsym(handle, "OBJC_CLASS_$_" + name)!, to: AnyClass.self)
}

/// Allocates an object of a class, to be initialized by an initializer sent as a message.
private func allocate(_ cls: AnyClass) -> AnyObject {
    (cls as AnyObject).perform(NSSelectorFromString("alloc"))!.takeUnretainedValue()
}

/// A fetch request of this framework's class for the named entity.
func ownFetchRequest<T: NSFetchRequestResult>(_ entityName: String, _ type: T.Type) -> NSFetchRequest<T> {
    typealias Initializer = @convention(c) (AnyObject, Selector, NSString) -> Unmanaged<AnyObject>
    let cls: AnyClass = ownClass("NSFetchRequest")
    let selector = NSSelectorFromString("initWithEntityName:")
    let initializer = unsafeBitCast(class_getMethodImplementation(cls, selector)!, to: Initializer.self)
    return unsafeBitCast(initializer(allocate(cls), selector, entityName as NSString).takeRetainedValue(), to: NSFetchRequest<T>.self)
}

/// A fetched results controller of this framework's class.
func ownResultsController<T: NSFetchRequestResult>(_ request: NSFetchRequest<T>, _ context: NSManagedObjectContext,
                                                    sectionNameKeyPath: String?) -> NSFetchedResultsController<T> {
    typealias Initializer = @convention(c) (AnyObject, Selector, AnyObject, NSManagedObjectContext, NSString?, NSString?) -> Unmanaged<AnyObject>
    let cls: AnyClass = ownClass("NSFetchedResultsController")
    let selector = NSSelectorFromString("initWithFetchRequest:managedObjectContext:sectionNameKeyPath:cacheName:")
    let initializer = unsafeBitCast(class_getMethodImplementation(cls, selector)!, to: Initializer.self)
    let made = initializer(allocate(cls), selector, request, context, sectionNameKeyPath as NSString?, nil).takeRetainedValue()
    return unsafeBitCast(made, to: NSFetchedResultsController<T>.self)
}
