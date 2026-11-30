//
//  profileView.swift
//  FoodBuddy
//
//  Created by Chloe Mccarrick on 11/13/26.
//

import SwiftUI
import Supabase

struct ProfileView: View {
    let brandRed = Color(red: 200/255, green: 6/255, blue: 46/255)
    @State private var selectedInterests: Set<Interest> = []
    let diningHall = ["Steast", "IV"]
    @State private var selecteddiningHall = "Steast"
    let mealTime = ["Breakfast", "Lunch", "Dinner"]
    @State private var selectedmealTime = "Dinner"
    @Environment(\.dismiss) private var dismiss
    @Environment(AuthManager.self) private var auth
    @State private var hasMealPlan = true
    @State private var showAllInterests = false
    var shownInterests: [Interest] {
        if showAllInterests {
            return Interest.allCases
        }
        return Array(Interest.allCases.prefix(8))
    }
    var body: some View {
        VStack{
            ZStack{
                Text("Profile")
                    .font(.title2)
                    .bold()
                    .frame(maxWidth: .infinity)
                HStack{
                    
                    Button {
                        dismiss()
                    } label:{
                        Image(systemName: "chevron.left")
                            .foregroundStyle(Color.black)
                            .font(.title3)
                            .padding()
                    }
                    Spacer()
                    
                    
                }
            }
            .padding(.vertical, 10)
            .background(Color.gray.opacity(0.1).ignoresSafeArea(edges: .top))
            ScrollView{
                VStack{
                    Image("logo")
                        .resizable()
                        .scaledToFit()
                        .frame(height: 90)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                    ZStack{
                        Circle().stroke(Color.gray.opacity(0.5), lineWidth: 1)
                        Circle().fill(brandRed.opacity(0.15)).frame(width:100, height:100)
                        
                        Text(String(auth.currentUser?.name.prefix(1) ?? "").uppercased())
                            .font(.largeTitle)
                            .bold()
                            .foregroundStyle(brandRed)
                        
                    }
                    .frame(width:110, height: 110)
                    Text(auth.currentUser?.name ?? "")
                        .font(.title2)
                        .bold()
                    
                    Text("Dining with buddies since September 2026")
                        .foregroundStyle(.secondary)
                    VStack(alignment: .leading){
                        Divider()
                        Text("Interests")
                            .font(.title2)
                            .bold()
                        Text("Tap to add or remove. We use these to pre-fill your requests and match you.")
                            .foregroundStyle(.secondary)
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], alignment: .leading){
                            ForEach(shownInterests, id: \.self){ interest in
                                Button{
                                    if selectedInterests.contains(interest){
                                        selectedInterests.remove(interest)
                                    }else{
                                        selectedInterests.insert(interest)
                                    }
                                }label:{
                                    Text(interest.rawValue)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                        .background(selectedInterests.contains(interest) ? brandRed : Color.gray.opacity(0.2))
                                        .foregroundStyle(selectedInterests.contains(interest) ? .white : .primary)
                                        .clipShape(Capsule())
                                    
                                }
                                
                            }
                        }
                        Button {
                            showAllInterests.toggle()
                        } label: {
                            Text(showAllInterests ? "See less" : "See more")
                                .underline()
                                .bold()
                                .foregroundStyle(brandRed)
                        }
                        Divider()
    
                        Text("Matching preferences")
                            .font(.title2)
                            .bold()
                        Text("Pre-selected whenever you send a request. You can still change them each time.")
                            .foregroundStyle(.secondary)
                        Spacer()
                        Spacer()
                        Text("Usual dining hall")
                            .bold()
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 75))], alignment: .leading){
                            ForEach(diningHall, id: \.self){ hall in
                                Button{
                                   selecteddiningHall = hall
                                }label:{
                                    Text(hall)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                        .background(selecteddiningHall == hall ? brandRed : Color.gray.opacity(0.2))
                                        .foregroundStyle(selecteddiningHall == hall ? .white : .primary)
                                        .clipShape(Capsule())
                                    
                                }
                                
                            }
                        }
                        Spacer()
                        Text("Usual meal")
                            .bold()
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 87))], alignment: .leading){
                            ForEach(mealTime, id: \.self){ time in
                                Button{
                                   selectedmealTime = time
                                }label:{
                                    Text(time)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                        .background(selectedmealTime == time ? brandRed : Color.gray.opacity(0.2))
                                        .foregroundStyle(selectedmealTime == time ? .white : .primary)
                                        .clipShape(Capsule())
                                    
                                }
                                
                            }
                        }
                        Rectangle()
                            .fill(Color.gray.opacity(0.2))
                            .frame(height: 12)
                            .padding(.horizontal, -16)
                            .padding(.vertical, 16)
                        Text("Account settings")
                            .font(.title2)
                            .bold()
                        Toggle(isOn: $hasMealPlan) {
                            Label("I have a meal plan", systemImage: "fork.knife")
                        }
                        .tint(brandRed)
                        .padding(.vertical, 8)
                        Divider()
                        Link(destination: URL(string: "mailto:foodbuddy.support@gmail.com")!){
                                SettingsRow(icon: "questionmark.circle", title: "Support", subtitle: "Report an issue or a user")
                        }
                        .buttonStyle(.plain)
                        Divider()
                        Button{
                            Task{
                                try? await auth.signOut()
                            }
                        }label:{
                            SettingsRow(icon: "rectangle.portrait.and.arrow.right", title: "Sign out", subtitle: "Return to the sign in screen ")
                        }
                        .buttonStyle(.plain)
                    }
                    .padding()
                    .navigationBarBackButtonHidden(true)
                }
            }
        }
        }
}

struct SettingsRow: View {
    let icon: String
    let title: String
    let subtitle: String
    
    var body: some View{
        HStack(spacing: 16){
            Image(systemName: icon)
                .font(.title3)
                .frame(width: 28)
            VStack(alignment: .leading){
                Text(title)
                    .font(.headline)
                Text(subtitle)
                    .foregroundStyle(.secondary)
                
            }
            Spacer()
            Image(systemName: "chevron.right")
                .foregroundStyle(.secondary)
            
        }
        .padding(.vertical, 8)
    }
}

#Preview {
    ProfileView()
        .environment(AuthManager(client: SupabaseClient(
                    supabaseURL: URL(string: "https://qsdbxsyhzuguzuroqndy.supabase.co")!,
                    supabaseKey: "sb_publishable_jLRZ5xEia6HOdaHvaPUSHA_uAVVlYP1")
                                 )
        )
}
