# CodandoTV — Skill do Projeto

Referência de desenvolvimento do site <https://codandotv.com/>. O site era HTML/CSS/JS vanilla;
agora é um projeto **Dart + Jaspr em modo static**, com conteúdo tipado, i18n aplicada no cliente e
deploy pelo GitHub Actions.

## 1. Stack

- Dart SDK `^3.10.0` (CI em 3.12.2), Jaspr `0.23.5` em modo static.
- `get_it ^9.3.0` para o composition root.
- `jaspr_builder`/`build_runner` geram `lib/main.server.options.dart`.
- `lints`, `analyze` e `test`.
- Eagle Eye roda em `tool/eagle_eye` (pacote isolado, analyzer próprio).
- CSS puro em `web/site.css`, fontes auto-hospedadas em `web/fonts/`.
- **Único JS do site**: `web/locale.js`, que aplica o dicionário EN quando
  `navigator.language !== 'pt-BR'`. Abas, animações e estrelas não usam JS.
- Site de página única: PT-BR pré-renderizado em `/`; o EN é aplicado no cliente. Não existe `/en`
  nem `hreflang`.

## 2. Comandos

```sh
dart pub get
dart run build_runner build --delete-conflicting-outputs  # após mexer em main.server.dart
jaspr serve                                                # http://localhost:8080
jaspr build --sitemap-domain https://codandotv.com
dart format lib test tool/check_i18n.dart
dart analyze
dart test

# Eagle Eye
dart pub get --directory tool/eagle_eye
dart run --packages=tool/eagle_eye/.dart_tool/package_config.json tool/eagle_eye/bin/run.dart

# Depois do build
dart run tool/check_i18n.dart
node --check web/locale.js

# Build offline (mantém as estrelas do JSON)
SITE_SKIP_GITHUB_STARS=1 jaspr build --sitemap-domain https://codandotv.com
```

`jaspr serve` avisa que não existe `main.client.dart`; é esperado.

## 3. Estrutura

```
assets/content/
  pt-br.json                 # default: pré-renderizado
  en.json                    # mesmo shape; embutido como dicionário do client
lib/
  main.server.dart           # DI, Document, JSON-LD, body
  main.server.options.dart   # gerado, não editar
  domain/
    models/site_content.dart # modelos imutáveis de todo o conteúdo
    models/site_catalog.dart # SitePage + SiteCatalog
    models/site_links.dart   # links compartilhados
    site_paths.dart          # canonical e âncoras
    repository.dart          # interface
  data/
    json_site_content_data_source.dart
    github_stars_source.dart
    repository_impl.dart
  di/service_locator.dart
  ui/
    components/              # brand, headings, ícones, SEO, header, footer, i18n
    pages/site_page.dart     # shell: head, skip link, header, main, footer, dictionary
    sections/                # hero, channel, creators, community, initiatives
web/
  site.css                   # design system
  locale.js                  # troca de idioma
  CNAME, robots.txt, favicon.svg
  fonts/                     # woff2 + OFL/ATTRIBUTION
  assets/images, assets/videos
test/
tool/
  check_i18n.dart
  eagle_eye/
.github/workflows/deploy-site.yml
```

## 4. Camadas e regras Eagle Eye

`eagle_eye_config.json`:

- `lib/domain/**` → só pode importar `*/domain/*`.
- `lib/data/*_source.dart` → só pode importar `*/domain/*`.
- Resto de `lib/data/**` → não pode importar `*/ui/*` nem `*/di/*`.
- `lib/ui/**` → não pode importar `*/data/*` nem `*/di/*`.
- `lib/di/**` → não pode importar `*/ui/*`.

Consequências:

- Domain não importa Jaspr, `dart:io`, GetIt nem data.
- Widgets recebem tudo por construtor; só a composition root resolve GetIt.
- Use sempre imports `package:codando_tv_site/...`. `analysis_options.yaml` trata
  `always_use_package_imports` e `avoid_relative_lib_imports` como erro.
