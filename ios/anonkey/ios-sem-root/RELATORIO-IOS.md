# RELATÓRIO — entrega iOS sem jailbreak (AnonKey)

Data: 27/12/2026. Pasta: `/sdcard/ANON/biblioteca/10-ios-hacking/produto-keylogger/ios-sem-root/`.
Ambiente de escrita: Debian proot no celular Android (sem macOS, sem Xcode, sem iPhone, sem `swiftc`). Nada foi apagado; `/sdcard/Flex` e o bot Takaba não foram tocados.

## 1. Arquivos criados / editados

| Arquivo | Ação | Conteúdo |
|---|---|---|
| `TecladoAnonKey/KeyboardViewController.swift` | **criado** | Extensão `UIInputViewController` completa (Swift 5/ARC, UIKit+Foundation): QWERTY ASCII + camada 123/símbolos, shift, backspace, espaço, return, globo; teclado em `UIStackView`/`UIButton` com altura 250 pt; verifica `hasFullAccess` e mostra "Ative Acesso Completo nos Ajustes"; buffer em memória; envio em lote por `URLSession` POST a cada 5 s ou 20 eventos; Bearer; payload `ts/app/kind/cls/secure/text`; retry em erro; comentários honestos sobre senha/`secure` falso e bundle id do host inacessível (`APP_KEY = "ios-keyboard"`). |
| `TecladoAnonKey/Info.plist` | **criado** | `NSExtension` com `com.apple.keyboard-service`, `RequestsOpenAccess=true`, `PrimaryLanguage=pt-BR`, `IsASCIICapable=true`, `NSExtensionPrincipalClass=$(PRODUCT_MODULE_NAME).KeyboardViewController`; bundle `net.c2.anonkey.teclado`; `CFBundleDisplayName=AnonKey`; ATS dev (`NSAllowsArbitraryLoads=true`, `NSAllowsLocalNetworking=true`) + `NSLocalNetworkUsageDescription`. |
| `AppHost/App.swift` | **criado** | App host SwiftUI (`@main AnonKeyApp` + `ContentView`) com texto passo a passo de ativação do teclado (Ajustes → Geral → Teclado → Teclados → Adicionar → AnonKey → Permitir Acesso Completo) e limites. iOS 17+/Xcode 15. |
| `AppHost/Info.plist` | **criado** | Host mínimo `net.c2.anonkey`: `UIApplicationSceneManifest`, `UILaunchScreen`, orientação retrato, ATS dev + `NSLocalNetworkUsageDescription`. |
| `Collector/Collector.swift` | **editado (mínimo)** | Imports que faltavam (`BackgroundTasks`, `UserNotifications`); comentários de C2 atualizados para `c2.py`, HTTP local/ATS e link do `bypasses-2026-12-27.md`. Nenhuma lógica reescrita. |
| `Collector/Info.plist` | **editado (mínimo)** | Incluído `BGTaskSchedulerPermittedIdentifiers = [net.c2.collector.refresh]` (sem isso o BGTaskScheduler falha em runtime), `NSLocalNetworkUsageDescription`, `UILaunchScreen` vazio no lugar de `UILaunchStoryboardName` (não há storyboard); comentário de ATS para dev HTTP. |
| `Collector/LEIA-ME-Collector.md` | **criado** | Escopo do Collector (coleta/não coleta), config C2, build Xcode 15 e IPA sem assinatura, Sideloadly no Windows com Apple ID grátis (7 dias), TrollStore (com correção de versões), AltStore/SideStore, troubleshooting. |
| `ios-sem-root/LEIA-ME.md` | **criado** | Estrutura escolhida (`AppHost/` + `TecladoAnonKey/`), matriz sem jailbreak, o que não existe, comparação com `bypasses-2026-12-27.md`/DarkSword, build em 2 targets, ativação no iPhone, fluxo notebook `c2.py` → iPhone → painel, ATS/Rede Local, análise do `profile.mobileconfig`, limites técnicos, checklist de teste. |
| `RELATORIO-IOS.md` | **criado** | Este relatório. |

