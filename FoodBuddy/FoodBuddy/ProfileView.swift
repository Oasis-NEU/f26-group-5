import SwiftUI
import Supabase

struct ProfileView: View {
    let brandRed = Color(red: 200/255, green: 6/255, blue: 46/255)
    
    @State private var selectedInterests: Set<Interest> = []
    @State private var selectedDiningHall: DiningLocation = .stetson_east
    @State private var selectedMealTime = "Dinner"
    @State private var hasMealPlan = true
    
    let mealTimes = ["Breakfast", "Lunch", "Dinner"]
    
    @Environment(\.dismiss) private var dismiss
    @Environment(AuthManager.self) private var auth
    
    @State private var showAllInterests = false
    var shownInterests: [Interest] {
        if showAllInterests {
            return Interest.allCases
        }
        return Array(Interest.allCases.prefix(8))
    }
    
    var body: some View {
        VStack {
            header

            ScrollView{
                VStack {
                    logo
                    profilePicture
                    userName
                    
                    Text("Dining with buddies since September 2026")
                        .foregroundStyle(.secondary)
                    
                    VStack(alignment: .leading) {
                        Divider()
                        
                        interests
                        seeMoreButton
                        
                        Divider()
                        
                        matchingPreferences
                        
                        Divider()
                        
                        accountSettings
                    }
                    .padding()
                    .navigationBarBackButtonHidden(true)
                }
            }
        }.onAppear {
            selectedInterests = Set(auth.currentUser?.interests ?? [])
            selectedDiningHall = auth.currentUser?.diningHall ?? DiningLocation.stetson_east
            selectedMealTime = auth.currentUser?.mealTime ?? "Dinner"
            hasMealPlan = auth.currentUser?.hasMealPlan ?? true
        }
    }
    
    var header: some View {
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
    }
    
    var logo: some View {
        Image("logo")
            .resizable()
            .scaledToFit()
            .frame(height: 90)
            .clipShape(RoundedRectangle(cornerRadius: 20))
    }
    
    var profilePicture: some View {
        ZStack {
            Circle().stroke(Color.gray.opacity(0.5), lineWidth: 1)
            Circle().fill(brandRed.opacity(0.15)).frame(width:100, height:100)
            
            Text(String(auth.currentUser?.name.prefix(1) ?? "").uppercased())
                .font(.largeTitle)
                .bold()
                .foregroundStyle(brandRed)
            
        }.frame(width:110, height: 110)
    }
    
    var userName: some View {
        Text(auth.currentUser?.name ?? "")
            .font(.title2)
            .bold()
    }
    
    var interests: some View {
        VStack(alignment: .leading) {
            Text("Interests")
                .font(.title2)
                .bold()
            Text("Tap to add or remove. We use these to match you with compatible buddies.")
                .foregroundStyle(.secondary)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], alignment: .leading){
                ForEach(shownInterests, id: \.self){ interest in
                    Button {
                        if selectedInterests.contains(interest) {
                            selectedInterests.remove(interest)
                        } else {
                            selectedInterests.insert(interest)
                        }
                    } label: {
                        Text(interest.rawValue)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(selectedInterests.contains(interest) ? brandRed : Color.gray.opacity(0.2))
                            .foregroundStyle(selectedInterests.contains(interest) ? .white : .primary)
                            .clipShape(Capsule())
                        
                    }
                    
                }
            }
        }.task(id: selectedInterests) { await saveAfterDelay() }
    }
    
    var seeMoreButton: some View {
        Button {
            showAllInterests.toggle()
        } label: {
            Text(showAllInterests ? "See less" : "See more")
                .underline()
                .bold()
                .foregroundStyle(brandRed)
        }
    }
    
    var matchingPreferences: some View {
        VStack(alignment: .leading) {
            Text("Matching preferences")
                .font(.title2)
                .bold()
            Text("Pre-selected whenever you send a request. You can still change them each time.")
                .foregroundStyle(.secondary)
            Spacer()
            Spacer()
            Text("Usual dining hall")
                .bold()
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 75))], alignment: .leading) {
                ForEach(DiningLocation.allCases, id: \.self) { hall in
                    Button {
                        selectedDiningHall = hall
                    } label: {
                        Text(hall.rawValue)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(selectedDiningHall == hall ? brandRed : Color.gray.opacity(0.2))
                            .foregroundStyle(selectedDiningHall == hall ? .white : .primary)
                            .clipShape(Capsule())
                        
                    }
                    
                }
            }.task(id: selectedDiningHall) { await saveAfterDelay() }
            Spacer()
            Text("Usual meal")
                .bold()
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 87))], alignment: .leading){
                ForEach(mealTimes, id: \.self){ time in
                    Button{
                        selectedMealTime = time
                    }label:{
                        Text(time)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(selectedMealTime == time ? brandRed : Color.gray.opacity(0.2))
                            .foregroundStyle(selectedMealTime == time ? .white : .primary)
                            .clipShape(Capsule())
                        
                    }
                }
            }.task(id: selectedMealTime) { await saveAfterDelay() }
        }
    }
    
    var accountSettings: some View {
        VStack(alignment: .leading) {
            Text("Account settings")
                .font(.title2)
                .bold()
            Toggle(isOn: $hasMealPlan) {
                Label("I have a meal plan", systemImage: "fork.knife")
            }
            .tint(brandRed)
            .padding(.vertical, 8)
            .task(id: hasMealPlan) { await saveAfterDelay() }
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
    }
    
    func saveAfterDelay() async {
        do {
            try await Task.sleep(for: .milliseconds(600)) // delay to try and avoid crowding

            guard var user = auth.currentUser else { return }

            let unchanged = Set(user.interests) == selectedInterests
                && user.diningHall == selectedDiningHall
                && user.mealTime == selectedMealTime
                && user.hasMealPlan == hasMealPlan
            guard !unchanged else { return }

            user.interests = Array(selectedInterests)
            user.diningHall = selectedDiningHall
            user.mealTime = selectedMealTime
            user.hasMealPlan = hasMealPlan
            try await auth.updateProfile(user)
        } catch is CancellationError {
            // another tap happened so the newer task will save
        } catch {
            print("Couldn't save profile: \(error)")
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
