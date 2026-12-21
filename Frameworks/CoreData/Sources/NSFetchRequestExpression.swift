import Foundation
import CoreDataPrivate

@objc @implementation
extension NSFetchRequestExpression {
    @nonobjc final private var storedRequest: NSExpression = NSExpression(forConstantValue: nil)
    @nonobjc final private var storedContext: NSExpression = NSExpression(forConstantValue: nil)
    @nonobjc final private var storedCountOnly = false

    /// Makes an expression that, evaluated, runs the fetch request one expression gives in the
    /// context the other gives, yielding the matches or, with `countFlag`, their number.
    @objc(expressionForFetch:context:countOnly:)
    class func expression(forFetch fetch: NSExpression, context: NSExpression, countOnly countFlag: Bool) -> NSExpression {
        let expression = NSFetchRequestExpression(expressionType: NSExpression.ExpressionType(rawValue: UInt(NSFetchRequestExpressionType.rawValue))!)
        expression.storedRequest = fetch
        expression.storedContext = context
        expression.storedCountOnly = countFlag
        return expression
    }

    /// Makes an expression of a type; a fetch expression's parts are set by the class method.
    public override init(expressionType type: NSExpression.ExpressionType) {
        super.init(expressionType: type)
    }

    /// The expression that gives the fetch request.
    @objc(requestExpression)
    var requestExpression: NSExpression { storedRequest }

    /// The expression that gives the context.
    @objc(contextExpression)
    var contextExpression: NSExpression { storedContext }

    /// Whether evaluating gives only the number of matches.
    @objc(countOnlyRequest)
    var isCountOnlyRequest: Bool { @objc(isCountOnlyRequest) get { storedCountOnly } }

    /// Runs the fetch: both expressions are evaluated with the object and bindings, then the request
    /// is run in the context. Gives an array of results, or an NSNumber count; nil when either value
    /// is missing or the fetch fails.
    public override func expressionValue(with object: Any?, context: NSMutableDictionary?) -> Any? {
        let requestValue = storedRequest.expressionValue(with: object, context: context)
        guard let request = requestValue as? NSPersistentStoreRequest, request.requestType == .fetchRequestType,
              let managedContext = storedContext.expressionValue(with: object, context: context) as? NSManagedObjectContext
        else { return nil }
        let fetch = unsafeDowncast(request, to: NSFetchRequest<any NSFetchRequestResult>.self)
        if storedCountOnly {
            guard let count = try? managedContext.count(for: fetch) else { return nil }
            return NSNumber(value: count)
        }
        return try? managedContext.fetch(fetch)
    }

    /// The expression in predicate format: FETCH(request, context, YES or NO).
    public override var description: String {
        "FETCH(\(storedRequest.description), \(storedContext.description), \(storedCountOnly ? "YES" : "NO"))"
    }

    /// Another expression of the same request, context and count flag.
    public override func copy(with zone: NSZone? = nil) -> Any {
        NSFetchRequestExpression.expression(forFetch: storedRequest, context: storedContext, countOnly: storedCountOnly)
    }

    /// Equal to another fetch expression of equal request and context expressions and count flag.
    public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NSFetchRequestExpression else { return false }
        return other.storedCountOnly == storedCountOnly && other.storedRequest.isEqual(storedRequest) && other.storedContext.isEqual(storedContext)
    }

    /// A hash of the request and context expressions.
    public override var hash: Int {
        storedRequest.hash ^ storedContext.hash &+ (storedCountOnly ? 1 : 0)
    }

    /// Archives the expression's type, then its two expressions and count flag.
    public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        coder.encodeObject(storedRequest, forKey: .requestExpression)
        coder.encodeObject(storedContext, forKey: .contextExpression)
        coder.encodeBool(storedCountOnly, forKey: .countOnly)
    }

    /// Reads an expression archived by -encodeWithCoder:.
    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        storedRequest = coder.decodeExpression(.requestExpression) ?? NSExpression(forConstantValue: nil)
        storedContext = coder.decodeExpression(.contextExpression) ?? NSExpression(forConstantValue: nil)
        storedCountOnly = coder.decodeFlag(.countOnly)
    }
}
