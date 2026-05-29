# 🧠 macOS Translator

A native macOS translation utility built with Swift, inspired by Raycast. It provides fast, system-wide translation through a command-palette interface that can be triggered from anywhere in macOS.

---

## ✨ Overview

macOS Translator is a lightweight native macOS app that enables instant translation directly from the system using a global shortcut.

It is designed to feel like a system-level tool rather than a traditional application, running in the background and appearing instantly when needed.

The app supports multiple translation providers, including:

* Apple Translation (native framework)
* Google Gemini API (optional, user-provided key)

---

## ⚡ Key Features

* Native macOS experience built with Swift
* Global command palette interface (Raycast-style)
* Instant translation from anywhere in the system
* Minimal and fast UI overlay
* Apple Translation framework integration
* Optional Gemini API support via user key
* Lightweight background execution

---

## ⌨️ Keyboard Shortcuts

| Action          | Shortcut         |
| --------------- | ---------------- |
| Open Translator | `Option + Space` |
| Open Settings   | `Command + ,`    |

---

## 🧠 Translation Providers

### 🍎 Apple Translation (Default)

Uses Apple’s native Translation framework for fast, system-level translation when available.

### 🤖 Gemini API (Optional)

Users can configure their own Google Gemini API key to enable cloud-based translation with higher flexibility and quality.

---

## ⚙️ How It Works

1. Press `Option + Space`
2. Command palette appears instantly
3. Type or paste text
4. Select or confirm translation
5. Result is shown immediately and can be copied

---

## 🧱 Architecture

The app is fully native and built using Swift technologies:

* Swift
* SwiftUI (UI layer)
* AppKit (system integration)
* NSPanel / overlay window for command palette
* NSEvent global monitors for hotkeys
* Apple Translation Framework
* URLSession (for Gemini API requests)

---

## 📁 Project Structure

```text id="k9m2pa"
macos-translator/
├── App/                   # App entry point
├── Core/
│   ├── Translation/       # Translation engine abstraction
│   ├── Providers/         # Apple / Gemini implementations
│   └── Models/
├── UI/
│   ├── CommandPalette/    # Raycast-style overlay
│   ├── Settings/
│   └── Components/
├── Services/
│   ├── Hotkeys/           # Global shortcut handling
│   ├── Clipboard/
│   └── Permissions/
├── Resources/
└── macos-translator.swift
```

---

## 🛠️ Development

### Requirements

* macOS 13+
* Xcode 15+
* Swift 5.9+

---

### Build & Run

Open the project in Xcode:

```text id="q8x1md"
open macos-translator.xcodeproj
```

Then:

* Select target device: **My Mac**
* Press **Run (▶)**

---

### Build Release Version

In Xcode:

```text id="v7c9pl"
Product → Archive
```

Then export as macOS App.

---

## 🔐 Permissions

macOS may request permissions on first run:

* Accessibility Access (for global hotkeys)
* Input Monitoring (for shortcut detection)

Enable them in:

```text id="s1f7xq"
System Settings → Privacy & Security
```

---

## 🧠 Design Philosophy

* Instant response (<100ms UI feel)
* Zero friction interaction
* Always available, never intrusive
* Keyboard-first experience
* Native macOS consistency

---

## 🚀 Roadmap

* Inline translation (selected text)
* Menu bar companion mode
* Translation history
* Offline mode improvements
* More LLM providers (OpenAI, Claude, local models)
* Smart auto-detection of language
* Better animation system for command palette

---

## ⚠️ Notes

* Apple Translation support depends on macOS version
* Gemini API requires user-provided API key
* Global shortcuts require Accessibility permissions

---

## 📄 License

MIT License
