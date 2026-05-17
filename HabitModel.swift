import Foundation
import SwiftData

@Model
final class HabitModel {
    var habitName: String
    var currentStreak: Int
    var lastCompletedDate: Date?

    init(habitName: String, currentStreak: Int = 0, lastCompletedDate: Date? = nil) {
        self.habitName = habitName
        self.currentStreak = currentStreak
        self.lastCompletedDate = lastCompletedDate
    }

    var isCompletedToday: Bool {
        guard let lastCompletedDate else { return false }
        return Calendar.current.isDateInToday(lastCompletedDate)
    }

    func resetIfNeeded(now: Date = .now) {
        guard let lastCompletedDate else { return }
        if now.timeIntervalSince(lastCompletedDate) > 86_400 {
            currentStreak = 0
        }
    }

    func toggleCompletionForToday(now: Date = .now) {
        if isCompletedToday {
            if currentStreak > 0 {
                currentStreak -= 1
            }
            lastCompletedDate = nil
        } else {
            currentStreak += 1
            lastCompletedDate = now
        }
    }
}
