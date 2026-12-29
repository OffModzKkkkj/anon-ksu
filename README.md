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

## Nota de publicação

Na primeira subida deste repositório os arquivos apareceram em base64 (código aleatório): a API de
árvores do GitHub (`git/trees`) espera o campo `content` em **texto puro**, mas o script de publicação
mandou base64 — o GitHub gravou a string base64 literalmente como se fosse o arquivo. Corrigido em
29/12/2026 passando pela API de blobs (`git/blobs`, `encoding: base64`): **todo o conteúdo agora é
texto legível**, nada aqui é criptografado — sendo base64 apenas quando o arquivo binário pede.