Não modificados: `profile.mobileconfig`, `Collector.swift` (lógica), `README.md`, `TESTES.md`, `c2.py` etc.

## 2. O que foi validado de fato aqui

1. **Plists XML**: `TecladoAnonKey/Info.plist`, `AppHost/Info.plist` e `Collector/Info.plist` parseiam sem erro com `plistlib` (Python 3).
2. **`profile.mobileconfig`**: `plistlib` estrito **falha** com `Invalid base64-encoded string` — esperado, pois o template pré-existente tem placeholders `BASE64_DER_CERT` (13 chars) e `CHANGE-ME-SECRET` dentro de `<data>`. O arquivo é um template não assinado; documentado no `LEIA-ME.md` (não foi alterado). Se editado manualmente com placeholders em `<data>`, o iOS também rejeita; substituir por base64 válido antes de instalar.
3. **Balanceamento léxico** de `KeyboardViewController.swift`, `AppHost/App.swift` e `Collector.swift` (`{}`, `()`, `[]` ignorando strings/comentários): balanceado.
4. **Contrato com o `c2.py`**: subi o `c2.py` local em porta de teste e enviei um lote sintético de 5 registros no formato do teclado (`insert`, `insert`, `space`, `del`, `return`, `app=ios-keyboard`, `cls=TecladoAnonKey`, `secure=false`):
   - `POST /ingest` com Bearer correto → `{"ok": true, "saved": 5}`;
   - Bearer errado → HTTP 401;
   - `GET /loot` → 5 linhas; `GET /api/stats` → `{"total": 5, "by_app": {"ios-keyboard": 5}, "by_kind": {"insert": 2, "space": 1, "del": 1, "return": 1}}`.
   - O painel HTML do `c2.py` exibe `app`, `kind`, campo (`cls`/`src`/`dev`) e `text` exatamente como enviados.
5. **Conteúdo/config cruzado**: bundle ids conferidos (`net.c2.anonkey` → extensão `net.c2.anonkey.teclado`, prefixo correto); `NSExtensionPrincipalClass` casa com o nome de produto `TecladoAnonKey`; constantes `C2_URL`/`TOKEN`/`APP_KEY` documentadas; sem dependências externas nos Swift.

## 3. O que NÃO foi compilado/testado (limitação real)

- **Sem Xcode/macOS ou `swiftc`**: nenhum dos três `.swift` foi compilado. Não há garantia de zero warnings/erros de tipagem/API até abrir no Xcode 15.
- **Sem iPhone/iOS real**: nada de teclado, Acesso Completo, Xcode build, Sideloadly, TrollStore, AltStore/SideStore, prompts de permissão, ATS/Rede Local, background do Collector foi executado.
- **Pontos que o compilador pode reclamar (verificar no Xcode)**:
  - `KeyboardViewController.textDocumentProxy` foi usado como **não-opcional** (`textDocumentProxy.insertText(...)`), que é a assinatura atual do `UIInputViewController` no Swift. Se o SDK usado expuser opcional, trocar por `textDocumentProxy?.insertText(...)` nos 4 pontos (insertText/deleteBackward).
  - `KeyButton` é subclasse de `UIButton` sem init próprio (herda `init(type:)`); o alvo `@objc` recebe `UIButton` e faz cast para `KeyButton` — padrão seguro, mas só o compilador confirma.
  - `Timer(timeInterval:repeats:block:)` + `RunLoop.main.add(timer, forMode: .common)` e `view.heightAnchor.constraint(...)` com prioridade 999 no root de `UIInputViewController` são padrões conhecidos; validar visual/altura em iPhone com e sem Face ID e em paisagem (altura fixa de 250 pt pode ficar alta em paisagem).
  - `NSExtensionPrincipalClass = $(PRODUCT_MODULE_NAME).KeyboardViewController` exige que o Product Name/Module Name do target da extensão seja `TecladoAnonKey`; se o Xcode sanitizar outro nome, ajustar o plist.
  - `UIBackgroundModes`/`BGTaskSchedulerPermittedIdentifiers` no Collector: incluídos no plist; se o Xcode reescrever o plist ou usar `GENERATE_INFOPLIST_FILE=YES`, conferir as chaves.
