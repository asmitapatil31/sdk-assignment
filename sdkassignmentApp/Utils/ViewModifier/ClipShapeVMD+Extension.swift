//
//  ClipShapeVMD.swift
//  sdkassignment
//
//  Created by Asmita Patil on 17/04/26.
//

import SwiftUI

extension View {
    func clipShape(type: ClipShapeVMD.CornerType, strokeStyle: ClipShapeVMD.Style? = nil) -> some View {
        self.modifier(ClipShapeVMD(type: type, strokeStyle: strokeStyle))
    }
}

// Custom Shape for Specific Rounded Corners
struct RoundedCorner: Shape {
    var radius: CGFloat = 0
    var corners: UIRectCorner = []
    var strokeStyle: ClipShapeVMD.Style? = nil

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        if let strokeStyle {
            path.setLineDash(strokeStyle.strokeStyle.dash, count: strokeStyle.strokeStyle.dash.count, phase: 0)
        }
        return Path(path.cgPath)
    }
}


extension ClipShapeVMD.Style {
    static func solid(_ color: Color, width: CGFloat = 1) -> Self {
        .init(strokeStyle: .init(lineWidth: width), color: color)
    }

    static func dashed(_ color: Color, width: CGFloat = 1, dash: [CGFloat]) -> Self {
        .init(strokeStyle: .init(lineWidth: width, dash: dash), color: color)
    }
}
