// xcode: set sdk=iOS

//
//  SignInView.swift
//  FoodBuddy
//
//  Created by Chloe Mccarrick on 11/7/26.
//

import SwiftUI
import Supabase

struct SignInView: View {
    @State private var code = ""
    @State private var showCodeField = false
    @State private var errorMessage = ""
    @State private var infoMessage = ""
    @State private var email = ""
    @State private var password = ""
    @Environment(AuthManager.self) private var auth
    let brandRed = Color(red: 200/255, green: 6/255, blue: 46/255)
    var body: some View {
        VStack{
            
            Spacer()
            Image("logo")
                .resizable()
                .scaledToFit()
                .frame(height: 150)
            Spacer()
            if(!errorMessage.isEmpty){
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(.red)
                    .multilineTextAlignment(.center)
            }
            if(!infoMessage.isEmpty){
                Text(infoMessage)
                    .font(.footnote)
                    .foregroundStyle(.green)
                    .multilineTextAlignment(.center)
            }
            
            TextField("Enter email", text: $email )
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.gray.opacity(0.2))
                .foregroundStyle(.black)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            
            SecureField("Enter password", text: $password)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.gray.opacity(0.2))
                .foregroundStyle(.black)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            
            Button{
                Task{
                    errorMessage = ""
                    infoMessage = ""
                    do {
                        try await auth.signIn(email: email, password: password)
                    } catch {
                        errorMessage = error.localizedDescription
                    }
                }
            } label:{
                Text("Sign in")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(brandRed)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            Text("Northeastern Students Only")
                .font(.footnote)
                .foregroundStyle(.secondary)
            Button{
                Task{
                    errorMessage = ""
                    infoMessage = ""
                    if !email.hasSuffix("@northeastern.edu"){
                        errorMessage = "Use Northeastern email only"
                        return
                    }
                    
                    do {
                        try await auth.signUp(email: email, password: password)
                        infoMessage = "Check your Northeastern inbox to confirm your email, then sign in."
                        showCodeField = true
                    } catch {
                        errorMessage = error.localizedDescription
                    }
                }
            } label:{
                Text("Sign up")
                    .foregroundStyle(.secondary)
                    .foregroundStyle(brandRed)
                
            }
            if showCodeField {
                TextField("Enter 6-digit code", text: $code)
                    .padding()
                    .background(Color.gray.opacity(0.2))
                    .foregroundStyle(.black)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .keyboardType(.numberPad)
                
                Button {
                    Task {
                        infoMessage = ""
                        errorMessage = ""
                        do {
                            try await auth.verifyCode(email: email, code: code)
                        } catch {
                            errorMessage = "Wrong code"
                        }
                    }
                } label: {
                    Text("Verify")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(brandRed)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
        }
        .padding()
        .background(Color(red: 246/255, green: 245/255, blue: 241/255).ignoresSafeArea())
    }
}

#Preview {
    SignInView()
        .environment(AuthManager(client: SupabaseClient(
                    supabaseURL: URL(string: "https://qsdbxsyhzuguzuroqndy.supabase.co")!,
                    supabaseKey: "sb_publishable_jLRZ5xEia6HOdaHvaPUSHA_uAVVlYP1"
    )
                                 )
                     )
}

