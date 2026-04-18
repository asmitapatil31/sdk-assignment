//
//  ClipShapeVMD.swift
//  sdkassignment
//
//  Created by Asmita Patil on 17/04/26.
//
import SwiftUI

struct ClipShapeVMD: ViewModifier {
    struct Style {
        var strokeStyle: StrokeStyle
        var color: Color
    }

    enum CornerType {
        case circle
        case capsule
        case roundedRect(CGFloat, RoundedCornerStyle = .continuous)
        case custom(CGFloat, UIRectCorner)
        case none
    }

    var type: CornerType
    var strokeStyle: Style? = nil

    func body(content: Content) -> some View {
        switch type {
            case .none:
                content
                    .overlay {
                        if let strokeStyle {
                            Rectangle()
                                .stroke(strokeStyle.color, style: strokeStyle.strokeStyle)
                        }
                    }
            case .circle:
                content
                    .clipShape(.circle)
                    .overlay {
                        if let strokeStyle {
                            Circle()
                                .stroke(strokeStyle.color, style: strokeStyle.strokeStyle)
                        }
                    }
            case .capsule:
                content
                    .clipShape(.capsule)
                    .overlay {
                        if let strokeStyle {
                            Capsule()
                                .stroke(strokeStyle.color, style: strokeStyle.strokeStyle)
                        }
                    }
            case let .roundedRect(cornerRadius, style):
                content
                    .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: style))
                    .overlay {
                        if let strokeStyle {
                            RoundedRectangle(cornerRadius: cornerRadius, style: style)
                                .stroke(strokeStyle.color, style: strokeStyle.strokeStyle)
                        }
                    }
            case let .custom(cornerRadius, corners):
                content
                    .clipShape(RoundedCorner(radius: cornerRadius, corners: corners))
                    .overlay {
                        if let strokeStyle {
                            RoundedCorner(radius: cornerRadius, corners: corners, strokeStyle: strokeStyle)
                                .stroke(strokeStyle.color, style: strokeStyle.strokeStyle)
                        }
                    }
        }
    }
}
