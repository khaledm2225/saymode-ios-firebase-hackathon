import Domain
import Foundation

extension DayPart {
    /// "Good morning, Sarah", or "Good morning" when the user gave no name.
    func greeting(for name: String?) -> LocalizedStringResource {
        switch (self, name) {
        case (.morning, let name?): .catalog("home.greeting.morning.name \(name)")
        case (.morning, nil): .catalog("home.greeting.morning")
        case (.afternoon, let name?): .catalog("home.greeting.afternoon.name \(name)")
        case (.afternoon, nil): .catalog("home.greeting.afternoon")
        case (.evening, let name?): .catalog("home.greeting.evening.name \(name)")
        case (.evening, nil): .catalog("home.greeting.evening")
        }
    }

    /// The line under the question on Home's chat card.
    func chatInvitation(in languageName: String) -> LocalizedStringResource {
        switch self {
        case .morning: .catalog("home.chat.body.morning \(languageName)")
        case .afternoon: .catalog("home.chat.body.afternoon \(languageName)")
        case .evening: .catalog("home.chat.body.evening \(languageName)")
        }
    }
}
