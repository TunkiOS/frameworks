import Foundation

@objc @implementation
extension NSFetchRequestExpression {
    @objc(expressionForFetch:context:countOnly:)
    class func expression(forFetch fetch: NSExpression, context: NSExpression, countOnly countFlag: Bool) -> NSExpression {
        fatalError("not implemented")
    }

    @objc(requestExpression)
    var requestExpression: NSExpression { fatalError("not implemented") }

    @objc(contextExpression)
    var contextExpression: NSExpression { fatalError("not implemented") }

    @objc(countOnlyRequest)
    var isCountOnlyRequest: Bool { @objc(isCountOnlyRequest) get { fatalError("not implemented") } }
}
