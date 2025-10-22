//
//  SplashView.swift
//  Dapp
//
//  Created by Liliya Uzunova on 22/10/2025.
//

import SwiftUI

struct SplashView: View {
    var body: some View {
        ZStack {
            
            VStack(spacing: 0) {
                Spacer()
                
                Image("handsclap")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 760, height: 760)
                
                VStack(spacing: 10) { // your texts
                    Text("Dapp")
                        .font(.system(size: 48, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text("Pass the vibe.")
                        .font(.system(size: 18))
                        .foregroundColor(.white.opacity(0.9))
                }
                .offset(y: -200) // <-- moves both texts 30 points UP
                
                Spacer()
            }
            
        }
    }
}
#Preview {
    SplashView()
        .frame(width: 390, height: 844) // iPhone 14 size
        .background(Color.black)        // optional, makes background clear
}
