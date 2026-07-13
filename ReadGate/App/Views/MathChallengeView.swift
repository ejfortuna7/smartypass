//
//  MathChallengeView.swift
//  MathGate — App target
//
//  Child-facing gate: 10 CONSECUTIVE correct multiplication answers.
//  One wrong answer resets the streak to zero. On success the shield is
//  lifted and the system re-locks in exactly 30 minutes via DeviceActivity.
//

import SwiftUI

extension ProblemDifficulty {
    /// Times-table range for multiplication and division.
    var tableRange: ClosedRange<Int> {
        switch self {
        case .easy: return 2...5
        case .medium: return 2...10
        case .hard: return 3...12
        }
    }
}

struct MathProblem: Equatable {
    let prompt: String
    let answer: Int
    /// Order-insensitive identity: "3 × 4" and "4 × 3" are the same problem
    /// to a kid, so they share a key and count as repeats of each other.
    let key: String

    init(prompt: String, answer: Int, key: String? = nil) {
        self.prompt = prompt
        self.answer = answer
        self.key = key ?? prompt
    }

    /// Generates a problem from the parent-enabled operations at the
    /// parent-selected difficulty, avoiding anything in `excluding`
    /// (the recently shown problems). Bounded re-roll so small pools
    /// (easy times tables) can never spin forever.
    static func random(from operations: Set<MathOperation>,
                       difficulty: ProblemDifficulty,
                       excluding recentKeys: Set<String> = []) -> MathProblem {
        for _ in 0..<80 {
            let candidate = generate(from: operations, difficulty: difficulty)
            if !recentKeys.contains(candidate.key) { return candidate }
        }
        return generate(from: operations, difficulty: difficulty)
    }

    /// Every level is mental-math friendly: division is built from a
    /// multiplication pair so answers are always whole numbers, and
    /// subtraction never goes negative.
    private static func generate(from operations: Set<MathOperation>,
                                 difficulty: ProblemDifficulty) -> MathProblem {
        switch operations.randomElement() ?? .multiplication {
        case .addition:
            let a: Int, b: Int
            switch difficulty {
            case .easy:
                a = Int.random(in: 1...9); b = Int.random(in: 1...(10 - a))
            case .medium:
                a = Int.random(in: 3...20); b = Int.random(in: 3...20)
            case .hard:
                a = Int.random(in: 12...79); b = Int.random(in: 12...(99 - a < 12 ? 20 : 99 - a))
            }
            return MathProblem(prompt: "\(a) + \(b)", answer: a + b,
                               key: "+\(min(a, b)),\(max(a, b))")
        case .subtraction:
            let top: ClosedRange<Int>
            switch difficulty {
            case .easy: top = 3...10
            case .medium: top = 8...30
            case .hard: top = 25...99
            }
            let a = Int.random(in: top), b = Int.random(in: 1...(a - 1))
            return MathProblem(prompt: "\(a) − \(b)", answer: a - b)
        case .multiplication:
            let r = difficulty.tableRange
            let a = Int.random(in: r), b = Int.random(in: r)
            return MathProblem(prompt: "\(a) × \(b)", answer: a * b,
                               key: "×\(min(a, b)),\(max(a, b))")
        case .division:
            let r = difficulty.tableRange
            let divisor = Int.random(in: r), quotient = Int.random(in: r)
            return MathProblem(prompt: "\(divisor * quotient) ÷ \(divisor)", answer: quotient)
        }
    }
}

@MainActor
final class MathChallengeModel: ObservableObject {
    @Published private(set) var requiredStreak = MathGateConfig.defaultRequiredStreak
    @Published private(set) var operations: Set<MathOperation> = [.multiplication]
    @Published private(set) var difficulty = ProblemDifficulty.medium
    @Published private(set) var problem = MathProblem.random(from: [.multiplication], difficulty: .medium)
    @Published private(set) var streak = 0
    @Published private(set) var correctCount = 0
    @Published private(set) var isUnlocked = false
    @Published private(set) var unlockExpiry: Date?
    @Published var input = ""
    @Published var feedback: Feedback?

    enum Feedback { case correct, wrong, unlockFailed(String) }

    private let scheduler = UnlockScheduler()
    private let selectionStore = SelectionStore()

    /// Recently shown problem keys — newest last. Problems are drawn
    /// excluding this window so a child never sees the same problem
    /// twice within a streak.
    private var recentKeys: [String] = []

