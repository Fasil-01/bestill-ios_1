//
//  Slide04_Name.swift
//  bestill · Onboarding · Slide 4 of 36
//
//  The first personal touch — asking the user's name. Optional; if the
//  user skips, the rest of the app addresses them as "friend".
//
//  Implementation note: focus is assigned after a 0.4s delay so the
//  slide-in transition has finished before the keyboard rises. Without
//  the delay the focus assignment races the transition and the
//  keyboard sometimes never appears.
//

import SwiftUI

struct Slide04_Name: View {
    @EnvironmentObject private var state: AppState

    var onBack: () -> Void
    var onSkip: () -> Void
    var onNext: () -> Void

    @FocusState private var nameFocused: Bool

    private var hasName: Bool {
        !(state.onboarding.name?.isEmpty ?? true)
    }

    var body: some View {
        OnboardingSlideContainer(
            step: 4,
            canSkip: true,
            hintAfter: "tap to continue",
            hasSelection: hasName,
            ctaEnabled: true,         // optional — empty is acceptable
            onBack: onBack,
            onSkip: onSkip,
            onContinue: onNext
        ) {
            VStack(spacing: 22) {
                Spacer()
                BrandEyebrow(text: "First, your name")
                OnboardingTitle(text: "What may we *call you*?", size: 30)
                OnboardingSubtitle(text: "So this feels like yours, not an app's.")

                nameField
                    .padding(.horizontal, 32)
                    .padding(.top, 14)

                Spacer()
            }
            .onAppear { focusAfterTransition() }
        }
    }

    /// Editorial underlined input — less form-like than a bordered box.
    /// The underline is the only chrome, and it shifts to coral on focus
    /// so the active state reads as a soft glow rather than a system
    /// affordance.
    private var nameField: some View {
        VStack(spacing: 6) {
            TextField(
                "",
                text: nameBinding,
                prompt: Text("Your name")
                    .font(.brandBody(size: 22))
                    .italic()
                    .foregroundColor(Color.brandCream.opacity(0.32))
            )
            .focused($nameFocused)
            .font(.brandDisplay(size: 22))
            .foregroundStyle(Color.brandCream)
            .multilineTextAlignment(.center)
            .textInputAutocapitalization(.words)
            .autocorrectionDisabled()
            .submitLabel(.done)
            .onSubmit(onNext)

            Rectangle()
                .fill(nameFocused
                      ? Color.brandCoral.opacity(0.7)
                      : Color.brandCream.opacity(0.3))
                .frame(height: 1)
                .padding(.horizontal, 32)
                .animation(.easeInOut(duration: 0.25), value: nameFocused)
        }
    }

    private var nameBinding: Binding<String> {
        Binding(
            get: { state.onboarding.name ?? "" },
            set: { state.onboarding.name = $0 }
        )
    }

    /// Defer focus until after the slide transition resolves.
    private func focusAfterTransition() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            nameFocused = true
        }
    }
}

#Preview {
    Slide04_Name(onBack: {}, onSkip: {}, onNext: {})
        .environmentObject(AppState())
        .background(Color.brandPlumGradient)
        .preferredColorScheme(.dark)
}
