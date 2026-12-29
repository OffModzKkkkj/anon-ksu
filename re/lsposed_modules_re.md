# RE — Módulos LSPosed instalados (12 APKs)

Fonte: `/tmp/opencode/re_mods/lsp/` (APKs) + `sm/` (baksmali parcial: corepatch, whatsappglass, instaglass, hyperspring, tao, fusionstatusbar). Data: 2026-12-26.
APIs: libxposed API 101/102 (módulos novos) vs classic `de.robv.android.xposed` (antigos).

## 1. CorePatch N (org.lsposed.corepatch) — bypass de assinatura/instalação

- `META-INF/xposed/scope.list = system`, `staticScope=true`.
- Entry `r0` registra ~19 hook classes no system_server. Lista completa (de `c.smali` + nomes em `r0.smali`):

| Hook | Alvo (classe/método) | Efeito |
|---|---|---|
| `Manual apk signature verify` | `android.util.apk.ApkSignatureVerifier` → `verify`, `verifyV1Signature` | substitui o retorno por `SigningDetailsWithDigests` sintético (fake) — bypass da assinatura no PM |
| `ApkSignatureVerifierHook` | idem + `getMinimumSignatureSchemeVersionForTargetSdk` | evita exigência do esquema mínimo |
| `ApkSigningBlockUtilsHook` | `parseVerityDigestAndVerifySourceLength`, `verifyIntegrityForVerityBasedAlgorithm` | desliga verificação de integridade v2/v3 |
| `StrictJarVerifierHook` | `android.util.jar.StrictJarVerifier` (`verifyMessageDigest`, `verify`) | v1 verify → no-op |
| `SigningDetailsHook` | `doesSignatureMatchForPermissions`, `checkDowngrade`, `checkCapability` | perm/signature matching e downgrade check → true |
| `PackageManagerServiceUtilsHook` | `verifySignatures` | bypass de colisão de assinatura |
| `ScanPackageUtilsHook` | `assertMinSignatureSchemeIsValid` | relaxa min scheme |
| `ReconcilePackageUtilsHook` | `reconcilePackages` | permite downgrade/reassinar |
| `PackageManagerServiceImplHook` | `verifyInstallFromShell` | instalação via shell sem verificação |
| `PackageInstallerSessionHook` | `shouldUseVerificationService`, `startDeveloperVerificationSession` | desliga verification agent / developer verification |
| `VerifyingSessionHook` | `handleStartVerify` (+ `mInstallFlags`) | desliga verificação do instalador |
| `VerificationParamsHook` | `isAdbVerificationEnabled` | bypass verificação adb |
| `InstallPackageHelperHook` | checagem de pacote instalado (signature match) | usa assinatura anterior (`use_previous_signatures`) |
| `KeySetManagerServiceHook` | `shouldCheckUpgradeKeySetLocked`, `checkUpgradeKeySetLocked` | bypass key-set upgrade |
| `SharedUserSettingHook` | `uidFlags`, `mSigningDetails` | permite shared UID não-preloas (`ALLOW_NON_PRELOADS_SYSTEM_SHAREDUIDS`) |
| `FrameworkParsingPackageUtilsHook` | `computeMinSdkVersion` | `bypass_min_sdk` |
| `AssetManagerHook` | `containsAllocatedTable` | `bypass_resource_arsc_restrictions` |
| `ApplicationInfoHook` | `isPackageWhitelistedForHiddenApis` | `allow_hidden_apis_for_system_apps` |
| `MessageDigestHook` | `java.security.MessageDigest.isEqual` | `bypass_digest` |
| `NtConfigListServiceImplHook` | `isInstallingAppForbidden`, `isStartingAppForbidden` | desliga restrição Nothing/MIUI |

Prefs (SharedPreferences `conf`): `downgrade`, `bypass_min_sdk`, `bypass_verification`, `bypass_resource_arsc_restrictions`, `bypass_digest`, `bypass_exact_sig_match`, `use_previous_signatures`, `allow_hidden_apis_for_system_apps`, `bypass_shared_user`, `disable_verification_agent`, `disable_developer_verification`, `disable_hyperos_adb_install_restrictions`, `bypass_block`.

**Lição para presets**: este módulo é toda uma família "assinatura/instalação". Num app (não system), o equivalente é a família **"Assinatura válida"/"Sem verificação"** já mapeada: hooks em `PackageManager.getPackageInfo` (assinatura), `Signature.toByteArray`/`hashCode`, `PackageInfo.signatures`. Âncoras para DexFind: strings de erro `"Package ... has no signatures that match"`, classes `android.content.pm.Signature`.

