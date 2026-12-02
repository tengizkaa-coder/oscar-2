# produkti-alko.website → alcohub-msk.com

Страница автоматического перехода, опубликованная на GitHub Pages
для домена `produkti-alko.website` (и `www.produkti-alko.website`).

## Что делает страница

При открытии `http(s)://produkti-alko.website/` посетитель автоматически
переходит на **https://alcohub-msk.com/**.

Переход реализован двумя клиентскими способами:

1. `<meta http-equiv="refresh" content="0; url=https://alcohub-msk.com/">` —
   работает без JavaScript.
2. `window.location.assign()` в `<script>` — резервный вариант.
3. На странице всегда видна обычная ссылка **«Перейти на сайт»** —
   на случай, если автоматический переход не сработал.

> **Важно:** это **клиентский (HTML/JS) редирект**, а **не серверный 301**.
> GitHub Pages не умеет отдавать серверные 301/302 для произвольного
> внешнего URL. Единственный серверный редирект, доступный на Pages —
> принудительный HTTPS и опция «Redirect» между апексом и `www`
> (в этой схеме не используется).

Основной сайт `alcohub-msk.com` этим репозиторием **не изменяется**.

## Состав репозитория

| Файл         | Назначение                                                     |
|--------------|----------------------------------------------------------------|
| `index.html` | Страница перехода (мета-редирект + JS + видимая ссылка)          |
| `CNAME`      | Пользовательский домен GitHub Pages: `produkti-alko.website`     |
| `.nojekyll`  | Отключает сборку Jekyll, файлы публикуются как есть              |
| `DNS.md`     | Точные A/CNAME-записи для Timeweb (NS не меняются)               |

## GitHub Pages

- Репозиторий: https://github.com/tengizkaa-coder/oscar-2
- Источник: ветка `main`, папка `/ (root)`.
- Custom domain: `produkti-alko.website` (файл `CNAME`).
- Enforce HTTPS: включается после выпуска сертификата Let's Encrypt.

## DNS

Записи для Timeweb — в файле [`DNS.md`](DNS.md). NS-серверы не меняются.

## Проверка

```bash
bash check.sh
```

Скрипт проверяет: A-записи апекса, CNAME для `www`, HTTPS-ответ апекса и `www`,
наличие мета-редиректа и видимой ссылки в опубликованном HTML, доступность
целевого сайта. Итог печатается как `OK / FAIL / WAIT`.

Ручная проверка:

```bash
curl -sI https://produkti-alko.website/ | head -5
curl -sI https://www.produkti-alko.website/ | head -5
curl -s https://produkti-alko.website/ | grep -o 'alcohub-msk.com' | head -1
```

## Статус (обновлено 2026-12-02)

| Пункт | Состояние |
|-------|-----------|
| Файлы сайта (`index.html`, `CNAME`, `.nojekyll`) в ветке `main` | ✅ готово |
| DNS в Timeweb: 4×A апекса = `185.199.108–111.153` | ✅ проверено через резолвер 8.8.8.8 |
| DNS в Timeweb: CNAME `www` → `tengizkaa-coder.github.io` | ✅ проверено |
| NS домена | ✅ остались на Timeweb, не менялись |
| Включение GitHub Pages (Settings → Pages → `main` / `/ (root)`) | ⏳ нужно включить вручную: API вернул `403 Resource not accessible by integration` |
| Выпуск сертификата Let's Encrypt для `produkti-alko.website` / `www` | ⏳ начнётся после включения Pages |
| Enforce HTTPS | ⏳ включить после выпуска сертификата |
| Проверка HTTPS и перехода вживую | ⏳ из песочницы недоступна (egress ограничен allowlist-хостами) — запустите `bash check.sh` локально |
