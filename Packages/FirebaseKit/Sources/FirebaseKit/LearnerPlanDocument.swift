import Domain

/// Turns a learner plan into the fields of its `Users` document, and back.
/// What comes back from the server is checked like any other outside input.
enum LearnerPlanDocument {
    static func fields(for plan: LearnerPlan) -> [String: Any] {
        var fields: [String: Any] = [
            "learningLanguage": plan.learningLanguage.rawValue,
            "ownLanguage": plan.ownLanguage.rawValue,
            "level": plan.level.rawValue,
            "goals": plan.goals.map(\.rawValue).sorted()
        ]
        fields["name"] = plan.name
        return fields
    }

    static func plan(from fields: [String: Any]) -> LearnerPlan? {
        guard let learningLanguage = (fields["learningLanguage"] as? String).flatMap(Language.init(rawValue:)),
              let ownLanguage = (fields["ownLanguage"] as? String).flatMap(Language.init(rawValue:)),
              let level = (fields["level"] as? String).flatMap(Level.init(rawValue:)),
              let goalNames = fields["goals"] as? [String]
        else { return nil }

        return try? LearnerPlan(
            name: fields["name"] as? String,
            learningLanguage: learningLanguage,
            ownLanguage: ownLanguage,
            level: level,
            goals: Set(goalNames.compactMap(Goal.init(rawValue:)))
        )
    }
}
