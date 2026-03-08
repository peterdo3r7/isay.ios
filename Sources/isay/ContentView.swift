import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var model: IsayModel

    var body: some View {
        NavigationStack {
            VStack(spacing: 18) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("WhisperLiveKit (wlk) URL")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    TextField("ws://localhost:8000/asr", text: $model.wlkWsUrl)
                        .textFieldStyle(.roundedBorder)
                        .keyboardType(.URL)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Ollama URL")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    TextField("http://localhost:11434", text: $model.ollamaUrl)
                        .textFieldStyle(.roundedBorder)
                        .keyboardType(.URL)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                }

                Toggle("Auto-start recording", isOn: $model.autoStart)
                    .padding(.top, 8)

                HStack(spacing: 16) {
                    Button(model.isRunning ? "Stop" : "Start") {
                        model.isRunning ? model.stop() : model.start()
                    }
                    .buttonStyle(.borderedProminent)

                    Button("Clear") {
                        model.clear()
                    }
                    .buttonStyle(.bordered)
                }
                .padding(.top, 12)

                ScrollView {
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(model.messages, id: \.
self) { msg in
                            HStack(alignment: .top) {
                                Text(msg.role.prefix(1).uppercased())
                                    .font(.footnote.weight(.bold))
                                    .frame(width: 24, height: 24)
                                    .background(.ultraThickMaterial)
                                    .clipShape(Circle())

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(msg.role.capitalized)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                    Text(msg.text)
                                        .font(.body)
                                }
                            }
                            .padding(10)
                            .background(Color(uiColor: .secondarySystemBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                    }
                    .padding(.vertical, 8)
                }
            }
            .padding()
            .navigationTitle("isay (wlk + ollama)")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: model.pingServers) {
                        Image(systemName: "wifi").foregroundStyle(model.isConnected ? .green : .secondary)
                    }
                }
            }
        }
        .alert("Error", isPresented: $model.showError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(model.errorMessage)
        }
        .task {
            if model.autoStart {
                model.start()
            }
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView().environmentObject(IsayModel())
    }
}
