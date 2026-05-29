# terminal-translator

Um aplicativo/utility para traduzir texto usando provedores de IA, incluindo Gemini, com preferências de usuário e estilos de tradução. Este repositório contém código Swift voltado a plataformas Apple (via Xcode).

> Observação: Este README foi gerado com base no contexto disponível. Seções marcadas com "[Confirme]" podem precisar de ajustes conforme a estrutura real do projeto.

## Visão Geral
- Núcleo: `TranslationProvider` (protocolo) com implementações como `GeminiTranslationProvider` para chamar a API do Google Gemini.
- Preferências: `TranslatorPreferences` armazena configurações como a chave de API (`geminiAPIKey`).
- Idiomas e Estilos: Tipos como `Language` e `TranslationStyle` controlam idioma de origem/alvo e instruções de estilo (formalidade, tom, etc.).
- Tratamento de Erros: Tipos como `TranslationError` encapsulam erros comuns (chave ausente, rede, parsing, etc.).
- Interface [Confirme]: Pode ser um app macOS/iOS com UI em SwiftUI ou AppKit. Caso seja um utilitário de terminal, o alvo pode ser um executável CLI.

## Fluxo de Tradução (Exemplo)
1. Verificação de disponibilidade: `isAvailable` retorna true quando a `geminiAPIKey` está configurada.
2. Preparação do prompt: Combina idioma de origem, destino e `style.promptInstruction` com regras claras para retorno somente do texto traduzido.
3. Chamada da API Gemini: `POST` para `models/gemini-3.1-flash-lite:generateContent` com `temperature` baixo (0.2) e `maxOutputTokens` elevado.
4. Parsing da resposta: Extrai `candidates[0].content.parts[0].text` e retorna o resultado sem quebras desnecessárias.

## Requisitos
- Xcode 15+ [Confirme]
- Swift 5.9+ [Confirme]
- macOS 13+ para desenvolvimento [Confirme]
- Chave de API do Google Gemini (configure em Preferências ou variável de ambiente; ver seção Configuração)

## Configuração
1. Obtenha uma chave de API do Gemini em: https://ai.google.dev
2. No app, defina a chave em `TranslatorPreferences.geminiAPIKey` (via UI de Preferências ou arquivo de configuração) [Confirme].
3. Opcional: Use variáveis de ambiente ou Keychain para armazenar a chave de forma segura [Confirme].

## Execução Local (Desenvolvimento)
- Abra o projeto no Xcode.
- Selecione o esquema alvo (App ou CLI) [Confirme].
- Pressione Run (⌘R).

Para testar a camada de tradução sem UI, você pode criar um snippet simples:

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
