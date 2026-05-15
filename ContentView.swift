import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \HabitModel.habitName, order: .forward) private var habits: [HabitModel]

    private let maxHabits = 3

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 20) {
                header

                if habits.isEmpty {
                    emptyState
                } else {
                    ForEach(Array(habits.prefix(maxHabits))) { habit in
                        HabitCard(habit: habit) {
                            completeHabit(habit)
                        }
                    }
                }

                Spacer(minLength: 12)
                settingsFooter
            }
            .padding(.horizontal, 18)
            .padding(.top, 22)
            .padding(.bottom, 12)
        }
        .onAppear {
            enforceLimitAndResetStreaks()
            seedHabitsIfNeeded()
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("VigorHabit")
                .font(.system(size: 36, weight: .heavy, design: .rounded))
                .foregroundStyle(.white)

            Text("Discipline, distilled.")
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundStyle(.white.opacity(0.75))
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Text("No active habits")
                .font(.system(size: 20, weight: .heavy, design: .rounded))
                .foregroundStyle(.white)

            Text("Three premium habits are generated automatically.")
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .multilineTextAlignment(.center)
                .foregroundStyle(.white.opacity(0.7))
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .glassCardStyle()
    }

    private var settingsFooter: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Settings")
                .font(.system(size: 18, weight: .heavy, design: .rounded))
                .foregroundStyle(.white)

            HStack {
                Text("Pro Status")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.75))

                Spacer()

                Text("VigorHabit Premium: Active")
                    .font(.system(size: 14, weight: .heavy, design: .rounded))
                    .foregroundStyle(Color(red: 0.196, green: 0.804, blue: 0.196))
            }
        }
        .padding(16)
        .glassCardStyle()
    }

    private func completeHabit(_ habit: HabitModel) {
        let haptic = UIImpactFeedbackGenerator(style: .heavy)
        haptic.impactOccurred()

        withAnimation(.spring(response: 0.28, dampingFraction: 0.78)) {
            habit.toggleCompletionForToday()
        }
    }

    private func enforceLimitAndResetStreaks() {
        for habit in habits {
            habit.resetIfNeeded()
        }

        if habits.count > maxHabits {
            let overflow = habits.dropFirst(maxHabits)
            for habit in overflow {
                modelContext.delete(habit)
            }
        }

        try? modelContext.save()
    }

    private func seedHabitsIfNeeded() {
        guard habits.isEmpty else { return }

        ["Morning Training", "Deep Work", "Night Reflection"].forEach {
            modelContext.insert(HabitModel(habitName: $0))
        }
        try? modelContext.save()
    }
}

private struct HabitCard: View {
    @Bindable var habit: HabitModel
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(habit.habitName)
                        .font(.system(size: 20, weight: .heavy, design: .rounded))
                        .foregroundStyle(.white)

                    Text("Streak: \(habit.currentStreak) day\(habit.currentStreak == 1 ? "" : "s")")
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.75))
                }

                Spacer()

                Text(habit.isCompletedToday ? "Completed" : "Complete")
                    .font(.system(size: 14, weight: .heavy, design: .rounded))
                    .foregroundStyle(habit.isCompletedToday ? .black : .white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(habit.isCompletedToday ? Color(red: 0.196, green: 0.804, blue: 0.196) : Color.white.opacity(0.1))
                    .clipShape(Capsule())
            }
            .padding(18)
            .glassCardStyle()
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(habit.isCompletedToday ? Color(red: 0.196, green: 0.804, blue: 0.196).opacity(0.85) : Color.white.opacity(0.1), lineWidth: 1)
            )
            .animation(.easeInOut(duration: 0.2), value: habit.isCompletedToday)
        }
        .buttonStyle(.plain)
    }
}

private extension View {
    func glassCardStyle() -> some View {
        self
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
            )
            .blur(radius: 0.0)
    }
}
