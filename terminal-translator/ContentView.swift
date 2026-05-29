//
//  ContentView.swift
//  terminal-translator
//

import SwiftUI
import AppKit
import Translation

struct ContentView: View {
    @EnvironmentObject var viewModel: TranslationViewModel
    @EnvironmentObject var preferences: TranslatorPreferences

    @State private var showingSourcePicker = false
    @State private var showingTargetPicker = false
    @State private var isHoveringCopy = false
    @State private var translationConfig: TranslationSession.Configuration?

    private var sourceLangName: String {
        if viewModel.sourceLanguageID.isEmpty { return "Auto Detect" }
        return Language.all.first { $0.id == viewModel.sourceLanguageID }?.name ?? "Unknown"
    }

    private var targetLangName: String {
        return Language.all.first { $0.id == viewModel.targetLanguageID }?.name ?? "Unknown"
    }

    var body: some View {
        VStack(spacing: 0) {
            headerView
            Divider()
            editorArea
            Divider()
            resultArea
            Divider()
            footerView
        }
        .frame(width: 640, height: 520)
        .background(Color(NSColor.windowBackgroundColor))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .shadow(color: Color.black.opacity(0.15), radius: 15, x: 0, y: 5)
        .preferredColorScheme(colorScheme)
        // Command+Enter to Translate manually
        .onCommand(#selector(NSResponder.insertNewline(_:))) {
            Task { await viewModel.translate() }
        }
        .onChange(of: viewModel.translationTrigger) { _ in
            if preferences.preferLocalTranslation {
                let src = viewModel.sourceLanguageID.isEmpty ? nil : Locale.Language(identifier: viewModel.sourceLanguageID)
                let tgt = Locale.Language(identifier: viewModel.targetLanguageID)
                
                if translationConfig?.source == src && translationConfig?.target == tgt {
                    translationConfig?.invalidate()
                } else {
                    translationConfig = TranslationSession.Configuration(source: src, target: tgt)
                }
            }
        }
        .translationTask(translationConfig) { session in
            guard preferences.preferLocalTranslation, !viewModel.sourceText.isEmpty else { return }
            do {
                viewModel.isTranslating = true
                let response = try await session.translate(viewModel.sourceText)
                viewModel.translatedText = response.targetText
                viewModel.usedProvider = "Apple Translate"
                viewModel.isTranslating = false
            } catch {
                print("Apple Translate error: \(error)")
                // Fallback to Gemini
                Task {
                    await viewModel.translateWithGemini()
                }
            }
        }
    }

