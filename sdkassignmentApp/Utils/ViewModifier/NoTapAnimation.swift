//
//  NoTapAnimation.swift
//  sdkassignment
//
//  Created by Asmita Patil on 17/04/26.
//

import SwiftUI

struct TapAnimation: PrimitiveButtonStyle {
    @State var isTapped: Bool = false
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .buttonStyle(.plain)
            .onTapGesture {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                configuration.trigger()
                withAnimation(.easeInOut(duration: 0.07)) {
                    isTapped = true
                } completion: {
                    withAnimation(.easeInOut(duration: 0.07)) {
                        isTapped = false
                    }
                }
            }
            .scaleEffect(isTapped ? 0.95 : 1)
    }
}
