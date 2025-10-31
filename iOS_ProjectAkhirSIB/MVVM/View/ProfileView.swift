//
//  OrderView.swift
//  iOS_Coffee
//
//  Created by Yohanes  Ari on 15/11/24.
//

import SwiftUI

struct ProfileView: View {
    
    @EnvironmentObject var viewModel: AuthViewModel
    @State private var isShowingChangePasswordSheet = false  // State to show sheet

    var body: some View {
        if let user = viewModel.currentUser {
            NavigationView {
                ZStack(alignment: .top) {
                    // Background Gradient
                    LinearGradient(
                        gradient: Gradient(colors: [Color.primaryApp.opacity(0.7), Color.white]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .edgesIgnoringSafeArea(.all)

                    ScrollView {
                        VStack(spacing: 16) {
                            // Profile Section
                            SectionCard(height: 120) {
                                HStack {
                                    Text(user.initials)
                                        .font(.title)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.white)
                                        .frame(width: 72, height: 72)
                                        .background(Color(.systemGray3))
                                        .clipShape(Circle())

                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(user.fullname)
                                            .fontWeight(.semibold)
                                        Text(user.email)
                                            .font(.footnote)
                                            .foregroundColor(.gray)
                                    }
                                    Spacer() // Ensures content aligns properly
                                }
                            }

                            // General Section
                            SectionCard(height: 120) {
                                VStack(alignment: .leading, spacing: 12) {
                                    Text("General")
                                        .font(.headline)

                                    HStack {
                                        SettingsRowView(imageName: "gear", title: "Version", tintColor: Color(.gray))
                                        Spacer()
                                        Text("1.0.0")
                                            .font(.subheadline)
                                            .foregroundStyle(.gray)
                                    }

                                    NavigationLink(destination: HistoryView()) {
                                        SettingsRowView(imageName: "clock", title: "History", tintColor: .blue)
                                    }
                                }
                            }

                            // Account Section
                            SectionCard(height: 80) {
                                VStack(alignment: .leading, spacing: 12) {
                                    HStack{
                                        Text("Account")
                                            .font(.headline)
                                        Spacer()
                                    }
                                    Button {
                                        viewModel.signOut()
                                    } label: {
                                        SettingsRowView(imageName: "arrow.left.circle.fill", title: "Sign Out", tintColor: .red)
                                    }
                                }
                            }
                        }
                        .padding()
                    }
                }
            }
        } else {
            LoginView()
        }
    }
}

struct SectionCard<Content: View>: View {
    let height: CGFloat
    let content: Content

    init(height: CGFloat, @ViewBuilder content: () -> Content) {
        self.height = height
        self.content = content()
    }

    var body: some View {
        VStack {
            content
                .frame(maxWidth: .infinity)
        }
        .frame(height: height) // Fixed height for uniformity
        .padding()
        .background(Color.white.opacity(0.8))
        .cornerRadius(12)
        .shadow(radius: 4)
    }
}

#Preview {
    ProfileView()
}
