//
//  LanguagePickerView.swift
//  terminal-translator
//

import SwiftUI

struct LanguagePickerView: View {
    let title: String
    @Binding var selection: String
    let allowAutoDetect: Bool
    @Environment(\.dismiss) private var dismiss

    @State private var searchText = ""

    private var filteredLanguages: [Language] {
        if searchText.isEmpty {
            return Language.all
        }
        return Language.all.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.id.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.textPrimary)

                Text("Choose the language used in your translation flow")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.textSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)
            .padding(.top, 16)
            .padding(.bottom, 12)

            TextField("Search language...", text: $searchText)
                .textFieldStyle(.plain)
                .padding(10)
                .background(Color.surfaceLight)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .padding(.horizontal, 16)
                .padding(.bottom, 12)

            Divider()
                .background(Color.dividerLine)

            List {
                if allowAutoDetect && searchText.isEmpty {
                    LanguageRow(
                        name: "Auto Detect",
                        flag: "✨",
                        isSelected: selection == "",
                        action: { select("") }
                    )
                }

                ForEach(filteredLanguages) { lang in
                    LanguageRow(
                        name: lang.name,
                        flag: lang.flag,
                        isSelected: selection == lang.id,
                        action: { select(lang.id) }
                    )
                }
            }
            .listStyle(.sidebar)
        }
        .frame(width: 260, height: 400)
        .background(
            ZStack {
                VisualEffectView(material: .popover, blendingMode: .behindWindow)
                LinearGradient(
                    colors: [Color.white.opacity(0.06), .clear],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            }
        )
    }

    private func select(_ id: String) {
        selection = id
        dismiss()
    }
}

private struct LanguageRow: View {
    let name: String
    let flag: String
    let isSelected: Bool
    let action: () -> Void

    @State private var isHovered = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Text(flag)
                    .font(.system(size: 16))
                Text(name)
                    .font(.system(size: 13, weight: isSelected ? .medium : .regular))
                    .foregroundColor(isSelected ? .white : .textPrimary)
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark")
                        .foregroundColor(.accent)
                        .font(.system(size: 12, weight: .bold))
                }
            }
            .padding(.vertical, 6)
            .padding(.horizontal, 8)
            .background(
                RoundedRectangle(cornerRadius: 6)
                    .fill(isSelected ? Color.accent.opacity(0.16) : (isHovered ? Color.white.opacity(0.08) : Color.clear))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 6)
                    .stroke(isSelected ? Color.accent.opacity(0.22) : Color.clear, lineWidth: 1)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
    }
}
