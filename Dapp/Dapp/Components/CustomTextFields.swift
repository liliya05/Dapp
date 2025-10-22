//
//  CustomTextField.swift
//  Dapp
//
//  Created by Ivaila Yacheva
//

import SwiftUI

struct CustomTextField: View {
    let placeholder: String
    @Binding var text: String
    var isSecure: Bool = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ZStack(alignment: .leading) {
                if text.isEmpty {
                    Text(placeholder)
                        .foregroundColor(.white.opacity(0.5))
                        .font(.system(size: 16, weight: .medium))
                }
                
                if isSecure {
                    SecureField("", text: $text)
                        .foregroundColor(.white)
                        .font(.system(size: 16, weight: .medium))
                } else {
                    TextField("", text: $text)
                        .foregroundColor(.white)
                        .font(.system(size: 16, weight: .medium))
                        .autocapitalization(.none)
                }
            }
            .padding(.vertical, 8)
            
            Rectangle()
                .fill(Color.white.opacity(0.4))
                .frame(height: 1)
        }
        .padding(.horizontal, 30)
    }
}
