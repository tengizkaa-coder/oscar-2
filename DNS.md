# DNS-записи для Timeweb — produkti-alko.website → GitHub Pages

NS-серверы **не меняем**: домен остаётся на DNS Timeweb
(`ns1.timeweb.ru`, `ns2.timeweb.ru`, `ns3.timeweb.org`, `ns4.timeweb.org`).
Нужно добавить только A- и CNAME-записи в панель Timeweb →
«Домены и поддомены» → `produkti-alko.website` → «DNS-записи»
(или «Управление зоной»).

## 1. Корневой домен (apex) — 4 A-записи

| Тип   | Хост (имя)              | Значение          | TTL  |
|-------|-------------------------|-------------------|------|
| A     | `@` (produkti-alko.website) | `185.199.108.153` | 600  |
| A     | `@` (produkti-alko.website) | `185.199.109.153` | 600  |
| A     | `@` (produkti-alko.website) | `185.199.110.153` | 600  |
| A     | `@` (produkti-alko.website) | `185.199.111.153` | 600  |

Все четыре записи обязательны — GitHub Pages использует их как пул адресов.

## 2. Поддомен www — CNAME

| Тип    | Хост (имя) | Значение                             | TTL  |
|--------|------------|--------------------------------------|------|
| CNAME  | `www`      | `tengizkaa-coder.github.io`          | 600  |

В Timeweb в поле «Значение» для CNAME вписывайте `tengizkaa-coder.github.io`
(без точки в конце; если поле требует FQDN — `tengizkaa-coder.github.io.`).

## 3. Что удалить / проверить перед добавлением

- Удалить старые A/AAAA/CNAME-записи для `@` и `www`, если они указывали
  на другой хостинг (иначе будет конфликт значений).
- AAAA-записи для GitHub Pages **не нужны** — только IPv4 A-записи выше.
- Записи MX / TXT / SPF, если они используются для почты, не трогать.

## 4. После обновления DNS

1. GitHub Pages сам проверит A/CNAME и выпустит сертификат Let's Encrypt
   для `produkti-alko.website` и `www.produkti-alko.website`
   (обычно 5–60 минут после того, как DNS разошёлся; иногда до 24 часов).
2. Когда сертификат выпущен, в репозитории:
   **Settings → Pages → HTTPS → Enforce HTTPS** — включить.
   Это даёт принудительный HTTPS на стороне GitHub (для домена и www),
   а сам переход на alcohub-msk.com выполняется HTML/JS на странице.
3. Опционально: **Settings → Pages → Custom domain → Redirect**
   (`produkti-alko.website` → `www.produkti-alko.website`) — включать только
   если нужен единый хост; в текущей схеме не требуется.

## 5. Фактический статус DNS — проверено 2026-12-02 (публичный резолвер 8.8.8.8)

| Запрос | Результат | Оценка |
|--------|-----------|--------|
| `NS produkti-alko.website` | `ns1.timeweb.ru`, `ns2.timeweb.ru`, `ns3.timeweb.org`, `ns4.timeweb.org` | ✅ NS на Timeweb, не менялись |
| `A produkti-alko.website` | `185.199.108.153`, `185.199.109.153`, `185.199.110.153`, `185.199.111.153` | ✅ все 4 адреса GitHub Pages |
| `CNAME www.produkti-alko.website` | `tengizkaa-coder.github.io.` | ✅ корректно |
| `AAAA produkti-alko.website` | записей нет | ✅ так и должно быть |

**Вывод:** разделы 1–3 этого файла в Timeweb уже выполнены — DNS-записи
добавлять не нужно, можно сразу переходить к разделу 4 (включение Pages
и выпуск сертификата). Записи оставлены здесь как эталон для сверки
и для восстановления, если их кто-то изменит.

## 6. Быстрая проверка (с локальной машины)

```bash
dig +short produkti-alko.website A          # ожидаем 4 адреса 185.199.10x.153
dig +short www.produkti-alko.website CNAME  # ожидаем tengizkaa-coder.github.io.
curl -I https://produkti-alko.website/      # ожидаем 200, сервер GitHub.com
curl -I https://www.produkti-alko.website/  # ожидаем 200, сервер GitHub.com
```

Пока сертификат не выпущен, HTTPS может отвечать ошибкой
`SSL: no alternative certificate subject name matches` — это нормально,
нужно дождаться выпуска.
