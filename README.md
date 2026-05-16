# layero-sample-hugo-src

Hugo SSG fixture с **исходниками** (а не pre-built артефактом, как
[layero-sample-hugo](../layero-sample-hugo)). Тестирует:

1. **Auto-detect** `HugoFramework` по `hugo.toml`.
2. **Skip-install** ветку pipeline (нет `package.json` → npm не вызывается).
3. **Hugo binary** в base image `layero-builder`.
4. **Pretty-URL routing** через `@ssg_dir_fallback` в edge nginx (PR1).

## Layout после `hugo --gc --minify`

```
public/
├── index.html
├── about/
│   └── index.html
├── posts/
│   ├── index.html         # list view
│   └── hello-world/
│       └── index.html
├── sitemap.xml
└── ...
```

## Деплой

GitHub flow (после публикации репо `borisowvalia/layero-sample-hugo-src`):

```bash
# В UI Layero: New Project → выбрать репо → подтвердить framework=hugo
```

CLI flow:

```bash
cd fixtures/sample-spas/layero-sample-hugo-src
layero deploy --type hugo -y
```

## Verify

```bash
./smoke.sh https://<slug>.layero.ru
```

Все позитивные ответы должны содержать `data-page="…"` маркер для соответствующего URL.
