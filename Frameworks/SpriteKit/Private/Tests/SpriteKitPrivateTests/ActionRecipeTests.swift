import SpriteCore
import SpriteGraph
import Testing
@testable import SpriteKitPrivate

/// Reads the fields a recipe wrote.
private struct FieldReader: ActionRecipe.Reader {
    let fields: [String: ActionRecipe.Field]
    func number(_ key: String) -> Double { if case .number(let value)? = fields[key] { value } else { 0 } }
    func flag(_ key: String) -> Bool { if case .flag(let value)? = fields[key] { value } else { false } }
    func size(_ key: String) -> (width: Double, height: Double) { if case let .size(width, height)? = fields[key] { (width, height) } else { (0, 0) } }
}

private let recipes: [ActionRecipe] = [
    .move(x: 3, y: 4, relative: true), .move(x: 3, y: nil, relative: false), .move(x: nil, y: 4, relative: false),
    .rotate(1, relative: true, shortest: false), .rotate(1, relative: false, shortest: true),
    .resize(width: 3, height: 4, relative: true), .resize(width: nil, height: 4, relative: false),
    .scale(x: 2, y: 4, relative: true), .scale(x: 2, y: nil, relative: false), .scaleToSize(width: 5, height: 6),
    .fade(1, back: 0, relative: false), .fade(0.25, back: -0.25, relative: true),
    .speed(2, relative: true), .speed(2, relative: false), .strength(3, relative: false), .falloff(4, relative: true),
    .hide(true), .hide(false), .colorize(red: 1, green: 0.5, blue: 0.25, alpha: 1, mix: 0.75), .blend(0.5), .wait, .remove,
]

@Test(arguments: recipes) func aRecipeReadsBackFromItsFields(_ recipe: ActionRecipe) {
    let reader = FieldReader(fields: recipe.fields(isReversal: false))
    #expect(ActionRecipe(className: recipe.className, reader: reader) == recipe)
}

// A relative change is undone by its reverse; an action to a target keeps it.
@Test func reversesUndoRelativeChanges() {
    #expect(ActionRecipe.move(x: 3, y: 4, relative: true).reversed == .move(x: -3, y: -4, relative: true))
    #expect(ActionRecipe.move(x: 3, y: 4, relative: false).reversed == .move(x: 3, y: 4, relative: false))
    #expect(ActionRecipe.scale(x: 2, y: 4, relative: true).reversed == .scale(x: 0.5, y: 0.25, relative: true))
    #expect(ActionRecipe.scale(x: 0, y: 1, relative: true).reversed == .scale(x: 0, y: 1, relative: true))
    #expect(ActionRecipe.fade(1, back: 0, relative: false).reversed == .fade(0, back: 1, relative: false))
    #expect(ActionRecipe.hide(true).reversed == .hide(false))
    #expect(ActionRecipe.wait.reversed == .wait)
}

@Test func fieldsHoldTheTargetAndItsReverse() {
    let move = ActionRecipe.move(x: 3, y: nil, relative: true).fields(isReversal: true)
    #expect(move["_posTarget.x"] == .number(3) && move["_posTargetReversed.x"] == .number(-3))
    #expect(move["_useX"] == .flag(true) && move["_useY"] == .flag(false))
    #expect(move["_isRelative"] == .flag(true) && move["_isReversed"] == .flag(true))
    // These kinds write their flags as numbers.
    let speed = ActionRecipe.speed(4, relative: true).fields(isReversal: true)
    #expect(speed["_speedTarget"] == .number(4) && speed["_speedTargetReversed"] == .number(0.25))
    #expect(speed["_isRelative"] == .number(1) && speed["_isReversed"] == .number(1))
    #expect(ActionRecipe.scale(x: 1, y: 1, relative: true).fields(isReversal: false)["_targetSize"] == .size(width: 100, height: 100))
    #expect(ActionRecipe.wait.fields(isReversal: false).isEmpty)
}

@Test func otherClassesHaveNoRecipe() {
    #expect(ActionRecipe(className: "SKSequence", reader: FieldReader(fields: [:])) == nil)
    #expect(ActionRecipe(className: "", reader: FieldReader(fields: [:])) == nil)
}

// The engine's action lasts as long as asked, whatever the number.
@Test(arguments: recipes) func actionsLastAsLongAsAsked(_ recipe: ActionRecipe) {
    let isInstant = switch recipe { case .hide, .remove: true; default: false }
    #expect(recipe.action(seconds: 2).duration.map(ActionModel.seconds) == (isInstant ? 0 : 2))
    #expect(recipe.action(seconds: .nan).duration.map(ActionModel.seconds) == 0)
}