- O padrão de `filePattern` não aceita `\`; use `[.]` em vez de `\.` quando precisar de regex.
- `build/**`, `.dart_tool/**` e `tool/eagle_eye/**` ficam fora do analyzer.

## 5. Conteúdo (JSON)

Os dois assets precisam ter **a mesma forma, os mesmos ids e a mesma ordem de listas**. O data
source valida isso e falha o build com o caminho exato do erro.

```json
{
  "isDefault": true,
  "lang": "pt-BR",
  "title": "...",
  "description": "...",
  "ogLocale": "pt_BR",
  "siteTitle": "Codando<TV/>",
  "brandLead": "Codando",
  "brandAccent": "<TV/>",
  "skipLink": "Ir para o conteúdo",
  "navAriaLabel": "Navegação principal",
  "socialAriaLabel": "Redes sociais",
  "homeLabel": "CodandoTV — início",
  "links": {
    "siteUrl": "https://codandotv.com/",
    "email": "codando.tv@gmail.com",
    "youTubeUrl": "...",
    "youTubeHandleUrl": "...",
    "gitHubUrl": "...",
    "mediumUrl": "...",
    "whatsAppUrl": "...",
    "discordUrl": "...",
    "linkedInUrl": "..."
  },
  "nav": [{ "id": "canal", "label": "Conheça o Canal" }],
  "hero": { "badge": "...", "description": "...", "youTubeLabel": "...", "youTubeSubtitle": "..." },
  "channel": {
    "label": "Sobre o canal",
    "headingLead": "Conheça o ",
    "headingAccent": "Canal",
    "paragraphs": ["..."],
    "videoSrc": "assets/videos/conheca_canal.mp4",
    "videoAlt": "..."
  },
  "creators": {
    "label": "...", "headingLead": "Codando", "headingAccent": "Creators", "description": "...",
    "featured": { "name": "...", "nickname": "(Rods)", "role": "...", "image": "assets/images/rodrigo.jpg", "url": "..." },
    "members": [{ "name": "...", "role": "...", "image": "assets/images/junior.jpg", "url": "..." }]
  },
  "mentoring": {
    "label": "...", "headingLead": "...", "headingAccent": "...", "description": "...",
    "invite": "...", "cta": "...", "emailHint": "..."
  },
  "community": {
    "label": "...", "headingLead": "Codando ", "headingAccent": "Comunidade", "description": "...",
    "seeOnGitHub": "...", "librariesLabel": "Projetos open source",
    "stats": [{ "id": "stars", "value": "⭐ 220+", "label": "..." }],
    "libraries": [{
      "id": "craftd", "title": "CraftD", "support": ["Android"],
      "description": "...",
      "media": { "type": "video", "src": "assets/images/libs/CraftD.mp4", "alt": "..." },
      "repos": [{ "name": "CraftD", "stars": 82, "url": "https://github.com/CodandoTV/CraftD" }]
    }],
    "videos": {
      "label": "...", "headingLead": "...", "headingAccent": "...",
      "items": [{ "title": "...", "description": "...", "embedUrl": "https://www.youtube.com/embed/...", "categories": ["..."] }]
    }
  },
  "initiatives": {
    "label": "...", "headingLead": "Outras ", "headingAccent": "Iniciativas", "description": "...",
    "items": [{
      "id": "community", "tag": "...", "name": "...", "description": "...", "quote": "...",
      "media": { "type": "image", "src": "assets/images/comunidade.png", "alt": "..." },
      "actions": [{ "label": "...", "url": "...", "variant": "whatsapp" }]
    }]
  },
  "footer": {
    "cta": "...", "copyright": "...",
    "links": [{ "label": "YouTube", "url": "...", "icon": "youTube" }]
  }
}
```

Enums:

- `community.libraries[].media.type`: `image` | `video`.
- `initiatives[].media.type`: `image` | `spotify` | `youTube`.
- `initiatives[].actions[].variant`: `whatsapp` | `discord` | `medium` | `course`.
- `footer.links[].icon`: `youTube` | `whatsApp` | `linkedIn` | `medium` | `gitHub`.

Regras:

- `links` idêntico nos dois assets; o data source compara campo a campo.
- `id` de nav/stats/libs/initiatives e nomes de creators/embeds de vídeo precisam ser iguais e na
  mesma ordem — os caminhos `data-i18n` usam índices.
- Caminhos locais começam com `assets/`; URLs externas usam `https://`.
- URLs, caminhos de mídia e nomes próprios não são traduzidos; o JSON EN serve para copy e
  atributos.
- `title`/`description` PT são o SEO pré-renderizado; o `locale.js` usa os equivalentes EN no
  cliente.
- O heading do canal é deliberadamente **"Conheça o Canal" / "Meet the Channel"**; mantenha.

## 6. i18n no cliente

- Prefixo do componente → chave no JSON: `SectionHeading(prefix: 'channel')` usa
  `channel.label`, `channel.headingLead`, `channel.headingAccent`, `channel.description`.
- Para qualquer texto traduzível, passe `attributes: i18n('caminho.no.json')`.
- Para atributo: `i18n('...', attribute: 'alt' | 'title' | 'aria-label')`.
- Só elementos-folha recebem `data-i18n`; nunca um elemento com markup filho.
- `SitePageView` embute `assets/content/en.json` em
  `<script type="application/json" id="site-locale-en">` e referencia `locale.js` no fim do body.
- `locale.js` define `document.documentElement.lang`, atualiza `<title>`/meta description e troca
  `textContent`/atributo de cada `[data-i18n]`. Se a chave faltar, mantém o PT e emite
  `console.warn`.
- Não coloque `data-i18n` no total de estrelas nem em `repo.stars`; esses valores vêm do build.
- Sem JavaScript o site PT completo continua funcionando, inclusive as abas CSS.
- `tool/check_i18n.dart` roda depois do build e falha se uma chave não resolver, se o JSON embutido
  não parsear, se houver `id` duplicado ou se ainda houver referência a `assets/js/`.
- Adicionar um texto: adicione a chave nos **dois** JSONs (mesmo que o valor seja igual), aplique
  `i18n(...)` no componente e rode `jaspr build && dart run tool/check_i18n.dart`.

## 7. UI e CSS

Ordem da página: header fixo → hero `#home` → canal `#canal` → creators `#creators` (com o card
`#mentoria`) → divider → comunidade `#comunidade` → iniciativas `#iniciativas` → footer.

- Header: `nav.site-nav`, wordmark e 5 âncoras. Abaixo de 820px os links ficam ocultos (comportamento
  herdado; não há menu mobile).
- Hero: vídeo `fundo1.mp4` com `autoplay muted loop playsinline`, overlay/grid/glow, badge, título,
  descrição, WhatsApp/GitHub, CTA YouTube e scroll hint.
- Canal: 3 parágrafos + vídeo `conheca_canal.mp4` com `controls`/`preload="metadata"`. Não há mais
  autoplay/pause por IntersectionObserver (isso exigia JS).
- Creators: Rodrigo em destaque + grid de 3; imagens locais; sem fallback `onerror` de iniciais.
- Mentoria: card dentro de `#creators`, CTA `mailto:`; o CTA não usa `onclick`.
- Comunidade:
  - Stats; o stat `id: "stars"` é substituído no build por `⭐ <soma>+`.
  - Libs em **radio/label + CSS**: inputs ocultos, labels como abas e painéis `.libs-content.libs-panel`.
    A regra ativa é `#libs-tab-<id>:checked ~ .libs-panels > #libs-panel-<id> { display:grid; }`.
    Há foco visível no label e todas as mídias são lazy.
  - Repos: cards com nome, `★ stars` e link externo.
  - Vídeos: 6 iframes com `title` traduzível e `loading="lazy"`; tags coloridas por classe estável.
- Iniciativas: 4 cards com mídia (imagem/Spotify/YouTube), quote opcional e ações com variantes.
- Footer: wordmark, 5 ícones SVG inline, CTA `mailto:` e copyright.
- Ícones sociais são componentes `svg`/`path` em `lib/ui/components/social_icon.dart`.
- CSS: tokens e breakpoints em `web/site.css`; fontes via `@font-face`; `fade-in`/`delay-N` com
  animação CSS e `prefers-reduced-motion`; classes `.brand-word`/`.brand-tag`,
  `.title-lead`/`.title-accent`.
- Estrutura semântica válida: `<section>`, `<h2>`, `<main id="main">`, `<footer>`, sem `<p>` dentro
  de heading.
- O CSS global `nav` foi trocado por `.site-nav` para não afetar o `<nav>` do footer.

## 8. Estrelas do GitHub

- `GitHubStarsSource` busca `https://api.github.com/orgs/CodandoTV/repos?per_page=100&type=public`
  no build, com `User-Agent` e `Accept: application/vnd.github+json`.
- `SITE_SKIP_GITHUB_STARS=1` pula a chamada.
- Falha, rate limit ou JSON inválido → aviso e `{}`; o site usa os valores do JSON.
- `SiteContentRepositoryImpl.load` aplica `repo.stars` por nome e o total da organização no stat
  `stars`, nos dois locales. O build não falha por causa do GitHub.
- Para atualizar os números manualmente, edite `stars`/`value` nos dois JSONs; o build sobrescreve
  quando a API responde.

## 9. Assets e fontes

- `web/assets/images` e `web/assets/videos` são copiados para o build.
- Fontes auto-hospedadas: `sora-latin.woff2`, `jetbrains-mono-latin.woff2`,
  `plus-jakarta-sans-800-latin.woff2`, `outfit-900-latin.woff2`. Licenças em `OFL.txt` e
  `ATTRIBUTION.txt`. Não reintroduza o `<link>` do Google Fonts.
- `web/favicon.svg` usa a marca `</>` sobre o roxo `#6e35d1`; `_faviconVersion` em `seo_head.dart`
  é cache-buster, incremente ao trocar a arte.
- Imagens/vídeos são mantidos com os bytes originais; otimização/WebP não faz parte da migração.
- `web/CNAME` = `codandotv.com`; `web/robots.txt` aponta para o sitemap.

## 10. SEO e head

- `SeoHead` emite title, description, canonical (`https://codandotv.com/`), favicon, stylesheet,
  preload de Sora/JetBrains Mono e OG/Twitter (sem `og:image`, não há arte de capa).
- `main.server.dart` adiciona JSON-LD `Organization`, `theme-color`, `color-scheme`, `author` e
  `robots`.
- O sitemap é gerado por `jaspr build --sitemap-domain https://codandotv.com`; o workflow normaliza
  a barra final.
- Não há `hreflang` nem rota EN: o SEO indexa PT-BR; o inglês é uma melhoria de UX no cliente.

## 11. Deploy

- Workflow `.github/workflows/deploy-site.yml`: push em `main`, PR (só build) e manual.
- Etapas: `dart pub get` → Jaspr CLI → format → analyze → test → Eagle Eye → `node --check` +
  `node --test` → `jaspr build` → `check_i18n` → normaliza sitemap → grava CNAME → remove
  `packages`/`.dart_tool`/`.build.manifest` → upload → deploy.
- Pages precisa estar em **GitHub Actions**:
  `gh api -X PUT repos/CodandoTV/site-codandotv/pages -f build_type=workflow`.
- Cloudflare: o CNAME aponta para GitHub Pages. A ofuscação de email reescreve os `mailto:` do
  footer e do card de mentoria, então desativar Email Address Obfuscation no painel é etapa
  obrigatória do cutover, não um fallback. Não reintroduza o esquema
  `onclick="window.location...` da versão antiga.
- Depois do deploy, limpe o cache da Cloudflare se o HTML antigo persistir.

## 12. Troubleshooting

- **`jaspr build` falha com "Address already in use"**: há um servidor de build anterior. Feche os
  processos `dartvm`/`dartaotrun` nas portas 5567/8080 e rode de novo.
- **`dart` local não responde**: o shim do asdf/Flutter pode estar sem permissão no cache. Use
  `/Users/gabrielmoro/.asdf/installs/dart/3.12.2/bin/dart` no `PATH`.
- **Build falha com "Missing key/Arrays at ..."**: os dois JSONs saíram de sincronia. Compare
  chaves, tipos e tamanhos de lista; o erro traz o caminho.
- **Texto continua em PT no navegador EN**: rode `dart run tool/check_i18n.dart`, confira se o
  elemento tem `data-i18n` e se `locale.js` foi copiado para `build/jaspr/locale.js`.
- **Aba de libs não troca**: confira os ids `libs-tab-<id>`/`libs-panel-<id>`, a regra
  `:checked ~ .libs-panels` e se o painel não ficou com `display:grid` por engano.
- **Imagem some**: confira o caminho `assets/...`, o prefixo `./` e se o `<img>` é lazy (só carrega
  ao entrar na viewport); rode o QA com scroll.
- **Vídeo do canal não toca sozinho**: comportamento esperado; use os controles.
- **Estrelas desatualizadas**: o build busca a API; se falhou, os valores do JSON foram mantidos.
  Veja o log `[stars]`.
- **Cloudflare quebra JS**: não há mais funções globais; o `locale.js` é uma IIFE externa. Se algo
  estranho aparecer, inspecione scripts injetados pela Cloudflare.
- **Site antigo em produção**: confirme Pages em GitHub Actions e rode o workflow em `main`.

## 13. Checklist de mudanças

- [ ] Copy alterada nos dois JSONs, com o mesmo shape.
- [ ] `data-i18n` aplicado em textos/atributos traduzíveis.
- [ ] `dart format lib test tool/check_i18n.dart`
- [ ] `dart analyze`
- [ ] `dart test`
- [ ] Eagle Eye
- [ ] `jaspr build --sitemap-domain https://codandotv.com`
- [ ] `dart run tool/check_i18n.dart`
- [ ] `node --check web/locale.js`
- [ ] Screenshots PT/EN em desktop e 390px, sem overflow.
- [ ] Testar no-JS e abas CSS.
- [ ] Se alterou `main.server.dart`, rode `build_runner` e commitou o gerado.