## 2. WhatsAppGlass (io.github.sandip_mods.whatsappglass) — barra de vidro no WhatsApp

- libxposed API 102, `staticScope=false`, `exceptionMode=protective`, `autoHotReload=true`; scope `com.whatsapp`, `com.whatsapp.w4b`.
- Entry `core.Main` → hooks de sistema Android (não de classes do WhatsApp):
  - `Activity.onCreate(Bundle)` / `Activity.onResume()`
  - `View.onScrollChanged(int,int,int,int)`
  - `View.setLayoutParams(LayoutParams)`
  - `ViewGroup.measureChildWithMargins(...)`
- Acha as views do WhatsApp por **resource id/nome** (strings em `core/Wa.smali`): `bottom_nav`, `bottom_nav_container`, `bottom_nav_divider`, `nav_phoenix_rounded_background_container`, `navigation_bar_item_active_indicator_view`; nomes de tabs `chats/calls/updates/communities/you/settings/business_tools` (getSelectedItemId/getResources).
- Desenha o vidro por cima: prateleiras `bar/RailGlass`, `bar/BarTransform`, `bar/Backdrop`, `pill/OffThreadPill`, `glass/CapsuleDrawable`, `glass/Shaders` (AGSL RuntimeShader), `motion/SpringCurve`; hot-reload de hooks via `oldHandles` (`replace`).
- **Lição**: hookar classes do Android (`Activity/View/ViewGroup`) e identificar a UI por `getResources().getIdentifier(...)` é o padrão genérico "glass no app X" (não precisa de âncora DEX do app). É exatamente o que o já temos no Flex (`glass` action + `find` por recurso). O que falta no Flex é o **hook de ViewGroup.measureChildWithMargins / View.setLayoutParams** — hoje o Flex só hoka classes por âncora DEX (não classes `android.*`). Para "glass universal" precisaria de um alvo de hook por **nome de classe framework** (o JsonHooks já hooka classes carregadas; carregar `android.view.View` no app funciona via classloader do app? Sim, framework é acessível pelo boot classloader — `Class.forName("android.view.View")` funciona em hook de processo).

## 3. InstaGlass (io.github.maciasdav.instaglass) — mesma receita p/ Instagram

- classic xposed (`HookEntry`), scope `com.instagram.android`.
- Hooks: `Activity.onCreate`, `Activity.onResume`, `View.onScrollChanged`, `View.setLayoutParams`, `ViewGroup.measureChildWithMargins`, `SurfaceView.onAttachedToWindow/onDetachedFromWindow`.
- Classes: `TabBarGlass`, `RailGlass`, `PillDragView`, `VideoBlur` (blur em vídeo), `ScrollWatcher`, `RenderThreadAnim` (usa `android.view.RenderNodeAnimator` para animar na render thread), `Settings.all$1..33` (33 flags de configuração), `LayoutGuard`.
- **Lição**: o mesmo engine de glass foi portado entre WhatsApp e Instagram só trocando a identificação das views-alvo (IDs do resource) e o package do scope. → **Preset "Glass bar"** = template com parâmetros `{pkg, resource ids da tab bar, cores/radius}`.

## 4. HyperSpring (com.icehome.up) — launcher MIUI

- libxposed 101/102, scope `com.miui.home`, `com.mi.android.globallauncher`, `com.android.systemui`, `miui.systemui.plugin`, `com.miui.screenshot`; entradas `ModernEntry` (API 101+) e `LegacyEntry` (classic fallback).
- Hooks por classe do launcher (strings): `com.miui.home.launcher.BaseLauncher`, `.allapps.AllAppsTransitionController`, `.allapps.category.CategoryTitleAdapter`, `.allapps.AllAppsRecyclerView`, `.convertsize.FolderIconConvertSizeController`, `com.miui.home.folder.KxFolderGrid`, `.hotseats.HotSeats`, `.ShortcutIcon`, `com.miui.home.launcher.common.Utilities`.
- Flags/prefs `icehome_*`: `genie_on`, `curtain_on`, `stack_on`, `folder_morph_on`, `folder_glass_on`, `icon_glass_on`, `dock_glass_on`, `menu_on`, `drawer_on`, `wallpaper_zoom`, `press_on`.
- Engenharia: `LauncherSafe` (modo seguro se launcher crashar: `hypertweak_safe.properties` com contador `starts`), detecção de conflito com módulos `com.telon.fx`/`com.kashiplus.tweaks` antes de instalar o CC, `I18n` com textos.
- **Lição**: padrão **safe-mode por contador** em arquivo de prop depois de N starts com falha — mesma ideia do bootguard do anon_phone; e **conflict detection** por pacote.