    init() {
        refreshUnlockState()
        advanceProblem()
    }

    private func advanceProblem() {
        // Exclude at least the length of one full streak, so a complete
        // unlock run never contains a duplicate.
        let window = max(requiredStreak - 1, 9)
        problem = .random(from: operations, difficulty: difficulty,
                          excluding: Set(recentKeys.suffix(window)))
        recentKeys.append(problem.key)
        if recentKeys.count > 40 { recentKeys.removeFirst(recentKeys.count - 40) }
    }

    /// Source of truth is the App Group, not memory — survives relaunches
    /// and picks up parent settings changes.
    func refreshUnlockState() {
        requiredStreak = selectionStore.requiredStreak
        operations = selectionStore.enabledOperations
        difficulty = selectionStore.difficulty
        if let expiry = selectionStore.rewardExpiry, expiry > Date() {
            isUnlocked = true
            unlockExpiry = expiry
        } else {
            // Failsafe: if the reward window expired but the system extension
            // failed to re-lock (its callback was dropped or delayed), re-assert
            // the shield from the app the moment we notice.
            if selectionStore.rewardExpiry != nil {
                selectionStore.rewardExpiry = nil
                ShieldController().applyStoredShield()
                UnlockLiveActivity.endAll()
            }
            isUnlocked = false
            unlockExpiry = nil
        }
    }

    func submit() {
        guard let value = Int(input.trimmingCharacters(in: .whitespaces)) else { return }
        defer { input = "" }

        if value == problem.answer {
            streak += 1
            correctCount += 1   // fires the confetti burst
            feedback = .correct
            if streak >= requiredStreak {
                unlock()
            }
        } else {
            streak = 0                      // strict: any miss resets the streak
            feedback = .wrong
        }
        advanceProblem()
    }

    private func unlock() {
        do {
            try scheduler.grantUnlock() // duration = parent-configured setting
            streak = 0
            refreshUnlockState()
            // Pin the countdown to the Dynamic Island / Lock Screen,
            // just like a running timer.
            if let expiry = unlockExpiry {
                UnlockLiveActivity.start(until: expiry)
            }
        } catch {
            feedback = .unlockFailed(error.localizedDescription)
        }
    }
}

struct MathChallengeView: View {
    @StateObject private var model = MathChallengeModel()

    var body: some View {
        VStack(spacing: 24) {
            if model.isUnlocked {
                unlockedView
            } else {
                challengeView
            }
        }
        .padding()
        .navigationTitle("MathGate")
        .onReceive(Timer.publish(every: 5, on: .main, in: .common).autoconnect()) { _ in
            // UI refresh only — actual re-locking is done by the system extension.
            model.refreshUnlockState()
        }
    }

