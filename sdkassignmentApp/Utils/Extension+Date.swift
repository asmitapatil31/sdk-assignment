//
//  Format.swift
//  sdkassignment
//
//  Created by Asmita Patil on 17/04/26.
//

import Foundation

enum Format: String {
    case appTime = "h:mm a"
}

extension String {
    func toDate() -> Date? {
        let iSOFormatter = ISO8601DateFormatter()
        guard let date = iSOFormatter.date(from: self) else { return nil }
        return date
    }
}
