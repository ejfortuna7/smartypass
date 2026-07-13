//
//  ReadChallengeView.swift
//  ReadGate — App target
//
//  Child-facing gate: N CONSECUTIVE correct sight-word answers.
//  The device SPEAKS a word; the child taps the matching word among four.
//  One wrong tap resets the streak. On success the shield is lifted and
//  the system re-locks automatically via DeviceActivity.
//

import SwiftUI
import AVFoundation

// MARK: - Word lists (Dolch sight words, public domain)

enum SightWords {
    static let lists: [SightWordLevel: [String]] = [
        .prePrimer: [
            "a", "and", "away", "big", "blue", "can", "come", "down", "find",
            "for", "funny", "go", "help", "here", "I", "in", "is", "it",
            "jump", "little", "look", "make", "me", "my", "not", "one",
            "play", "red", "run", "said", "see", "the", "three", "to",
            "two", "up", "we", "where", "yellow", "you"
        ],
        .primer: [
            "all", "am", "are", "at", "ate", "be", "black", "brown", "but",
            "came", "did", "do", "eat", "four", "get", "good", "have", "he",
            "into", "like", "must", "new", "no", "now", "on", "our", "out",
            "please", "pretty", "ran", "ride", "saw", "say", "she", "so",
            "soon", "that", "there", "they", "this", "too", "under", "want",
            "was", "well", "went", "what", "white", "who", "will", "with", "yes"
        ],
        .grade1: [
            "after", "again", "an", "any", "as", "ask", "by", "could",
            "every", "fly", "from", "give", "going", "had", "has", "her",
            "him", "his", "how", "just", "know", "let", "live", "may", "of",
            "old", "once", "open", "over", "put", "round", "some", "stop",
            "take", "thank", "them", "then", "think", "walk", "were", "when"
        ],
        .grade2: [
            "always", "around", "because", "been", "before", "best", "both",
            "buy", "call", "cold", "does", "don't", "fast", "first", "five",
            "found", "gave", "goes", "green", "its", "made", "many", "off",
            "or", "pull", "read", "right", "sing", "sit", "sleep", "tell",
            "their", "these", "those", "upon", "us", "use", "very", "wash",
            "which", "why", "wish", "work", "would", "write", "your"
        ],
        .grade3: [
            "about", "better", "bring", "carry", "clean", "cut", "done",
            "draw", "drink", "eight", "fall", "far", "full", "got", "grow",
            "hold", "hot", "hurt", "if", "keep", "kind", "laugh", "light",
            "long", "much", "myself", "never", "only", "own", "pick",
            "seven", "shall", "show", "six", "small", "start", "ten",
            "today", "together", "try", "warm"
        ]
    ]

    static func pool(for levels: Set<SightWordLevel>) -> [String] {
        levels.flatMap { lists[$0] ?? [] }
    }
}

// MARK: - Challenge

struct WordChallenge: Equatable {
    let target: String
    let choices: [String]
    var key: String { target.lowercased() }

    /// Builds a round from the parent-enabled lists at the parent-selected
    /// difficulty, avoiding recently used targets. Distractor selection is
    /// what difficulty controls: easy rounds mix visually distinct words,
    /// hard rounds prefer look-alikes (same first letter / similar length).
    static func random(from levels: Set<SightWordLevel>,
                       difficulty: ProblemDifficulty,
                       excluding recentKeys: Set<String> = []) -> WordChallenge {
        let pool = SightWords.pool(for: levels)
        guard pool.count >= 4 else {
            // Degenerate configuration; fall back to the pre-primer list.
            return random(from: [.prePrimer], difficulty: difficulty, excluding: recentKeys)
        }

        var target = pool.randomElement()!
        for _ in 0..<80 where recentKeys.contains(target.lowercased()) {
            target = pool.randomElement()!
        }

        let others = pool.filter { $0.lowercased() != target.lowercased() }
        let distractors: [String]
        switch difficulty {
        case .easy:
            distractors = Array(others.shuffled().prefix(3))
        case .medium, .hard:
            // Rank candidates by confusability with the target.
            let minSimilar = difficulty == .hard ? 2 : 1
            let similar = others.filter { $0.isConfusable(with: target) }.shuffled()
            let filler = others.filter { !$0.isConfusable(with: target) }.shuffled()
            distractors = Array((similar.prefix(max(minSimilar, 3)) + filler).prefix(3))
        }

        return WordChallenge(target: target,
                             choices: ([target] + distractors).shuffled())
    }
}

private extension String {
    /// "Looks like" heuristic: same first letter or within one character of
    /// the same length — the confusions early readers actually make
    /// (was/saw, there/their, big/dig).
    func isConfusable(with other: String) -> Bool {
        guard let a = first?.lowercased(), let b = other.first?.lowercased() else { return false }
        return a == b || abs(count - other.count) <= 1
    }
}