    private var unlockedView: some View {
        VStack(spacing: 16) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 64))
                .foregroundStyle(.green)
            Text("You did it!").font(.largeTitle.bold())
            Text("Your apps are unlocked.")
                .font(.title3)
                .foregroundStyle(.secondary)

            if let expiry = model.unlockExpiry {
                TimelineView(.periodic(from: .now, by: 1)) { _ in
                    Text(Self.countdown(until: expiry))
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .contentTransition(.numericText())
                }
                Text("Locks again at \(expiry.formatted(date: .omitted, time: .shortened))")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            VStack(spacing: 8) {
                Image(systemName: "hand.point.up.left.fill")
                    .font(.title2)
                    .foregroundStyle(.green)
                Text("Swipe up to leave MathGate\nand enjoy your apps!")
                    .font(.headline)
                    .multilineTextAlignment(.center)
            }
            .padding(20)
            .frame(maxWidth: .infinity)
            .background(.green.opacity(0.12), in: RoundedRectangle(cornerRadius: 20))
            .padding(.top, 8)
        }
    }

    private static func countdown(until expiry: Date) -> String {
        let s = max(0, Int(expiry.timeIntervalSinceNow.rounded()))
        return String(format: "%d:%02d", s / 60, s % 60)
    }

    private var challengeView: some View {
        VStack(spacing: 0) {
            Gauge(value: Double(min(model.streak, model.requiredStreak)),
                  in: 0...Double(model.requiredStreak)) {
                Text("Streak")
            } currentValueLabel: {
                Text("\(model.streak) / \(model.requiredStreak)")
            }
            .gaugeStyle(.accessoryLinear)
            .tint(.green)

            Spacer(minLength: 12)

            VStack(spacing: 20) {
                Text(model.problem.prompt)
                    .font(.system(size: 56, weight: .bold, design: .rounded))
                    .contentTransition(.numericText())
                    .overlay { ConfettiBurst(trigger: model.correctCount) }

                Text(model.input.isEmpty ? " " : model.input)
                    .font(.system(size: 30, weight: .semibold, design: .rounded))
                    .frame(minWidth: 120)
                    .padding(.vertical, 4)
                    .overlay(alignment: .bottom) {
                        Rectangle().frame(height: 2).foregroundStyle(.secondary)
                    }

                feedbackView
            }

            Spacer(minLength: 12)

            answerKeypad
        }
    }

    /// Built-in kid-sized keypad — always visible, no system keyboard,
    /// no autocorrect bar, targets big enough for small fingers.
    private var answerKeypad: some View {
        VStack(spacing: 10) {
            ForEach([[1, 2, 3], [4, 5, 6], [7, 8, 9]], id: \.self) { row in
                HStack(spacing: 10) {
                    ForEach(row, id: \.self) { digit in digitKey(digit) }
                }
            }
            HStack(spacing: 10) {
                Button {
                    model.input = String(model.input.dropLast())
                } label: {
                    Image(systemName: "delete.left")
                        .font(.title2)
                        .frame(width: 76, height: 54)
                }
                .buttonStyle(.bordered)

                digitKey(0)

                Button {
                    model.submit()
                } label: {
                    Image(systemName: "checkmark")
                        .font(.title2.bold())
                        .frame(width: 76, height: 54)
                }
                .buttonStyle(.borderedProminent)
                .tint(.green)
                .disabled(model.input.isEmpty)
            }
        }
        .padding(.bottom, 4)
    }

    private func digitKey(_ digit: Int) -> some View {
        Button {
            if model.input.count < 4 { model.input.append(String(digit)) }
        } label: {
            Text("\(digit)")
                .font(.title.weight(.semibold))
                .frame(width: 76, height: 54)
        }
        .buttonStyle(.bordered)
    }

    @ViewBuilder
    private var feedbackView: some View {
        switch model.feedback {
        case .correct:
            Label("Correct!", systemImage: "checkmark.circle.fill")
                .foregroundStyle(.green)
        case .wrong:
            Label("Wrong — streak reset to 0", systemImage: "xmark.circle.fill")
                .foregroundStyle(.red)
        case .unlockFailed(let message):
            Label("Unlock failed: \(message)", systemImage: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)
        case nil:
            EmptyView()
        }
    }
}

// MARK: - Confetti

/// Lightweight firework burst — fires whenever `trigger` increments.
/// Pure SwiftUI, no dependencies; particles clean themselves up.
struct ConfettiBurst: View {
    let trigger: Int
    @State private var particles: [Particle] = []

    struct Particle: Identifiable {
        let id = UUID()
        let angle: Double
        let distance: CGFloat
        let color: Color
        let size: CGFloat
        let spin: Double
        let isRound: Bool
    }

    private static let palette: [Color] = [.green, .orange, .pink, .blue, .yellow, .purple]

    var body: some View {
        ZStack {
            ForEach(particles) { ConfettiParticleView(particle: $0) }
        }
        .allowsHitTesting(false)
        .onChange(of: trigger) { _, _ in fire() }
    }

    private func fire() {
        particles = (0..<18).map { i in
            Particle(
                angle: (Double(i) / 18) * 2 * .pi + .random(in: -0.15...0.15),
                distance: .random(in: 70...130),
                color: Self.palette.randomElement()!,
                size: .random(in: 6...11),
                spin: .random(in: 180...540),
                isRound: Bool.random()
            )
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) {
            particles.removeAll()
        }
    }
}

private struct ConfettiParticleView: View {
    let particle: ConfettiBurst.Particle
    @State private var flown = false

    var body: some View {
        Group {
            if particle.isRound {
                Circle().fill(particle.color)
            } else {
                RoundedRectangle(cornerRadius: 2).fill(particle.color)
            }
        }
        .frame(width: particle.size, height: particle.size)
        .rotationEffect(.degrees(flown ? particle.spin : 0))
        .offset(x: flown ? cos(particle.angle) * particle.distance : 0,
                y: flown ? sin(particle.angle) * particle.distance : 0)
        .opacity(flown ? 0 : 1)
        .onAppear {
            withAnimation(.easeOut(duration: 0.75)) { flown = true }
        }
    }
}
