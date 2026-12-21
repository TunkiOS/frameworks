import Foundation

@objc @implementation
extension NSPropertyMapping {
    @objc(name)
    var name: String? {
        get { fatalError("not implemented") }
        set { fatalError("not implemented") }
    }

    @objc(valueExpression)
    var valueExpression: NSExpression? {
        get { fatalError("not implemented") }
        set { fatalError("not implemented") }
    }

    @objc(userInfo)
    var userInfo: [AnyHashable : Any]? {
        get { fatalError("not implemented") }
        set { fatalError("not implemented") }
    }
}
