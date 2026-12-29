# RE — Módulos KernelSU instalados (Redmi 13C / Android 15 / KernelSU Next 3.3.2)

Fonte: `/tmp/opencode/re_mods/ksu/` (extraído de `/data/adb/modules/`). Data: 2026-12-26.

## 1. AshLooper — bootloop protector (shell, sem binários)

Estrutura: `post-fs-data.sh`, `service.sh`, `monitor.sh`, `utils.sh`, `settings.prop`, `action.sh`.

Técnicas que valem copiar para o bootguard do anon_phone:

| Técnica | Onde | Como funciona |
|---|---|---|
| Soft-reboot detection | `is_soft_reboot()` utils.sh:226 | compara `get_boot_id()` (lê `/proc/sys/kernel/random/boot_id`) com o salvo em `settings.prop`; se mudou mas uptime < limite → soft reboot (crash do system_server), não conta como boot novo. |
| Contador de loops | `save_boot_marker()` utils.sh:212 + `modify_prop()` | grava `loops=N` e boot_id em `settings.prop`; incrementa a cada início de boot. |
| Prop escrita segura | `modify_prop()` utils.sh:249 | escrita atômica em `settings.prop` (tmp + mv), `fix_prop()`/`sanitize_settings()` reparam arquivo corrompido (parcialmente escrito em crash). |
| Timeout de boot | `trigger_crash_reboot()` utils.sh:979 | default 60s esperando `sys.boot_completed`; se não sobe → `trigger_crash_reboot` (não usado em produção sem opt-in). |
| Lock de instância | `lock` em `/dev/ashrexcue_lock` | evita 2 instâncias do monitor. |
| Monitor de estabilidade | `alpha` guarda cadeia de PIDs | watch de `surfaceflinger zygote64 zygote system_server com.android.systemui` (+ `servicemanager vold` se extra_stability); PID mudou = restart event; 1 mudança ok, 3 → reboot; PID ausente 3 checks seguidos → reboot. |
| Whitelist/blacklist de módulos | `list_modules()` + `disable_new_mods()` | lista módulos em `/data/adb/modules`, compara com snapshot (`create_mod_list()`), desabilita módulos novos (cria `disable`) quando threshold estourado. |
| Ações por threshold | `handle_boot_loop()` utils.sh:945 | `mode` = none (disable_new_mods) / partial (lockdown) / full (lockdown nuke: desabilita tudo incl. AshLooper). |
| Descrição viva | `write_description()` utils.sh:396 | atualiza `description=` do module.prop com loops/status. |
| Validação de binários | `check_bins()`/`find_busybox()` | testa `pgrep/pidof` e resolve busybox antes de confiar nos comandos. |
| Remoção de resíduos | `lockdown()` | limpa webroot/nexus_secure, remove scripts de boot. |

Lição: o bootguard do anon_phone (self-disable) já segue a mesma linha; o que falta e vale adicionar é o **boot_id + soft-reboot detection** e **sanitização de prop corrompida**.

## 2. KernelSU-Tuner — tuning + guardas (shell, ~3.6k linhas)

`post-fs-data.sh` cria `config.conf` com schema versionado (`SCHEMA=2`, ~60 chaves) em `/data/adb/ksu_tuner/`, `chmod 600`. Config inclui `SAFEGUARD=1`, `GUARD_MODE=3`, `GUARD_PATTERN=1`, `WATCHDOG=1`, `GUARD_ANSWER=pending`.

Scripts em `bin/`:

- `tuner.sh` (1047 linhas): CLI central — `cfg_get/cfg_set`, log rotacionado (MAXLOG=300), lockfile `.lock`.
- `guard.sh`: loop de proteção de carga/energia — `find_node`, `allow_val`/`block_val` (escreve 1/0 em nós sysfs), `set_charge`, `read_cap`, `read_chg`, `run_loop`. Usa allowlist de nós, evita escrita cega.
- `watchdog.sh`: `start_one/do_run/do_start/do_stop/do_status` — serviço em background via `nohup` de si mesmo (`alive()` por pidfile). Padrão: script se re-invoca e checa pid antes de subir.
- `appwatch.sh`: `fg_pkg()` detecta app em foreground (`dumpsys activity activities` ou `top`), `rule_of()` aplica perfil por pacote, `run_loop` poll. Base do conceito de "perfil por app" (mesma ideia do `service.sh` do anon_phone).
- `presets.sh`: CRUD de presets — `valid_name`, `do_save/do_del/do_list/do_apply`; presets em arquivos texto no CFG_DIR, aplicados via `tuner.sh set`.
- `wipeshield.sh`: guarda contra wipe/limpeza — `suspicious_cmd()` por regex sobre `/proc/<pid>/cmdline` (`rm -rf`, `pm clear`, etc.), `protected_path()`, `kill_proc()`, `scan_proc()`, `scan_files()`, `resolve_pending()`. Política: pergunta (write em arquivo pendente) e mata processo suspeito.
- `autopilot.sh`: liga/desliga perfis por temperatura/bateria/tela (`max_temp/read_temp/read_screen/read_batt/read_lowpower/read_charging/in_window`), `decide()` → `tuner.sh apply <preset>`.
- `backup.sh`: backup/restore de config em conf único.
- `custom.sh`, `kernel.sh`, `display.sh`, `appctl.sh`, `cfg.sh`: aplicação de knobs (governor, IO, VM, zram, lmk, dns, gpu, refresh rate).

