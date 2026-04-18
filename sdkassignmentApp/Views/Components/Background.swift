//
//  Background.swift
//  sdkassignment
//
//  Created by Asmita Patil on 17/04/26.
//

import SwiftUI

enum Background: View {
    case solid(Color)
    case gradient(LinearGradient)

    var body: some View {
        switch self {
            case .solid(let color):
                color
            case .gradient(let linearGradient):
                linearGradient
        }
    }
}
