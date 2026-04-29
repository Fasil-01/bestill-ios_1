//
//  MoodCheckInView.swift
//  bestill · Phase 2 · Reader
//
//  Appears at the start of each moment (Morning / Midday / Evening)
//  if the user hasn't already checked in for that moment today.
//
//  Per the prototype's `.mood-checkin` block: a cream backdrop with a
//  warm peach radial glow at the top — sunrise through mist. Dark plum
//  ink (#2A1F1A) for the title, label, and bounds. The slider track is
//  a faint dark hairline with a coral fill, a 32pt white rounded-square
//  thumb, and 4pt dark stop dots. The CTA is a dark ink pill — NOT the
//  warm-glow Pray pill, which is reserved for the reader's daily Pray.
//

import SwiftUI
import UIKit

/// UIKit-backed emoji renderer. Bypasses a SwiftUI `Text` rendering bug
/// on iOS 26.3 simulators where large Apple Color Emoji glyphs fall back
/// to an SF Symbol-style placeholder ("?" in a rounded square) instead of
/// the actual emoji. UILabel uses the standard CoreText emoji cascade and
/// renders correctly.
private struct EmojiLabel: UIViewRepresentable {
    let text: String
    let pointSize: CGFloat

    func makeUIView(context: Context) -> UILabel {
        let label = UILabel()
        label.font = .systemFont(ofSize: pointSize)
        label.textAlignment = .center
        label.setContentHuggingPriority(.required, for: .horizontal)
        label.setContentHuggingPriority(.required, for: .vertical)
        label.setContentCompressionResistancePriority(.required, for: .horizontal)
        label.setContentCompressionResistancePriority(.required, for: .vertical)
        return label
    }

    func updateUIView(_ uiView: UILabel, context: Context) {
        uiView.text = text
        uiView.font = .systemFont(ofSize: pointSize)
    }
}

struct MoodCheckInView: View {
    @EnvironmentObject private var state: AppState
    @Environment(\.dismiss) private var dismiss

    /// The mood index, 1...5. Bound to the slider.
    @State private var moodValue: Double = 3
    @State private var hasInteracted = false

    private var currentMood: Mood {
        Mood.from(value: Int(moodValue.rounded()))
    }

    /// The moment whose content this check-in belongs to.
    /// Inferred from the system clock at presentation time.
    private let moment: Moment

    init(moment: Moment? = nil) {
        self.moment = moment ?? {
            let h = Calendar.current.component(.hour, from: Date())
            switch h {
            case 0..<12:  return .morning
            case 12..<18: return .midday
            default:      return .evening
            }
        }()
    }

    var body: some View {
        ZStack {
            // Cream backdrop with sunrise glow at top — matches
            // `.mood-bg-scene` (cream linear gradient) and `.mood-bg-glow`
            // (peach radial fading down).
            backdrop
                .ignoresSafeArea()

            VStack(spacing: 0) {

                Spacer().frame(height: 96)

                // Eyebrow — warm-glow tracked caps, NOT cream. The
                // prototype's `.mood-eyebrow` uses rgba(200,148,112,0.78).
                BrandEyebrow(text: moment.label, color: .brandLink.opacity(0.78))
                    .padding(.horizontal, 90)
                    .padding(.bottom, 20)

                // The question — italic Cormorant 32pt in dark plum ink.
                // The "morning/right now/evening" word renders in brandLink
                // per `.mood-title em { color: #C89470 }`.
                moodTitle
                    .padding(.horizontal, 32)
                    .padding(.bottom, 42)

                // Emoji + label
                EmojiLabel(text: currentMood.emoji, pointSize: 72)
                    .frame(width: 96, height: 96)
                    .scaleEffect(hasInteracted ? 1.0 : 0.94)
                    .animation(.spring(response: 0.4, dampingFraction: 0.65), value: moodValue)
                    .padding(.bottom, 14)

                Text(currentMood.label)
                    .font(.brandDisplay(size: 22))
                    .foregroundStyle(Color.brandInk)
                    .padding(.bottom, 36)

                // Slider — 8pt dark-hairline track, coral fill, 32pt
                // white rounded-square thumb, 4pt dark stop dots.
                MoodSlider(value: $moodValue) { hasInteracted = true }
                    .padding(.horizontal, 30)

                Spacer()

                // CTA — dark ink pill, italic cream label. The prototype's
                // `.mood-cta` uses #1A1218 background with #F6EADD text.
                Button(action: confirm) {
                    Text("Continue")
                        .font(.brandDisplay(size: 18))
                        .foregroundStyle(Color.brandCream)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 17)
                        .background(
                            Capsule().fill(Color.brandPlumDeep)
                        )
                        .shadow(color: .black.opacity(0.14), radius: 2, y: 1)
                        .shadow(color: .black.opacity(0.20), radius: 24, y: 8)
                }
                .frame(maxWidth: 320)
                .opacity(hasInteracted ? 1.0 : 0.55)
                // Symmetric in/out — without this the Continue button
                // pops from 0.55→1.0 instantly when the user touches
                // the slider, reading as unpolished. The micro tier
                // softens the brighten without slowing the user down.
                .animation(BrandAnimation.micro, value: hasInteracted)
                .disabled(!hasInteracted)
                .padding(.horizontal, 30)
                .padding(.bottom, 40)
            }
        }
        .preferredColorScheme(.light)
    }

    // MARK: - Title with em accent

    private var moodTitle: some View {
        // SwiftUI Text concatenation lets us color the moment phrase
        // separately, mirroring `<em>` inside `.mood-title`.
        let head = Text("How are you feeling\n").foregroundColor(.brandInk)
        let em   = Text(timeOfDayPhrase).foregroundColor(.brandLink)
        let tail = Text("?").foregroundColor(.brandInk)

        return (head + em + tail)
            .font(.brandDisplay(size: 32))
            .multilineTextAlignment(.center)
            .lineSpacing(3)
    }

    // MARK: - Backdrop

    private var backdrop: some View {
        ZStack {
            // Cream gradient — `.mood-bg-scene`
            LinearGradient(
                stops: [
                    .init(color: Color(red: 0xF4/255, green: 0xE0/255, blue: 0xBA/255), location: 0.00),
                    .init(color: Color.brandCream,                                       location: 0.25),
                    .init(color: Color.brandCream,                                       location: 1.00),
                ],
                startPoint: .top,
                endPoint:   .bottom
            )
            // Peach radial — `.mood-bg-glow`
            RadialGradient(
                colors: [
                    Color(red: 0xC8/255, green: 0x94/255, blue: 0x70/255).opacity(0.42),
                    Color.brandWarmGlow.opacity(0.28),
                    Color.brandWarmGlow.opacity(0.08),
                    .clear
                ],
                center: UnitPoint(x: 0.5, y: 0.05),
                startRadius: 30,
                endRadius: 360
            )
            .blur(radius: 20)
            .allowsHitTesting(false)
        }
    }

    // MARK: - Helpers

    private var timeOfDayPhrase: String {
        switch moment {
        case .morning: return "this morning"
        case .midday:  return "right now"
        case .evening: return "this evening"
        }
    }

    private func confirm() {
        MoodService.apply(currentMood, moment: moment, to: state)
        dismiss()
    }
}

