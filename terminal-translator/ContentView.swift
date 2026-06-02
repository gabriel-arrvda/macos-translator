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

    private let panelShape = RoundedRectangle(cornerRadius: 24, style: .continuous)

    private var sourceLangName: String {
        if viewModel.sourceLanguageID.isEmpty { return "Auto Detect" }
        return Language.all.first { $0.id == viewModel.sourceLanguageID }?.name ?? "Unknown"
    }

    private var targetLangName: String {
        return Language.all.first { $0.id == viewModel.targetLanguageID }?.name ?? "Unknown"
    }

    var body: some View {
        ZStack {
            panelBackground

            VStack(spacing: 14) {
                headerView
                contentStack
                footerView
            }
            .padding(18)
        }
        .frame(width: 680, height: 560)
        .background(
            ZStack {
                panelShape
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.panelBackground,
                                Color.panelBackground.opacity(0.94)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

                VStack {
                    LinearGradient(
                        colors: [Color.panelTopGlow, .clear],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .frame(height: 180)
                    Spacer()
                }
                .clipShape(panelShape)
            }
        )
        .overlay(
            panelShape
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
        .clipShape(panelShape)
        .shadow(color: .shadowStrong, radius: 28, x: 0, y: 18)
        .preferredColorScheme(colorScheme)
        // Command+Enter to Translate manually
        .onCommand(#selector(NSResponder.insertNewline(_:))) {
            Task { await viewModel.translate() }
        }
        .onChange(of: viewModel.translationTrigger) {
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

    private var panelBackground: some View {
        ZStack {
            Color.panelBackground

            RadialGradient(
                colors: [Color.accent.opacity(0.18), .clear],
                center: .topLeading,
                startRadius: 30,
                endRadius: 320
            )

            LinearGradient(
                colors: [
                    Color.white.opacity(0.04),
                    Color.clear,
                    Color.black.opacity(0.05)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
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

    private var contentStack: some View {
        HStack(alignment: .top, spacing: 14) {
            editorArea
            resultArea
        }
    }

    private var headerView: some View {
        HStack(spacing: 16) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color.accent.opacity(0.16))
                        .frame(width: 34, height: 34)
                    Image(systemName: "globe")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.accent)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("Terminal Translator")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.textPrimary)
                    Text("Fast translations with native and cloud engines")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.textSecondary)
                }
            }

            // Source Picker
            Button(action: { showingSourcePicker = true }) {
                HStack(spacing: 4) {
                    Text(sourceLangName)
                    Image(systemName: "chevron.up.chevron.down").font(.system(size: 10))
                }
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.textPrimary)
                .capsuleButtonStyle()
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
                    .padding(10)
                    .background(Color.surfaceLight)
                    .clipShape(Circle())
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
                .capsuleButtonStyle()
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
                    Text("⌘↵").foregroundColor(Color.white.opacity(0.72))
                }
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.white)
                .capsuleButtonStyle(filled: true)
            }
            .buttonStyle(.plain)
            .keyboardShortcut(.return, modifiers: .command)
        }
        .padding(.horizontal, 2)
        .padding(.vertical, 4)
    }

    private var editorArea: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader(
                title: "Source",
                subtitle: "Write or paste text",
                icon: "square.and.pencil"
            )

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
                                .padding(10)
                                .background(Color.surfaceLight)
                                .clipShape(Circle())
                        }
                        .buttonStyle(.plain)
                        .help("Paste from clipboard")
                        .padding(12)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(16)
        .glassCard()
    }

    private var resultArea: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader(
                title: "Result",
                subtitle: viewModel.isTranslating ? "Translating now" : "Ready to copy",
                icon: "sparkles.rectangle.stack"
            )

            if viewModel.isTranslating {
                Spacer()
                HStack {
                    Spacer()
                    ProgressView()
                        .scaleEffect(0.9)
                    Spacer()
                }
                Spacer()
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
                .padding(.horizontal, 8)
            } else {
                ScrollView {
                    Text(viewModel.translatedText)
                        .font(.system(size: 16, weight: .regular))
                        .foregroundColor(.textPrimary)
                        .frame(maxWidth: .infinity, alignment: .topLeading)
                        .padding(16)
                        .textSelection(.enabled)
                }

                if !viewModel.translatedText.isEmpty {
                    HStack {
                        Spacer()
                        Button(action: { viewModel.copyToClipboard() }) {
                            HStack(spacing: 6) {
                                Image(systemName: "doc.on.doc")
                                Text("Copy")
                            }
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.textPrimary)
                            .padding(.horizontal, 2)
                            .capsuleButtonStyle()
                        }
                        .buttonStyle(.plain)
                        .onHover { isHoveringCopy = $0 }
                        .opacity(isHoveringCopy ? 1 : 0.96)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(16)
        .glassCard()
    }

    private var footerView: some View {
        HStack {
            HStack(spacing: 8) {
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(.textSecondary)
                Picker("", selection: $preferences.translationStyle) {
                    ForEach(TranslationStyle.allCases, id: \.self) { style in
                        Text(style.label).tag(style)
                    }
                }
                .pickerStyle(.menu)
                .labelsHidden()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.surfaceLight)
            .clipShape(Capsule())

            Spacer()

            if !viewModel.usedProvider.isEmpty {
                HStack(spacing: 4) {
                    Image(systemName: viewModel.usedProvider == "Gemini" ? "sparkles" : "apple.logo")
                        .font(.system(size: 10))
                    Text(viewModel.usedProvider)
                        .font(.system(size: 11))
                }
                .foregroundColor(.textSecondary)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.surfaceLight)
                .clipShape(Capsule())
            }
        }
        .padding(.horizontal, 2)
        .padding(.vertical, 4)
        .background(Color.clear)
    }

    private func sectionHeader(title: String, subtitle: String, icon: String) -> some View {
        HStack {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.accent)
                    .frame(width: 28, height: 28)
                    .background(Color.accent.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.textPrimary)
                    Text(subtitle)
                        .font(.system(size: 11))
                        .foregroundColor(.textSecondary)
                }
            }

            Spacer()
        }
    }
}