- **Sideloadly + extensão de teclado**: o IPA tem host + `.appex`; depende de versão do Sideloadly que re-assine app extensions e do limite de App IDs do Apple ID grátis (host + extensão = 2 IDs; 7 dias de validade). Não testado.
- **TrollStore**: documentado com correção honesta — o repositório (`bypasses-2026-12-27.md`/`panorama-2026-12-27.md`) diz TrollStore 2.1.1 congelado em iOS 14.0 beta 2–16.6.1, 16.7 RC e 17.0 (CVE-2023-41991). As faixas do briefing (A14–A17/M1–M2 até 17.3.1; A12/A13 até 18.7.1/26.0.1) são do **Dopamine 3.0** (jailbreak), não do TrollStore.
- **`Collector.swift`**: além dos imports adicionados, não foi reescrito nem compilado; o `@main AppDelegate` com `UIApplicationDelegate` + `window` deve funcionar sem `UIApplicationSceneManifest`, mas validar no Xcode. O `Collector` continua sem `NSExceptionDomains` para HTTP local (usa `NSAllowsArbitraryLoads` quando o usuário trocar para `<true/>`).
- **`profile.mobileconfig`**: não alterado; payloads `com.apple.mdm` não funcionam sem servidor MDM/APNs real; `<data>` placeholders inválidos como base64; perfil sem assinatura. Tudo documentado no `LEIA-ME.md`.
- **ATS em extensão de teclado**: a exceção foi incluída nos dois Info.plist (host e extensão), pois a extensão roda em processo/bundle próprio. O comportamento exato do prompt de Rede Local (iOS 14+) para extensão de teclado não foi verificado em aparelho — testar; se falhar, usar C2 público HTTPS.
- **Sem persistência do buffer do teclado**: se a extensão for encerrada antes do flush (5 s/20 eventos), o lote pendente se perde (limitação conhecida e documentada; próximo passo possível: App Group + arquivo, que exige entitlement/conta paga).

## 4. Riscos e observações

- **Legais/éticos**: o kit só deve rodar em aparelho próprio ou com autorização formal documentada (caso de advogado). Teclado com Full Access vê texto sensível de campos comuns; senhas ficam protegidas pelo iOS. Distribuição fora da App Store; não é stealth.
- **Rede**: HTTP sem TLS expõe token e texto na Wi-Fi; usar HTTPS em produção. Token fica embutido no binário do teclado (constante) — quem tiver o IPA consegue extrair.
- **Apple ID grátis**: expira em 7 dias (teclado para de funcionar até re-assinar); Sideloadly/AltStore exigem internet e iTunes/iCloud no Windows; AltStore/SideStore têm suporte irregular a app extensions — preferir Sideloadly ou conta paga.
- **Sem jailbreak não há mágica**: nada aqui lê senhas, outros apps, SMS/iMessage ou o teclado nativo; exploit zero-click (DarkSword etc.) é outro trabalho (por versão/SoC, sem PoC público pronto).

## 5. Próximos passos (ordem sugerida)

1. Abrir `ios-sem-root/` num Mac com Xcode 15, criar `AnonKey.xcodeproj` com os 2 targets conforme `LEIA-ME.md` §3.2 e compilar (corrigir qualquer erro de API que aparecer).
2. Rodar o checklist de teste em iPhone real (`LEIA-ME.md` §7): teclado + Acesso Completo + C2 no notebook + painel; testar campo de senha; testar sem Acesso Completo; testar queda do C2.
3. Gerar IPA sem assinatura, assinar com Sideloadly no Windows (Apple ID grátis) e confirmar que o `.appex` foi embutido/assinado (teclado aparece em Ajustes → Teclado).
4. Testar ATS/Rede Local (HTTP local vs HTTPS público) e, se necessário, ajustar `NSAllowsArbitraryLoads`/usar TLS.
5. Opcional: compilar e testar o Collector (`Collector/LEIA-ME-Collector.md`); se quiser persistência do buffer do teclado, evoluir para App Group + arquivo com conta paga.
