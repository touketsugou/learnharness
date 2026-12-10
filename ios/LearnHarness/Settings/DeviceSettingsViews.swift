import LHAPI
import LHRender
import SwiftUI

/// The dictation engine: a preference stored on this iPhone.
struct DictationSettingsView: View {
	@AppStorage(DictationController.engineKey) private var engine = DictationController.Engine.apple.rawValue

	var body: some View {
		Form {
			Section {
				Picker("Engine", selection: $engine) {
					Text("On this iPhone").tag(DictationController.Engine.apple.rawValue)
					Text("Deepgram").tag(DictationController.Engine.deepgram.rawValue)
				}
				.pickerStyle(.inline)
				.labelsHidden()
			} header: {
				Text("Engine")
			} footer: {
				Text(engine == DictationController.Engine.deepgram.rawValue
					? "Uses the server’s Deepgram key (Providers → Dictation); the transcript is inserted when you stop. Stored on this iPhone."
					: "Apple’s on-device speech recognition with live words. Stored on this iPhone.")
			}
		}
		.navigationTitle("Dictation")
		.lhScreen()
	}
}

/// The server this app talks to, its version, and signing out.
struct ServerView: View {
	@Environment(AppModel.self) private var app
	@State private var confirming = false
	/// nil while loading; "—" when the version could not be fetched.
	@State private var version: String?

	var body: some View {
		Form {
			Section {
				LabeledContent("Address", value: app.serverAddress ?? "—")
				LabeledContent("Version") {
					if let version {
						Text(version)
					} else {
						ProgressView()
					}
				}
			}
			Section {
				Button("Sign Out", role: .destructive) { confirming = true }
			} footer: {
				Text("Removes the access token and this server’s offline copies from this iPhone.")
			}
		}
		.navigationTitle("Server")
		.lhScreen()
		// Fetched on every visit; offline or an older server shows "—".
		.task {
			version = nil
			guard let client = app.client else { version = "—"; return }
			do {
				version = try await client.serverVersion()
			} catch is CancellationError {
			} catch {
				version = "—"
			}
		}
		.confirmationDialog("Sign out of this server?", isPresented: $confirming, titleVisibility: .visible) {
			Button("Sign Out", role: .destructive) { Task { await app.signOut() } }
		}
	}
}
