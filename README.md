# ANON KSU — módulo KernelSU `anon_phone` 7.0

Módulo KernelSU/WebUI da casa: shell agent, tools offline, LLM local (SmolLM2-135M Q4_K_M),
docs brasileiros/OSINT, skins, RE de APK/DEX/ELF/PCAP, catálogos KernelSU/LSPosed, bootguard
(anti-bootloop) e a camada nativa Zygisk (`knative`). É o pacote que acompanha o app
[ANON Flex](https://github.com/OffModzKkkkj/anon-flex) (o módulo Xposed/LSPosed fica no repo do app).

- App + módulo Xposed: https://github.com/OffModzKkkkj/anon-flex
- Site / APK: https://anonflex.surge.sh/
- Mods do app: https://anonflex.surge.sh/mods.json

## Estrutura

- `module.prop`, `action.sh`, `post-fs-data.sh`, `service.sh` — manifesto e scripts do módulo
- `webroot/` — WebUI do módulo (catálogos, RE, diagnóstico, presets)
- `knative/`, `zygisk/` — camada nativa Zygisk (JNI, esconde paths do root por app)
- `anon/`, `re/`, `refs/`, `ios/` — suporte, referências e material do Flex iOS
- `tools/` — **não versionado**: binários aarch64 (nmap, tcpdump, sqlite3, ffuf, httpx, nuclei,
  subfinder, dnsx, katana, gobuster, jq, curl, adb, fastboot) e LLM local; parte do pack da casa.

## Instalar

1. Baixe o zip do módulo (pack completo com `tools/`) e instale pelo KernelSU/APatch.
2. A WebUI abre pelo botão "Abrir" do módulo.

## Licença

Código público para leitura. **Todos os direitos reservados** — ver `LICENSE`. Sem fork, cópia
ou redistribuição sem autorização do autor.