// MARK: - Speech

/// Speaks the target word. AVSpeechSynthesizer is on-device, offline, and
/// needs no permissions — nothing the child says or hears leaves the phone.
@MainActor
final class WordSpeaker {
    // Retained for the lifetime of the challenge — a local synthesizer would be
    // deallocated mid-utterance and the speech would cut off (or never start).
    private let synthesizer = AVSpeechSynthesizer()
    private var didConfigureSession = false

    /// Route speech to the .playback category so it is AUDIBLE even when the
    /// hardware ring/silent switch is set to silent. Without this, on a real
    /// device the default (.soloAmbient/.ambient) session is muted by the
    /// silent switch and the child hears nothing — the simulator masks this
    /// because it has no physical switch. Done once, lazily.
    private func configureAudioSessionIfNeeded() {
        guard !didConfigureSession else { return }
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
            try session.setActive(true, options: [])
            didConfigureSession = true
        } catch {
            // Non-fatal: speech may still play through other categories; just log.
            print("WordSpeaker: audio session config failed — \(error.localizedDescription)")
        }
    }

    func speak(_ word: String) {
        configureAudioSessionIfNeeded()
        synthesizer.stopSpeaking(at: .immediate)
        let utterance = AVSpeechUtterance(string: word)
        utterance.rate = 0.38                       // a touch slower for kids
        utterance.pitchMultiplier = 1.05
        // AVSpeechSynthesisVoice(language:) can return nil if the requested
        // voice isn't installed; fall back to the system default so speech
        // still plays rather than silently no-op'ing.
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
            ?? AVSpeechSynthesisVoice(language: AVSpeechSynthesisVoice.currentLanguageCode())
        synthesizer.speak(utterance)
    }
}

// MARK: - Model

@MainActor
final class ReadChallengeModel: ObservableObject {
    @Published private(set) var requiredStreak = ReadGateConfig.defaultRequiredStreak
    @Published private(set) var levels: Set<SightWordLevel> = [.prePrimer]
    @Published private(set) var difficulty = ProblemDifficulty.medium
    @Published private(set) var challenge = WordChallenge.random(from: [.prePrimer], difficulty: .medium)
    @Published private(set) var streak = 0
    @Published private(set) var correctCount = 0
    @Published private(set) var isUnlocked = false
    @Published private(set) var unlockExpiry: Date?
    @Published var feedback: Feedback?

    enum Feedback { case correct, wrong, unlockFailed(String) }

    private let scheduler = UnlockScheduler()
    private let selectionStore = SelectionStore()
    let speaker = WordSpeaker()

    /// Recently used target words — newest last. Targets are drawn
    /// excluding this window so a child never hears the same word
    /// twice within a streak.
    private var recentKeys: [String] = []

    init() {
        refreshUnlockState()
        advanceChallenge(speak: false)
    }

    func speakCurrentWord() {
        speaker.speak(challenge.target)
    }

    private func advanceChallenge(speak: Bool = true) {
        let window = max(requiredStreak - 1, 9)
        challenge = .random(from: levels, difficulty: difficulty,
                            excluding: Set(recentKeys.suffix(window)))
        recentKeys.append(challenge.key)
        if recentKeys.count > 40 { recentKeys.removeFirst(recentKeys.count - 40) }
        if speak {
            // Small beat so the "Correct!" feedback lands before the next word.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { [weak self] in
                self?.speakCurrentWord()
            }
        }
    }

    /// Source of truth is the App Group, not memory — survives relaunches
    /// and picks up parent settings changes.
    func refreshUnlockState() {
        requiredStreak = selectionStore.requiredStreak
        levels = selectionStore.enabledLevels
        difficulty = selectionStore.difficulty
        if let expiry = selectionStore.rewardExpiry, expiry > Date() {
            isUnlocked = true
            unlockExpiry = expiry
        } else {
            // Failsafe: if the reward window expired but the system extension
            // failed to re-lock, re-assert the shield the moment we notice.
            if selectionStore.rewardExpiry != nil {
                selectionStore.rewardExpiry = nil
                ShieldController().applyStoredShield()
                UnlockLiveActivity.endAll()
            }
            isUnlocked = false
            unlockExpiry = nil
        }
    }

    func select(_ word: String) {
        if word.lowercased() == challenge.target.lowercased() {
            streak += 1
            correctCount += 1   // fires the confetti burst
            feedback = .correct
            if streak >= requiredStreak {
                unlock()
                return
            }
        } else {
            streak = 0                      // strict: any miss resets the streak
            feedback = .wrong
            speaker.speak(challenge.target)  // repeat it so the miss teaches
        }
        advanceChallenge()
    }

    private func unlock() {
        do {
            try scheduler.grantUnlock() // duration = parent-configured setting
            streak = 0
            refreshUnlockState()
            // Growth: on-device counter only (nothing leaves the phone).
            // Evidence for the parent-side review prompt — never prompts here.
            GrowthAnalytics.shared.track(.unlockEarned)
            if let expiry = unlockExpiry {
                UnlockLiveActivity.start(until: expiry)
            }
        } catch {
            GrowthAnalytics.shared.track(.unlockFailed)
            ReviewRequestManager.shared.recordFrustration()
            feedback = .unlockFailed(error.localizedDescription)
        }
    }
}