Padrões reutilizáveis:
1. **Schema versionado + sanitização** no `post-fs-data.sh` (config criada com todas as chaves default; nunca confia em arquivo existente sem `fix`).
2. **Self-daemon**: `watchdog.sh` se re-executa com `nohup "$0" run &` e pidfile; morto no `uninstall`.
3. **Presets como arquivos**: nome + linhas `chave=valor`; `apply` itera.
4. **Perfil por app foreground** (`appwatch.sh`): mapeia pacote → preset, útil para "mods/presets por app" no Flex.

## 3. encore — gerenciador de performance (binários Rust + webroot)

- `encore/system/bin/{encored,encore_profiler,encore_utility}` (Rust, monitor de CPU/frequência/bateria; `default_cpu_gov` salvo em `/data/adb/.config/encore/`).
- `service.sh`: restaura `module.prop.orig`, limpa logs, grava governor default, cria script de cleanup em `/data/adb/service.d/.encore_cleanup.sh`.
- `binder_resolver.apk` em assets/ — app js engine (WebUI) com `webroot/index.html` + `config.json`.
- `cleanup.sh` + `uninstall.sh`: restauram governor original e removem arquivos.
- Lição: **webroot config.json** é o padrão de UI (mesmo que o anon_phone usa). Cleanup em `service.d` é o lugar certo para desfazer tweaks no boot.

## 4. zygisksu — bridge Zygisk para KernelSU

- `post-fs-data.sh`: se `ZYGISK_ENABLED` já definido, sai. Limpa `/data/adb/neozygisk`, copia `libzygisk.so` p/ `/data/adb/neozygisk/lib64`, `chmod 555` + `chcon u:object_r:system_file:s0`, e lança `bin/zygisk-ptrace64 monitor &` (ptrace-based loader; funciona sem Zygisk embutido).
- `sepolicy.rule`: regras sepolicy para ptrace/memória entre zygote e o loader.
- `service.sh`: espera o boot e injeta nos processo zygote.
- Lição: quando o kernel/KSU Next não tem Zygisk embutido, o `zygisk-ptrace64` faz o inject via ptrace monitor. Relevante se um dia o LSPosed deixar de carregar por falta de Zygisk.

## 5. adaway-kernelsu-helper / systemless-hosts / Milonga

- `adaway-kernelsu-helper`: `boot-completed.sh` aplica o hosts file do AdAway em `/system/etc/hosts` via bind mount (`mount --bind`), `webroot/` para status; `uninstall.sh` restaura.
- `systemless-hosts`: só overay `system/` (hosts) + script de update; simples.
- `Milonga`: só `system/` overlay (sem scripts) — provável app de sistema/bootanim.
- Lição: bind-mount de arquivo em `/system` sem tocar partição (`mount -o bind` + `umount` no cleanup) é a técnica padrão para systemless.

## Padrões transversais (viram presets/ideias para o anon_phone)

1. Detecção de soft reboot por `boot_id` + contador em prop, com escrita atômica (`tmp`+`mv`) e sanitização.
2. Watchdog self-daemon com pidfile e `nohup`.
3. Perfil por app em foreground (`dumpsys`/`top` → preset).
4. Presets = arquivos chave=valor com naming validado.
5. Cleanup registrado em `/data/adb/service.d` para desfazer no boot.
6. Bind-mount systemless com `chcon system_file` + `chmod 555` para libs.
7. Guarda de comandos destrutivos por regex em cmdline (wipeshield) — pode virar um mod/pré-hook? Não: é shell. Mas o conceito (travar `pm clear`/`rm -rf`) pode virar um "Protect" opcional no anon-ksu.
