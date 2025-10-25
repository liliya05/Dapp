//
//  UserDetailRow.swift
//  Dapp
//
//  Created by Liliya Uzunova on 23/10/2025.
//
import SwiftUI

struct UserDetailRow: View {
    let label: String
    let value: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(label)
                .foregroundColor(.white.opacity(0.6))
                .font(.system(size: 13, weight: .medium))
            
            Text(value)
                .foregroundColor(.white)
                .font(.system(size: 17, weight: .semibold))
            
            Rectangle()
                .fill(Color.white.opacity(0.4))
                .frame(height: 1)
        }
        .padding(.horizontal, 30)
    }
}

