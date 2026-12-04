import SwiftUI

@main
struct TestRQApp: App {
    var body: some Scene {
        WindowGroup("Test RQ") {
            ContentView().frame(minWidth: 520, minHeight: 420)
        }
    }
}

struct ContentView: View {
    @State private var method = "GET"
    @State private var urlText = "https://httpbin.org/get"
    @State private var output = "Press Send to make a request."
    @State private var loading = false

    let methods = ["GET", "POST", "PUT", "DELETE", "HEAD"]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Picker("", selection: $method) {
                    ForEach(methods, id: \.self) { Text($0) }
                }
                .labelsHidden()
                .frame(width: 100)

                TextField("https://example.com", text: $urlText)
                    .textFieldStyle(.roundedBorder)
                    .onSubmit(send)

                Button(action: send) {
                    Text(loading ? "Sending…" : "Send")
                }
                .keyboardShortcut(.return)
                .disabled(loading)
            }

            ScrollView {
                Text(output)
                    .font(.system(.body, design: .monospaced))
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .topLeading)
                    .padding(8)
            }
            .background(Color(nsColor: .textBackgroundColor))
            .cornerRadius(6)
        }
        .padding()
    }

    func send() {
        guard let url = URL(string: urlText.trimmingCharacters(in: .whitespaces)),
              url.scheme != nil else {
            output = "Invalid URL."
            return
        }
        var req = URLRequest(url: url)
        req.httpMethod = method
        req.timeoutInterval = 20
        loading = true
        output = "Sending…"
        let start = Date()

        Task {
            do {
                let (data, resp) = try await URLSession.shared.data(for: req)
                let ms = Int(Date().timeIntervalSince(start) * 1000)
                let http = resp as? HTTPURLResponse
                let headers = (http?.allHeaderFields ?? [:])
                    .map { "\($0.key): \($0.value)" }
                    .sorted()
                    .joined(separator: "\n")
                let body = String(data: data, encoding: .utf8) ?? "<\(data.count) bytes of binary data>"
                output = "Status: \(http?.statusCode ?? 0)\nTime: \(ms) ms\n\n--- Headers ---\n\(headers)\n\n--- Body ---\n\(body)"
            } catch {
                output = "Error: \(error.localizedDescription)"
            }
            loading = false
        }
    }
}
