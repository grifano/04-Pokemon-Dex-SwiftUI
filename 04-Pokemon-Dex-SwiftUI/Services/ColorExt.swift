//
//  ColorExt.swift
//  04-Pokemon-Dex-SwiftUI
//
//  Created by sorlenko on 02/09/2026.
//

import SwiftUI

extension Color {
    static func fromAsset(_ name: String, fallback: Color = .secondary) -> Color {
        if UIColor(named: name) != nil {
            return Color(name)
        } else {
            return fallback
        }
    }
}
