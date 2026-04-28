import SwiftUI
import RevenueCat

struct SettingsView: View {
    @State private var openAIKey: String = ""
    @State private var showingKeyInput = false
    @State private var keyIsSaved = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Account") {
                    NavigationLink(destination: ProfileView()) {
                        Label("Profile & Goals", systemImage: "person.fill")
                    }
                }

                Section("AI Configuration") {
                    Button {
                        showingKeyInput = true
                    } label: {
                        HStack {
                            Label("OpenAI API Key", systemImage: "key.fill")
                            Spacer()
                            Text(keyIsSaved ? "Saved ✓" : "Not Set")
                                .font(.caption)
                                .foregroundStyle(keyIsSaved ? .green : .secondary)
                        }
                    }
                    .foregroundStyle(.primary)
                }

                Section("Premium") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Upgrade to Premium")
                            .font(.headline)
                        Text("Unlimited AI plans, full exercise library, custom workouts")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Button {
                            // RevenueCat purchase flow
                        } label: {
                            Text("View Plans")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(.orange)
                                .foregroundStyle(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.vertical, 4)
                }

                Section("About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundStyle(.secondary)
                    }
                    Link("Privacy Policy", destination: URL(string: "https://datachainconsulting.com/privacy")!)
                    Link("Terms of Service", destination: URL(string: "https://datachainconsulting.com/terms")!)
                }
            }
            .navigationTitle("Settings")
            .onAppear {
                keyIsSaved = KeychainService.load(forKey: "openai_api_key") != nil
            }
            .sheet(isPresented: $showingKeyInput) {
                NavigationStack {
                    Form {
                        Section("OpenAI API Key") {
                            SecureField("sk-...", text: $openAIKey)
                                .autocorrectionDisabled()
                                .textInputAutocapitalization(.never)
                            Text("Your key is stored securely in the device keychain and never leaves your device.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .navigationTitle("API Key")
                    .toolbar {
                        ToolbarItem(placement: .topBarLeading) {
                            Button("Cancel") { showingKeyInput = false }
                        }
                        ToolbarItem(placement: .topBarTrailing) {
                            Button("Save") {
                                if !openAIKey.isEmpty {
                                    KeychainService.save(openAIKey, forKey: "openai_api_key")
                                    keyIsSaved = true
                                } else {
                                    KeychainService.delete(forKey: "openai_api_key")
                                    keyIsSaved = false
                                }
                                showingKeyInput = false
                            }
                        }
                    }
                }
                .presentationDetents([.medium])
            }
        }
    }
}
