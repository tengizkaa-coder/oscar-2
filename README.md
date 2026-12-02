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
curl -sI https://produkti-alko.website/ | head -5
curl -sI https://www.produkti-alko.website/ | head -5
curl -s https://produkti-alko.website/ | grep -o 'alcohub-msk.com' | head -1
```
