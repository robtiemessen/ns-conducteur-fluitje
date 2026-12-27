import AVFoundation
import SwiftUI

@main
struct ConducteurApp: App {
    var body: some Scene { WindowGroup { ContentView() } }
}

/// Plays the whistle, also when the phone is on silent.
final class Whistle {
    private let player: AVAudioPlayer?

    init() {
        try? AVAudioSession.sharedInstance().setCategory(.playback, options: .mixWithOthers)
        player = Bundle.main.url(forResource: "whistle", withExtension: "wav").flatMap { try? AVAudioPlayer(contentsOf: $0) }
        player?.prepareToPlay()
    }

    func blow() {
        player?.currentTime = 0
        player?.play()
    }
}

struct ContentView: View {
    @State private var whistle = Whistle()
    @State private var blownAt = Date.distantPast
    @State private var doorsBefore = 0.0
    @State private var count = 0
    @Environment(\.accessibilityReduceMotion) private var still

    var body: some View {
        TimelineView(.animation) { time in
            Canvas { context, size in
                drawScene(Pen(context, size), pose(time.date))
            }
        }
        .ignoresSafeArea()
        .overlay(alignment: .bottom) {
            Text("Tik op de conducteur")
                .font(.headline)
                .foregroundStyle(Color(hex: 0x0B1F4B))
                .padding(.bottom, 4)
                .accessibilityHidden(true)
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: blow)
        .sensoryFeedback(.impact, trigger: count)
        .accessibilityElement()
        .accessibilityLabel("Conducteur")
        .accessibilityHint("Laat de conducteur fluiten")
        .accessibilityAddTraits([.isButton, .startsMediaSession])
        .accessibilityAction(.default, blow)
    }

    private func pose(_ now: Date) -> Pose {
        Pose(since: now.timeIntervalSince(blownAt), clock: still ? 1 : now.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 3600), doorsBefore: doorsBefore)
    }

    private func blow() {
        whistle.blow()
        doorsBefore = pose(.now).doors
        blownAt = .now
        count += 1
    }
}