    private var colorScheme: ColorScheme? {
        switch preferences.theme {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }

    // MARK: - Subviews

    private var headerView: some View {
        HStack(spacing: 16) {
            Image(systemName: "globe")
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(.accent)

            // Source Picker
            Button(action: { showingSourcePicker = true }) {
                HStack(spacing: 4) {
                    Text(sourceLangName)
                    Image(systemName: "chevron.up.chevron.down").font(.system(size: 10))
                }
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.textPrimary)
            }
            .buttonStyle(.plain)
            .popover(isPresented: $showingSourcePicker, arrowEdge: .bottom) {
                LanguagePickerView(title: "Translate From", selection: $viewModel.sourceLanguageID, allowAutoDetect: true)
            }

            // Swap Button
            Button(action: { viewModel.swapLanguages() }) {
                Image(systemName: "arrow.left.arrow.right")
                    .foregroundColor(viewModel.sourceLanguageID.isEmpty ? .textTertiary : .textSecondary)
                    .font(.system(size: 12, weight: .semibold))
            }
            .buttonStyle(.plain)
            .disabled(viewModel.sourceLanguageID.isEmpty)

            // Target Picker
            Button(action: { showingTargetPicker = true }) {
                HStack(spacing: 4) {
                    Text(targetLangName)
                    Image(systemName: "chevron.up.chevron.down").font(.system(size: 10))
                }
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.textPrimary)
            }
            .buttonStyle(.plain)
            .popover(isPresented: $showingTargetPicker, arrowEdge: .bottom) {
                LanguagePickerView(title: "Translate To", selection: $viewModel.targetLanguageID, allowAutoDetect: false)
            }

            Spacer()

            // Translate Action Button
            Button(action: { Task { await viewModel.translate() } }) {
                HStack(spacing: 6) {
                    Text("Translate")
                    Text("⌘↵").foregroundColor(.textTertiary)
                }
                .font(.system(size: 12, weight: .medium))
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(Color.accent.opacity(0.15))
                .foregroundColor(.accent)
                .cornerRadius(6)
            }
            .buttonStyle(.plain)
            .keyboardShortcut(.return, modifiers: .command)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    private var editorArea: some View {
        ZStack(alignment: .topLeading) {
            TextEditor(text: $viewModel.sourceText)
                .font(.system(size: 16, weight: .regular))
                .foregroundColor(.textPrimary)
                .scrollContentBackground(.hidden)
                .background(Color.clear)
                .padding(12)

            if viewModel.sourceText.isEmpty {
                Text("Type or paste text to translate...")
                    .font(.system(size: 16))
                    .foregroundColor(.textTertiary)
                    .padding(16)
                    .allowsHitTesting(false)
            }

            VStack {
                Spacer()
                HStack {
                    Spacer()
                    Button(action: { viewModel.pasteFromClipboard() }) {
                        Image(systemName: "doc.on.clipboard")
                            .font(.system(size: 14))
                            .foregroundColor(.textSecondary)
                            .padding(8)
                            .background(Color.surfaceLight)
                            .cornerRadius(6)
                    }
                    .buttonStyle(.plain)
                    .help("Paste from clipboard")
                    .padding(12)
                }
            }
        }
        .frame(height: 200)
    }

    private var resultArea: some View {
        ZStack(alignment: .topLeading) {
            Color(NSColor.controlBackgroundColor).opacity(0.5) // Clean recessed look

            if viewModel.isTranslating {
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        ProgressView()
                            .scaleEffect(0.8)
                        Spacer()
                    }
                    Spacer()
                }
            } else if let error = viewModel.currentError {
                VStack(alignment: .center, spacing: 8) {
                    Spacer()
                    Image(systemName: "exclamationmark.triangle")
                        .font(.system(size: 24))
                        .foregroundColor(.orange)
                    Text(error.localizedDescription)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.textPrimary)
                    Text(error.suggestion)
                        .font(.system(size: 12))
                        .foregroundColor(.textSecondary)
                        .multilineTextAlignment(.center)
                    Spacer()
                }
                .frame(maxWidth: .infinity)
                .padding()
            } else {
                ScrollView {
                    Text(viewModel.translatedText)
                        .font(.system(size: 16, weight: .regular))
                        .foregroundColor(.textPrimary)
                        .frame(maxWidth: .infinity, alignment: .topLeading)
                        .padding(16)
                        .textSelection(.enabled)
                }

                // Copy overlay
                if !viewModel.translatedText.isEmpty {
                    VStack {
                        Spacer()
                        HStack {
                            Spacer()
                            Button(action: { viewModel.copyToClipboard() }) {
                                HStack(spacing: 6) {
                                    Image(systemName: "doc.on.doc")
                                    Text("Copy")
                                }
                                .font(.system(size: 12, weight: .medium))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(isHoveringCopy ? Color.white.opacity(0.15) : Color.surfaceLight)
                                .foregroundColor(.textPrimary)
                                .cornerRadius(6)
                            }
                            .buttonStyle(.plain)
                            .onHover { isHoveringCopy = $0 }
                            .padding(12)
                        }
                    }
                }
            }
        }
    }

    private var footerView: some View {
        HStack {
            // Style Picker
            Picker("", selection: $preferences.translationStyle) {
                ForEach(TranslationStyle.allCases, id: \.self) { style in
                    Text(style.label).tag(style)
                }
            }
            .pickerStyle(.menu)
            .labelsHidden()
            .frame(width: 120)

            Spacer()

            if !viewModel.usedProvider.isEmpty {
                HStack(spacing: 4) {
                    Image(systemName: viewModel.usedProvider == "Gemini" ? "sparkles" : "apple.logo")
                        .font(.system(size: 10))
                    Text(viewModel.usedProvider)
                        .font(.system(size: 11))
                }
                .foregroundColor(.textSecondary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Color.clear)
    }
}
