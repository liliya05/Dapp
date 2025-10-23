//
//  BackgroundGradient.swift
//  Dapp
//
//  Created by Ivaila Yacheva
//

import SwiftUI

struct BackgroundGradient: View {
    var body: some View {
        LinearGradient(
            gradient: Gradient(stops: [
                .init(color: Color(hex: "0A0015"), location: 0.0),
                .init(color: Color(hex: "1a0a2e"), location: 0.15),
                .init(color: Color(hex: "2d1b4e"), location: 0.30),
                .init(color: Color(hex: "3d2463"), location: 0.50),
                .init(color: Color(hex: "4a2c6f"), location: 0.65),
                .init(color: Color(hex: "3d2463"), location: 0.80),
                .init(color: Color(hex: "1a0a2e"), location: 1.0)
            ]),
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }
}

