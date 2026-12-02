//
//  StopwatchIntents.swift
//  Peticle
//
//  Created by Claire on 20/05/2025.
//

#if os(iOS)
import AppIntents

/// Siri AI: `.tool` lets Siri call this intent from a natural request
/// ("start a 45-minute walk"), with no App Shortcut phrase needed.
@AppIntent(.tool)
struct StartDogWalkIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "Start a dog walk activity"
    static var description = IntentDescription("Start tracking a dog walk with a goal. A notification pops up when it's time to go back. Without a goal, uses the daily walk goal.")

    /// A Swift `Duration` (App Intents, iOS 26+): a time span with a native
    /// duration picker, and Siri understands "half an hour".
    /// Optional: the widget button and "start a walk" use the daily goal.
    /// (Replaces StartDogWalkWithDailyGoalIntent: one action, one intent.)
    @Parameter(
        title: "Goal",
        description: "How long the walk should last. Leave empty to use the daily walk goal.",
        defaultUnit: .minutes
    )
    var goal: Duration?

    init() {}

    func perform() async -> some IntentResult {
        print("🛠️ Siri tool: start walk, goal: \(goal.map { "\($0)" } ?? "daily goal")")
        let minutes = if let goal {
            Int((Double(goal.components.seconds) / 60).rounded())
        } else {
            StopwatchViewModel.defaultGoalInMinutes
        }
        await StopwatchViewModel.shared.start(with: minutes)

        return .result()
    }
}

@AppIntent(.tool)
struct StopDogWalkIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "Stop the current dog walk activity"
    static var description = IntentDescription("Stop the walk in progress and save it. Returns the saved walk, so it can be rated with Update Walk Quality or get a note with Add Walk Note right after.")

    /// Returns the saved walk: Siri chains the next tools on it
    /// ("…it was wonderful, he met a new friend") instead of guessing which walk.
    func perform() async -> some ReturnsValue<DogWalkEntryEntity?> & ProvidesDialog {
        print("🛠️ Siri tool: stop walk")
        do {
            let walk = try await StopwatchViewModel.shared.saveEntryAndStopActivity()
            return .result(value: walk?.entity, dialog: "Your activity was registered")

        } catch {
            if let intentError = error as? IntentError {
                switch intentError {
                case .message(let message):
                    return .result(value: nil, dialog: "Something bad happened: \(message)")
                case .noEntity:
                    return .result(value: nil, dialog: "Something bad happened: Entity No Found")
                }

            } else {
                return .result(value: nil, dialog: "Something bad happened: \(error.localizedDescription)")
            }

        }
    }
}

#endif
