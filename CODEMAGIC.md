# Сборка iOS через Codemagic (без Mac)

Да, **можно**. Codemagic даёт облачный Mac: вы на Windows, сборка идёт на их сервере.

## Что нужно

1. **Git-репозиторий** (GitHub / GitLab / Bitbucket) с проектом, включая папку `ios/Organaizer/`.
2. Аккаунт на [codemagic.io](https://codemagic.io).
3. **Apple ID** для подписи приложения:
   - на свой iPhone — достаточно бесплатного Apple ID (development);
   - в App Store — нужен Apple Developer Program (**$99/год**).

В корне репозитория уже есть файл **`codemagic.yaml`** — Codemagic подхватит его автоматически.

## Пошагово

### 1. Залить код в Git

```bash
git init
git add .
git commit -m "Organaizer Android + iOS"
git remote add origin https://github.com/ВАШ_ЛОГИН/organaizer.git
git push -u origin main
```

### 2. Подключить репозиторий в Codemagic

1. **Add application** → выберите Git-провайдер.
2. Выберите репозиторий `organaizer`.
3. Codemagic найдёт `codemagic.yaml` — выберите workflow **Organaizer iOS**.

### 3. Подпись (Code signing)

**Team settings → codemagic.yaml settings → Code signing** или в настройках приложения:

- **Automatic** (рекомендуется): подключите Apple ID / App Store Connect API key.
- Укажите bundle id: `com.organaizer.app`.

Без подписи `.ipa` на телефон не поставить.

### 4. Запустить сборку

**Start new build** → workflow **Organaizer iOS** → дождаться зелёной галочки.

### 5. Скачать результат

Вкладка **Artifacts** → файл **`Organaizer.ipa`**.

Установка на iPhone:

- через **TestFlight** (нужен платный аккаунт разработчика), или
- через **Apple Configurator** / **AltStore** / **Sideloadly** (development/ad hoc), или
- Codemagic **App Preview** / QR для тестовых сборок.

## Бесплатный план

На Codemagic есть бесплатные минуты сборки в месяц (лимит смотрите на сайте). Для одного приложения обычно хватает.

## Если сборка падает

| Ошибка | Решение |
|--------|---------|
| Scheme not found | В репозитории должен быть `ios/Organaizer/Organaizer.xcodeproj` и схема `Organaizer` |
| Signing failed | Настройте iOS code signing в Codemagic + bundle `com.organaizer.app` |
| No team | Добавьте Apple Developer / Apple ID в Integrations |

Пересоздать `.xcodeproj` локально (на Mac или скриптом): `ios/Organaizer/generate_project.ps1`

## Android

Codemagic тоже собирает Android — можно добавить второй workflow для `app/` (Gradle), если нужен APK в облаке.