// MARK: - Slider

/// The 5-stop horizontal slider mirroring the prototype's
/// `.mood-slider-*` rules. 32pt-tall hit area with an 8pt visible track,
/// coral progress fill, 4pt dark stop dots evenly spaced, and a 32pt
/// white rounded-square thumb that snaps to the nearest integer.
private struct MoodSlider: View {
    @Binding var value: Double
    var onChange: () -> Void

    var body: some View {
        VStack(spacing: 26) {
            GeometryReader { geo in
                let pct = (value - 1) / 4.0
                let trackHeight: CGFloat = 8
                let thumbSize: CGFloat = 32
                let availableWidth = geo.size.width
                let thumbX = availableWidth * CGFloat(pct)

                ZStack(alignment: .center) {
                    // Track — dark plum at 8% on cream
                    Capsule()
                        .fill(Color.brandInk.opacity(0.08))
                        .frame(height: trackHeight)

                    // Coral progress fill, anchored to leading edge
                    GeometryReader { _ in
                        Capsule()
                            .fill(Color.brandSliderGradient)
                            .frame(width: max(0, thumbX), height: trackHeight)
                            .shadow(color: Color.brandWarmGlow.opacity(0.38), radius: 5)
                    }
                    .frame(height: trackHeight)

                    // 5 stop dots, evenly spaced inside a 12pt-inset row
                    HStack {
                        ForEach(0..<5) { _ in
                            Circle()
                                .fill(Color.brandInk.opacity(0.18))
                                .frame(width: 4, height: 4)
                            if true {} // keep for clarity
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .padding(.horizontal, 12)
                    .allowsHitTesting(false)

                    // 32pt white rounded-square thumb
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.white)
                        .frame(width: thumbSize, height: thumbSize)
                        .shadow(color: .black.opacity(0.08), radius: 1, y: 1)
                        .shadow(color: .black.opacity(0.18), radius: 14, y: 4)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .strokeBorder(Color.brandLink.opacity(0.25), lineWidth: 0.5)
                        )
                        .position(x: thumbX, y: geo.size.height / 2)
                }
                .frame(height: 32)
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { g in
                            let raw = g.location.x / availableWidth
                            let clamped = min(1, max(0, raw))
                            value = 1 + clamped * 4
                            onChange()
                        }
                        .onEnded { _ in
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                value = value.rounded()
                            }
                        }
                )
            }
            .frame(height: 32)

            // Bounds — italic Cormorant 13pt in dark plum at 48%
            HStack {
                Text("Terrible")
                Spacer()
                Text("Amazing")
            }
            .font(.brandBody(size: 13))
            .foregroundStyle(Color.brandInk.opacity(0.48))
            .padding(.horizontal, 2)
        }
        .padding(.bottom, 44)
    }
}

#Preview {
    MoodCheckInView(moment: .morning)
        .environmentObject(AppState())
}
