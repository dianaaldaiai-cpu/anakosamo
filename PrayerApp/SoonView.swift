import SwiftUI
import UIKit

/// The fourth tab. Teaser while the feature is off; a working tasbih once the admin switches it on.
struct SoonView: View {
    @ObservedObject private var ui = UIState.shared
    var body: some View {
        if ui.tasbih { TasbihView() } else { SoonTeaser() }
    }
}

struct SoonTeaser: View {
    @ObservedObject private var ui = UIState.shared
    @State private var flip = false
    @State private var float = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                PageHeader("قريبًا")
                ZStack {
                    PulseRings()
                    Circle()
                        .fill(Theme.card)
                        .background(Circle().fill(.ultraThinMaterial))
                        .overlay(Circle().stroke(Theme.line))
                        .frame(width: 128, height: 128)
                    Image(systemName: "hourglass")
                        .font(.system(size: 54, weight: .semibold))
                        .foregroundColor(Theme.accent)
                        .rotationEffect(.degrees(flip ? 180 : 0))
                }
                .frame(height: 280)
                .offset(y: float ? -6 : 6)

                Text("المسبحة الإلكترونية قريبًا إن شاء الله")
                    .font(.system(size: 26, weight: .bold))
                    .multilineTextAlignment(.center)
                    .foregroundColor(Theme.ink)
                Text("ميزة جديدة نجهزها لك: عدّاد تسبيح بلمسة واحدة، يحفظ عدّك ويهتزّ لما تكمل الورد.")
                    .font(.callout)
                    .multilineTextAlignment(.center)
                    .foregroundColor(Theme.ink2)
                    .padding(.horizontal, 12)
                Text("ترقّبها")
                    .font(.footnote.weight(.bold))
                    .foregroundColor(Theme.onAccent)
                    .padding(.horizontal, 18).padding(.vertical, 8)
                    .background(Theme.accent)
                    .clipShape(Capsule())
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) { flip = true }
            withAnimation(.easeInOut(duration: 2.4).repeatForever(autoreverses: true)) { float = true }
        }
    }
}

struct TasbihView: View {
    @ObservedObject private var ui = UIState.shared
    @AppStorage("tasbihCount") private var count = 0
    @AppStorage("tasbihTarget") private var target = 33
    private let words = ["سُبْحَانَ اللَّهِ", "الْحَمْدُ لِلَّهِ", "اللَّهُ أَكْبَرُ"]
    private let targets: [(Int, String)] = [(33, "33"), (99, "99"), (0, "∞")]

    private var cycle: Int { target > 0 ? target : 33 }
    private var word: String { words[(max(0, count - 1) / 33) % 3] }
    private var progress: Double {
        let m = count % cycle
        if count > 0 && m == 0 { return 1 }
        return Double(m) / Double(cycle)
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                PageHeader("المسبحة")
                Text(word)
                    .font(.custom("Geeza Pro", size: 32))
                    .foregroundColor(Theme.accent)
                    .id(word)
                    .transition(.opacity)
                    .animation(.easeInOut(duration: 0.3), value: word)

                Button(action: tap) {
                    ZStack {
                        Circle().fill(Theme.card)
                            .background(Circle().fill(.ultraThinMaterial))
                        Circle().stroke(Theme.ink.opacity(0.12), lineWidth: 12)
                        Circle().trim(from: 0, to: progress)
                            .stroke(Theme.accent, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                            .animation(.spring(response: 0.4, dampingFraction: 0.8), value: progress)
                        VStack(spacing: 2) {
                            Text("\(count)")
                                .font(.system(size: 68, weight: .bold, design: .rounded).monospacedDigit())
                                .foregroundColor(Theme.ink)
                            Text(target > 0 ? "من \(target)" : "بدون حد")
                                .font(.footnote).foregroundColor(Theme.ink2)
                        }
                    }
                    .frame(width: 250, height: 250)
                    .overlay(Circle().stroke(Theme.line))
                }
                .buttonStyle(PressStyle())

                HStack(spacing: 10) {
                    ForEach(targets, id: \.0) { t in
                        Button { withAnimation(.easeInOut(duration: 0.25)) { target = t.0 } } label: {
                            Text(t.1).font(.headline)
                                .frame(maxWidth: .infinity).padding(.vertical, 12)
                                .foregroundColor(target == t.0 ? Theme.onAccent : Theme.ink)
                                .background(target == t.0 ? Theme.accent : Theme.ink.opacity(0.10))
                                .clipShape(Capsule())
                        }
                    }
                }
                Button { withAnimation { count = 0 } } label: { SecondaryLabel("صفّر العدّاد") }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
        }
    }

    private func tap() {
        count += 1
        if target > 0 && count % target == 0 {
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        } else {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        }
    }
}