## 5. FusionStatusBar (io.github.yudigaga.fusionstatusbar) — ícones fundidos/status bar

- libxposed API 102, `staticScope=true`, scope `system`, `com.android.systemui`, `miui.systemui.plugin`, `com.miui.home`, `com.miui.securitycenter`.
- Usa callbacks por pacote: `onPackageLoaded/onPackageReady` (pkg == systemui / miui.systemui.plugin / miui.home / securitycenter), `onModuleLoaded`, `onSystemServerStarting` (hooks em `android.app.ActivityThread.currentActivityThread`, `com.android.server.SystemServer.createSystemContext` para capturar `mSystemContext`).
- Ações: `killall -9 com.miui.home`, `am force-stop com.miui.home`, `am start ... HOME -p com.miui.home`; `sidebar hooks`, `launcher hooks`, `systemui plugin hooks`.
- **Lição**: `onPackageReady` p/ injetar por pacote + `onSystemServerStarting` p/ hooks no servidor. O Flex hoje usa LSPosed classic; **funciona igual** se o hook for por módulo entry (o Flex é um módulo LSPosed com um único entry). O `onSystemServerStarting` é o caminho para hooks tipo CorePatch no Flex (porém o Flex não está no scope `system`).

## 6. DuoStatusBar (io.github.kvmy666.duostatusbar) — status bar dupla

- classic xposed, scope `com.android.systemui`; classes alvo (strings): `com.android.systemui.statusbar.phone.StatusBarIconControllerImpl`, `.StatusIconContainer`, `.statusbar.views.MiuiStatusIconContainer`, `.MiuiStatusBatteryContainer`, `.battery.BatteryMeterView`, `.battery.HwStatusBarBatteryView`, `.shade.ShadeHeaderController`, `.shade.NotificationShadeWindowControllerImpl`, `.screenshot.TakeScreenshotExecutorImpl`, `.shade.PanelType`, `.shade.ShadeExpansionStateManager`, `.statusbar.phone.StatusBarKeyguardViewManager`, `.statusbar.policy.FlashlightControllerImpl`, `.statusbar.phone.IndicatorGardenMaxWidthLinearLayout`, `.MiuiSystemUIApplication`, `.SystemUIApplication`.
- **Lição**: hook por classe conhecida da versão — precisa re-derivar por build; mesmos alvos de SistemaUI que HyperSpring/Aura/Fusion.

## 7. Aura CTRL (vaddempudi.gnanesh.auraofgnanesh) — Gesture/StatusBar/Animations

- classic xposed com MULTIPLAS entradas (`xposed_init` lista 7+ classes): `GestureCustomizations.AuraCtrlHook`, `StatusBarCustomizations.MainHook`, `ListAnimations.MainHook`, `SurfaceAnimations.MainHook`, `Wallpaper.MainHook`, `SurfaceAnimations.PulseMainHook`.
- Scope: `com.android.systemui`, `android`, `com.android.settings` etc. Reinicia systemui via shell (`killall com.android.systemui`, `am force-stop`).
- **Lição**: dividir hooks por "feature entry" (um entry por família) — o mesmo que o Flex faz por regras. Mais um indício de que feature-entry é padrão.

## 8. Amarok (deltazero.amarok) — AppOps/instalador MIUI

- classic xposed; classes: `com.android.settings.Settings$AppOpsDetailsActivity`, `com.miui.packageinstaller`, `com.miui.securitycenter`.
- **Lição**: família "AppOps" e "instalador" — hooks em classes de UI do Settings/instalador.

## 9. Pengeek / Customiuizer (name.monwf.customiuizer)

- libxposed 101, `staticScope=false`; scope: `android`, `system`, `com.android.incallui`, `com.android.settings`, `com.android.systemui`, `com.miui.miwallpaper`, `com.miui.packageinstaller`, `com.miui.powerkeeper`, `com.miui.securitycenter`, `com.miui.home`, `com.miui.screenshot`, `com.miui.gallery`, `com.miui.guardprovider`.
- 2.8MB: UI pesada + prefs. Mesmo modelo: um módulo, N features, prefs booleanas por feature, hooks condicionados.

