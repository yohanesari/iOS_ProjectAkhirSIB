//
//  InfoPopUpView.swift
//  iOS_Coffee
//
//  Created by Yohanes  Ari on 15/12/24.
//

import SwiftUI

struct InfoPopupView: View {
    @Binding var isPresented: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Header
            HStack {
                Spacer()
                Text("Information")
                    .font(.title2)
                    .fontWeight(.bold)
                Spacer()
            }
            .padding(.top)
            
            // Info Content
            VStack(alignment: .leading, spacing: 12) {
                InfoRowView(icon: "checkmark.circle.fill", text: "Get 1000 points with a minimum purchase of 35.000 rupiah.")
                InfoRowView(icon: "gift.fill", text: "Redeem your points to buy food or drinks")
                InfoRowView(icon: "dollarsign.circle.fill", text: "1 point equals 1 rupiah")
            }
            .padding(.horizontal)
            
            // Dismiss Button
            Button(action: {
                isPresented = false
            }) {
                Text("Got it")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.primaryApp)
                    .cornerRadius(12)
                    .shadow(radius: 4)
            }
            .padding()
        }
    }
}

// Helper View for Info Rows
struct InfoRowView: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.primaryApp)
                .imageScale(.large)
            
            Text(text)
                .font(.body)
                .foregroundColor(.primary)
        }
    }
}

// Preview for SwiftUI preview pane
struct InfoPopupView_Previews: PreviewProvider {
    static var previews: some View {
        InfoPopupView(isPresented: .constant(true))
    }
}
