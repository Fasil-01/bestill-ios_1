//
//  Slide03_Solution.swift
//  bestill · Onboarding · Slide 3 of 36
//
//  The response to slide 2. Names what the app is — a small daily
//  doorway, three times a day — in editorial copy. The third line
//  ("Five minutes per moment. One Amen.") lifts to coral semibold so
//  the reader's eye lands on the rhythm before the body of the offer.
//

import SwiftUI

struct Slide03_Solution: View {
    var onBack: () -> Void
    var onNext: () -> Void

    var body: some View {
        OnboardingSlideContainer(
            step: 3,
            onBack: onBack,
            onContinue: onNext
        ) {
            VStack(spacing: 28) {
                Spacer()
                BrandEyebrow(text: "An invitation")
                title
                offerCopy
                Spacer()
            }
        }
    }

    private var title: some View {
        OnboardingTitle(
            text: "A small doorway into *stillness*,\nthree times a day.",
            size: 30
        )
    }

    /// Three-line offer. The first two lines describe the catalog; the
    /// third lifts to coral semibold so the rhythm — five minutes, one
    /// Amen — is what the user remembers.
    private var offerCopy: some View {
        VStack(spacing: 6) {
            Text("A verse from Scripture. Your own affirmation.")
            Text("A quote from a Christian author. Then a prayer.")
            Text("Five minutes per moment. One Amen.")
                .font(.brandDisplaySemibold(size: 16))
                .foregroundStyle(Color.brandCoral.opacity(0.95))
                .padding(.top, 8)
        }
        .font(.brandBody(size: 15.5))
        .foregroundStyle(Color.brandCream.opacity(0.78))
        .multilineTextAlignment(.center)
        .lineSpacing(3)
        .padding(.horizontal, 30)
    }
}

#Preview {
    Slide03_Solution(onBack: {}, onNext: {})
        .background(Color.brandPlumGradient)
        .preferredColorScheme(.dark)
}
