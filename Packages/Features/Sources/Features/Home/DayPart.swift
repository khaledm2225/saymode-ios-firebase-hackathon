import Foundation

/// The part of the day on the iPhone's clock. Home greets the user with it.
enum DayPart: Equatable, Sendable {
    case morning, afternoon, evening

    init(hour: Int) {
        switch hour {
        case 5..<12: self = .morning
        case 12..<17: self = .afternoon
        default: self = .evening
        }
    }

    init(date: Date, calendar: Calendar = .current) {
        self.init(hour: calendar.component(.hour, from: date))
    }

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
}