## 10. ReVanced Xposed (io.github.chsbuffer.revancedxposed) — patches Morphe em runtime

- libxposed 101 `staticScope=true`, scope: `com.google.android.youtube`, `com.google.android.apps.youtube.music`, `com.reddit.frontpage`, `com.google.android.apps.photos`, `com.microblink.photomath`, `com.instagram.android`, `com.instagram.barcelona`, `com.strava`, `com.alltrails.alltrails`, `com.twitter.android`.
- Arquitetura: classes `app.morphe.extension.*` (patches portados do ReVanced) + `libdexkit.so` (dexkit nativo) + `assets/piko/classes.dex` (Piko patcher runtime). Strings de UI i18n em `assets/morphe/strings/*.json`.
- **Lição**: a abordagem mais próxima do meu objetivo "preset generalizado": os patches são classes Java que operam sobre o dex em memória via dexkit. No Flex, o equivalente é o DexFind + JsonHooks — a diferença é que o ReVanced aplica **no bytecode carregado** (dexkit) e o Flex aplica via **hook de runtime**. Para o Flex, presets = `{âncoras, método-alvo, ação}` e o DexFind resolve em runtime.

## 11. Tao (vn.kwaiching.tao, "道道道")

- classic xposed, entry `vn.kwaiching.tao.hook.ChingHook`; classes bogus-name `O000O0O0...` (obfuscado por R8). Sem strings de pacote no dex (provavelmente usa `lpparam.packageName` / `findClassIfExists` via strings ofuscadas). Não é de interesse para presets.

## 12. Padrões transversais dos módulos LSPosed

| Padrão | Quem usa | Valor para o Flex |
|---|---|---|
| Hookar `Activity.onCreate/onResume`, `View.onScrollChanged`, `View.setLayoutParams`, `ViewGroup.measureChildWithMargins` | WhatsAppGlass, InstaGlass | UI glass não precisa de âncora do app; dá p/ criar mod `glass` genérico p/ qualquer app |
| Identificar view por `resources.getIdentifier("bottom_nav", ...)` | WhatsAppGlass, InstaGlass | "âncora de resource" = preset de UI |
| `onPackageLoaded/onPackageReady`, `onSystemServerStarting` | Fusion, HyperSpring | entradas por pacote; system server p/ hooks globais |
| Multi-entry por feature (um entry por família) | Aura | separa features; corresponde aos "mods" do Flex |
| Safe-mode por contador em arquivo de prop | HyperSpring | same bootguard idea |
| Detecção de conflito por pacote instalado | HyperSpring | guard antes de instalar hook |
| `staticScope=true` + scope `system` | CorePatch, Fusion | bypass de assinatura exige system_server |
| feats como SharedPreferences booleanas + hook condicionado na leitura | todos | igual ao `Mods.compileAndWrite` |
| Portar mesmo engine trocando resource IDs + scope | WhatsAppGlass ↔ InstaGlass | **base do preset de glass universal** |

### Presets extraídos do RE (candidatos para o catálogo)

1. **glass_navbar** — scope: qualquer app; alvos: `Activity.onCreate/onResume`, `View.onScrollChanged`, `View.setLayoutParams`, `ViewGroup.measureChildWithMargins`; params: `{pkg, nav_ids, radius, tint, blur}`. (WhatsAppGlass/InstaGlass)
2. **signature_bypass_system** — alvos do CorePatch (só se o Flex for pro scope system; hoje não).
3. **premium_flag** — âncoras de "isPremium"/"verified"/"subscription" no dex → `return:1/true` (já existe "Premium" no Flex).
4. **sem_anuncios** — âncoras `ads`/`advert`/`interstitial` → `block`/`return:null`.
5. **statusbar_icons** — só SystemUI/MIUI (fora de apps comuns).
6. **app_specific** — qualquer âncora DEX (WhatsApp lote 1).

## Notas de engine (para o Flex)

- O Flex já tem `glass` action e `find` por recurso? (confirmar em JsonHooks: a action `glass` existe e o hook é por classe/método do app; hookar `android.view.View` exige que o match de classes não dependa de `dexfind` — checar se `findCached` aceita classe literal do framework).
- O que o RE adiciona de técnico: (a) hookar `android.view.ViewGroup.measureChildWithMargins` e `View.setLayoutParams` via classe literal (sem âncora DEX); (b) identificar views por `getResources().getIdentifier(...)`; (c) safe-mode por contador para mods de UI.
