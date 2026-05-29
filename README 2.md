# terminal-translator

Um aplicativo macOS para traduzir texto usando provedores de IA, incluindo Google Gemini, com preferências de usuário e estilos de tradução.

> Observação: Este README foi ajustado para macOS. Seções marcadas com "[Confirme]" podem precisar de ajustes conforme a estrutura real do seu projeto (nomes de targets, telas, etc.).

## Visão Geral
- Plataforma: macOS (app).
- Núcleo: `TranslationProvider` (protocolo) com implementações como `GeminiTranslationProvider` para chamar a API do Google Gemini.
- Preferências: `TranslatorPreferences` armazena configurações como a chave de API (`geminiAPIKey`).
- Idiomas e Estilos: Tipos como `Language` e `TranslationStyle` controlam idioma de origem/alvo e instruções de estilo (formalidade, tom, etc.).
- Tratamento de Erros: `TranslationError` encapsula erros comuns (chave ausente, rede, parsing, etc.).
- UI [Confirme]: Interface em SwiftUI/AppKit para entrada de texto, seleção de idiomas e estilo, e visualização do resultado.

## Fluxo de Tradução
1. Verificação de disponibilidade: `isAvailable` retorna true quando a `geminiAPIKey` está configurada.
2. Preparação do prompt: Combina idioma de origem, destino e `style.promptInstruction` com regras para retornar somente o texto traduzido.
3. Chamada da API Gemini: `POST` para `models/gemini-3.1-flash-lite:generateContent` com `temperature` 0.2 e `maxOutputTokens` 8192.
4. Parsing da resposta: Extrai `candidates[0].content.parts[0].text` e retorna o texto podado.

## Requisitos
- Xcode 15+ [Confirme]
- Swift 5.9+ [Confirme]
- macOS 13+ para desenvolvimento [Confirme]
- Chave de API do Google Gemini

## Configuração da Chave de API (macOS)
- Abra o app e acesse a tela de Preferências [Confirme].
- Insira sua chave em `Gemini API Key` para habilitar o provedor.
- Alternativas avançadas:
  - Keychain: armazenar e ler com segurança.
  - Variáveis de ambiente: carregar no launch do app [Confirme].

## Executando em Desenvolvimento (macOS)
1. Abra o projeto no Xcode.
2. Selecione o esquema do app macOS.
3. Ajuste Signing & Capabilities (Time/Team) caso necessário.
4. Run (⌘R) para iniciar o app.

Para testar a camada de tradução isoladamente:
```swift
let provider = GeminiTranslationProvider(preferences: TranslatorPreferences(geminiAPIKey: "SUA_CHAVE"))
Task {
    do {
        let result = try await provider.translate(
            text: "Hello world",
            from: "en",
            to: "pt",
            style: .default // ajuste conforme seu enum
        )
        print(result)
    } catch {
        print("Erro: \(error)")
    }
}
