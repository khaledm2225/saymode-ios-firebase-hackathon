import Foundation

/// The part of the day on the user's clock.
public enum DayPart: String, Equatable, Sendable {
    case morning, afternoon, evening

    public init(hour: Int) {
        switch hour {
        case 5..<12: self = .morning
        case 12..<17: self = .afternoon
        default: self = .evening
        }
    }

    public init(date: Date, calendar: Calendar = .current) {
        self.init(hour: calendar.component(.hour, from: date))
    }
}