// MARK: - View

struct ReadChallengeView: View {
    @StateObject private var model = ReadChallengeModel()

    var body: some View {
        ZStack {
            SPTheme.page.ignoresSafeArea()
            VStack(spacing: 24) {
                if model.isUnlocked {
                    unlockedView
                } else {
                    challengeView
                }
            }
            .padding()
        }
        .navigationTitle("SmartyPass")
        .onReceive(Timer.publish(every: 5, on: .main, in: .common).autoconnect()) { _ in
            // UI refresh only — actual re-locking is done by the system extension.
            model.refreshUnlockState()
        }
    }

    private var unlockedView: some View {
        VStack(spacing: 16) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 56))
                .foregroundStyle(.white)
                .padding(22)
                .background(
                    Circle()
                        .fill(SPTheme.greenGradient)
                        .shadow(color: .green.opacity(0.35), radius: 14, y: 6)
                )
            Text("You did it!")
                .font(.system(.largeTitle, design: .rounded).bold())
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
                Text("Swipe up to leave SmartyPass\nand enjoy your apps!")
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
        // Hour-long windows read as H:MM:SS — "120:00" confused parents.
        if s >= 3600 {
            return String(format: "%d:%02d:%02d", s / 3600, (s % 3600) / 60, s % 60)
        }
        return String(format: "%d:%02d", s / 60, s % 60)
    }

    private var challengeView: some View {
        VStack(spacing: 0) {
            Gauge(value: Double(min(model.streak, model.requiredStreak)),
                  in: 0...Double(model.requiredStreak)) {
                Text("Streak")
            } currentValueLabel: {
                Text("\(model.streak) / \(model.requiredStreak)")
                    .font(.subheadline.weight(.semibold))
            }
            .gaugeStyle(.accessoryLinear)
            .tint(Gradient(colors: [.green, .mint]))

            Spacer(minLength: 16)

            VStack(spacing: 24) {
                Button {
                    model.speakCurrentWord()
                } label: {
                    VStack(spacing: 10) {
                        Image(systemName: "speaker.wave.3.fill")
                            .font(.system(size: 52))
                            .symbolEffect(.bounce, value: model.challenge)
                        Text("Tap to hear the word again")
                            .font(.subheadline.weight(.medium))
                    }
                    .padding(24)
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .fill(LinearGradient(colors: [.blue.opacity(0.18), .blue.opacity(0.07)],
                                                 startPoint: .topLeading, endPoint: .bottomTrailing))
                            .shadow(color: .blue.opacity(0.18), radius: 12, y: 6)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .strokeBorder(.blue.opacity(0.25), lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)
                .foregroundStyle(.blue)
                .overlay { ConfettiBurst(trigger: model.correctCount) }

                Text("Tap the word you hear")
                    .font(.headline)
                    .foregroundStyle(.secondary)

                feedbackView
            }

            Spacer(minLength: 16)

            wordChoices
        }
        .onAppear { model.speakCurrentWord() }
    }

    /// Four big kid-sized word cards in a 2×2 grid.
    private var wordChoices: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 12),
                            GridItem(.flexible(), spacing: 12)],
                  spacing: 12) {
            ForEach(model.challenge.choices, id: \.self) { word in
                Button {
                    model.select(word)
                } label: {
                    Text(word)
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .minimumScaleFactor(0.5)
                        .lineLimit(1)
                        .foregroundStyle(SPTheme.greenDeep)
                        .frame(maxWidth: .infinity, minHeight: 84)
                        .background(
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .fill(Color(.systemBackground))
                                .shadow(color: .black.opacity(0.10), radius: 8, y: 4)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .strokeBorder(.green.opacity(0.45), lineWidth: 1.5)
                        )
                        .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.bottom, 4)
    }

    @ViewBuilder
    private var feedbackView: some View {
        switch model.feedback {
        case .correct:
            Label("Correct!", systemImage: "checkmark.circle.fill")
                .foregroundStyle(.green)
        case .wrong:
            Label("Not quite — streak reset to 0", systemImage: "xmark.circle.fill")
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
