import Domain

/// The question on Home's chat card before the chat starts.
/// It is written in the language being learned, so it is content and not a translated interface text.
enum ChatOpener {
    static func question(in language: Language, at dayPart: DayPart) -> String {
        switch (language, dayPart) {
        case (.english, .morning): "How is your morning going?"
        case (.english, .afternoon): "How is your afternoon going?"
        case (.english, .evening): "How is your evening going?"
        case (.spanish, .morning): "¿Qué tal tu mañana?"
        case (.spanish, .afternoon): "¿Qué tal tu tarde?"
        case (.spanish, .evening): "¿Qué tal tu noche?"
        case (.french, .morning): "Comment se passe ta matinée ?"
        case (.french, .afternoon): "Comment se passe ton après-midi ?"
        case (.french, .evening): "Comment se passe ta soirée ?"
        case (.german, .morning): "Wie läuft dein Morgen?"
        case (.german, .afternoon): "Wie läuft dein Nachmittag?"
        case (.german, .evening): "Wie läuft dein Abend?"
        }
    }
}
