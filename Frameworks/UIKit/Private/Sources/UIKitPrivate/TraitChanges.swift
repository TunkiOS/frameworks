/// Which trait change registrations a change reaches, and how many arguments
/// a registered action takes.
public enum TraitChangeMatching {
    /// The positions, in order, of the registrations that watch at least one
    /// of the changed traits.
    public static func registrations(_ watched: [Set<String>], changed: Set<String>) -> [Int] {
        watched.indices.filter { !watched[$0].isDisjoint(with: changed) }
    }

    /// The number of arguments an action's selector takes, from its colons,
    /// at most two: the environment, then its traits before the change.
    public static func argumentCount(of selector: String) -> Int {
        min(selector.filter { $0 == ":" }.count, 2)
    }
}
