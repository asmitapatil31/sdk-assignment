//
//  Extension+View.swift
//  sdkassignment
//
//  Created by Asmita Patil on 17/04/26.
//
import SwiftUI

extension View {
    
    @ViewBuilder
    func disableAutocap() -> some View {
        #if os(iOS)
        self.textInputAutocapitalization(.never)
        #else
        self
        #endif
    }
    
    @ViewBuilder
    func textType(_ type: TextContentType) -> some View {
        #if os(iOS)
        switch type {
        case .username:
            self.textContentType(.username)
        case .password:
            self.textContentType(.password)
        case .url:
            self.textContentType(.URL)
        case .none:
            self
        }
        #else
        self
        #endif
    }
}

enum TextContentType {
    case username, password, url, none
}
