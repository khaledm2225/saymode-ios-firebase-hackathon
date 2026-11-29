/// What can go wrong while a model writes an answer. Screens react to these.
public enum AnswerError: Error, Equatable {
    /// Only the cloud model can answer, and the user has not allowed it yet.
    case cloudPermissionNeeded
    case emptyAnswer
}
