import Domain
import Foundation

extension DayPart {
    /// "Good morning, Sarah", or "Good morning" when the user gave no name.
    func greeting(for name: String?) -> LocalizedStringResource {
        switch (self, name) {
        case (.morning, let name?): .features("home.greeting.morning.name \(name)")
        case (.morning, nil): .features("home.greeting.morning")
        case (.afternoon, let name?): .features("home.greeting.afternoon.name \(name)")
        case (.afternoon, nil): .features("home.greeting.afternoon")
        case (.evening, let name?): .features("home.greeting.evening.name \(name)")
        case (.evening, nil): .features("home.greeting.evening")
        }
    }

    /// The line under the question on Home's chat card.
    func chatInvitation(in languageName: String) -> LocalizedStringResource {
        switch self {
        case .morning: .features("home.chat.body.morning \(languageName)")
        case .afternoon: .features("home.chat.body.afternoon \(languageName)")
        case .evening: .features("home.chat.body.evening \(languageName)")
        }
    }
}
