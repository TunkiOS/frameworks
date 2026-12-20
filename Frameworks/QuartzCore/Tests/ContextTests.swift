import Foundation
import QuartzCore

/// Contexts are found by id, hosts keep what they are given, and a package loads empty.
func runContextTests() {
    let context = CAContext.remoteContext(options: ["name": "test"])
    check(context.contextId != 0 && context.isValid, "a context has an id")
    check(context.options?["name"] as? String == "test", "and its options")
    check(CAContext.context(id: context.contextId) === context, "it is found by its id")
    check(CAContext.allContexts().contains { $0 === context }, "and listed")
    check(CAContext.context(id: context.contextId &+ 1) == nil || context.contextId &+ 1 == 0, "other ids find none")
    check(context.colorSpace != nil && !context.isSecure && context.level == 0 && context.eventMask == 0, "context defaults")

    let root = CALayer()
    context.layer = root
    check(context.layer === root, "the root layer is kept")
    context.invalidate()
    check(context.layer == nil && CAContext.context(id: context.contextId) === context, "invalidating drops the layer and leaves the context listed")
    context.isSecure = true
    context.level = 3
    context.eventMask = 7
    check(context.isSecure && context.level == 3 && context.eventMask == 7, "settings are kept")
    let other = CAContext.remoteContext(options: nil)
    check(other.contextId != context.contextId, "ids differ")

    let host = CALayerHost()
    check(host.contextId == 0 && !host.inheritsSecurity && host.hostedContextGravity == nil, "host defaults")
    host.contextId = context.contextId
    host.preservesFlip = true
    host.hostedContextGravity = "center"
    let copy = host.presentation() ?? host
    check(copy.contextId == context.contextId && copy.preservesFlip && copy.hostedContextGravity == "center", "a copy keeps the host's settings")

    let package = try? CAPackage.package(data: Data(), type: .archive, options: nil)
    check(package?.rootLayer != nil && package?.rootLayer?.sublayers == nil, "a package has an empty root layer")
    check(package?.isGeometryFlipped == false && package?.publishedObject(withName: "x") == nil, "and publishes nothing")
}
