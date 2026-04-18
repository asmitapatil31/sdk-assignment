//
//  FontFamily.swift
//  sdkassignment
//
//  Created by Asmita Patil on 17/04/26.
//

import SwiftUI

extension Font {

    static func Mulish(_ size: CGFloat) -> Font {
        return Font.custom("Mulish", size: size)
    }
    
    enum FontFamily: String {
        case Mulish = "Mulish"
    }
    
    static func custom(family: FontFamily, weight: Font.Weight? = nil, size: CGFloat) -> Font {
        let font = switch family {
        case .Mulish:
                Font.Mulish(size)
        }
        
        return if let weight {
            font.weight(weight)
        } else {
            font
        }
    }
    
    static func printAll() {
        for family in UIFont.familyNames {
            print("\(family)")
            
            for name in UIFont.fontNames(forFamilyName: family) {
                print("   \(name)")
            }
        }
    }

    static func LetterSpacing(_ size: Int) -> CGFloat {
        CGFloat(size) * (-0.01)
    }

    static func LetterSpacing(_ size: CGFloat) -> CGFloat {
        size * (-0.01)
    }

    func size() {
        
    }
}

extension View {
    @ViewBuilder
    func Mulish(_ weight: Font.Weight? = nil, size: CGFloat) -> some View {
        if let weight {
            self.font(.Mulish(size).weight(weight)).kerning(Font.LetterSpacing(size))
        } else {
            self.font(.Mulish(size)).kerning(Font.LetterSpacing(size))
        }
    }
}


extension Int {
    var LetterSpacing: CGFloat {
        Font.LetterSpacing(self)
    }
}
