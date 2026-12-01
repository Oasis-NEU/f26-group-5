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
        VStack {
            Spacer()

            logo

            Spacer()

            if !errorMessage.isEmpty { errorMessageView }
            if !infoMessage.isEmpty { infoMessageView }

            fields
            signInButton

            Text("Northeastern Students Only")
                .font(.footnote)
                .foregroundStyle(.secondary)

            signUpButton

            if showCodeField {
                codeField
                verifyButton
            }
        }
        .padding()
        .background(Color(red: 246/255, green: 245/255, blue: 241/255).ignoresSafeArea())
    }
    
    var logo: some View {
        Image("logo")
            .resizable()
            .scaledToFit()
            .frame(height: 150)
    }
    
    var errorMessageView: some View {
        Text(errorMessage)
            .font(.footnote)
            .foregroundStyle(.red)
            .multilineTextAlignment(.center)
    }
    
    var infoMessageView: some View {
        Text(infoMessage)
            .font(.footnote)
            .foregroundStyle(.green)
            .multilineTextAlignment(.center)
    }
    
    var fields: some View {
        VStack {
            TextField("Enter email", text: $email)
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
        }
    }
    
    var signInButton: some View {
        Button {
            Task {
                errorMessage = ""
                infoMessage = ""
                do {
                    try await auth.signIn(email: email, password: password)
                } catch {
                    errorMessage = error.localizedDescription
                }
            }
        } label: {
            Text("Sign in")
                .frame(maxWidth: .infinity)
                .padding()
                .background(brandRed)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }
    
    var signUpButton: some View {
        Button {
            Task {
                errorMessage = ""
                infoMessage = ""
                if !email.hasSuffix("@northeastern.edu") {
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
        } label: {
            Text("Sign up")
                .foregroundStyle(.secondary)
                .foregroundStyle(brandRed)
        }
    }
    
    var codeField: some View {
        TextField("Enter 6-digit code", text: $code)
            .padding()
            .background(Color.gray.opacity(0.2))
            .foregroundStyle(.black)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .keyboardType(.numberPad)
    }
    
    var verifyButton: some View {
        Button {
            Task {
                infoMessage = ""
                errorMessage = ""
                do {
                    try await auth.verifyCode(email: email, code: code)
                } catch {
                    errorMessage = error.localizedDescription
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

#Preview {
    SignInView()
        .environment(
            AuthManager(
                client: SupabaseClient(
                    supabaseURL: URL(string: "https://qsdbxsyhzuguzuroqndy.supabase.co")!,
                    supabaseKey: "sb_publishable_jLRZ5xEia6HOdaHvaPUSHA_uAVVlYP1"
                )
            )
        )
}
