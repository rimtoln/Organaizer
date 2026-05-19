# Organaizer для iPhone (iOS 2.6)

Готовое нативное приложение — копия Android-версии: **День**, **Привычки**, **Таймер**, **Деньги**, золотая тема, английский интерфейс.

## Что уже в папке

```
ios/Organaizer/
  Organaizer.xcodeproj    ← открыть в Xcode
  Organaizer/             ← весь код Swift
```

## Сборка на Mac (обязательно)

1. Скопируйте папку `ios/Organaizer` на Mac (или клонируйте репозиторий).
2. Откройте **`Organaizer.xcodeproj`** двойным щелчком.
3. В Xcode: **Organaizer** (слева) → **Signing & Capabilities** → выберите свою **Team** (Apple ID).
4. Подключите iPhone или выберите симулятор **iPhone 15**.
5. **Product → Run** (⌘R).

При первом запуске на телефоне: **Настройки → Основные → VPN и управление устройством** → доверьте разработчику.

## Установка на iPhone без Xcode (TestFlight / App Store)

1. На Mac: **Product → Archive**.
2. **Distribute App** → App Store Connect или Ad Hoc.
3. Для себя проще: **Ad Hoc** или прямо Run с кабелем.

## Иконка приложения

В Xcode: `Assets.xcassets` → **AppIcon** → перетащите PNG **1024×1024**.

## Если проект не открывается

В Terminal на Mac:

```bash
cd путь/к/ios/Organaizer
powershell  # не нужен — используйте:
# Пересоздать проект:
./generate_project.ps1   # на Mac: pwsh generate_project.ps1
# или
python3 generate_project.py
```

Либо: **File → New → iOS App**, затем перетащите папку `Organaizer` со всеми `.swift` файлами.

## Отличия от Android

| | Android | iOS |
|---|---------|-----|
| Данные | Room | SwiftData (отдельная база) |
| Сборка | Windows + Gradle | Только Mac + Xcode |
| Синхронизация | — | Нет между телефонами |

Версия: **2.6** (как Android).

## Windows

Собрать `.ipa` на Windows **нельзя**. Нужен Mac, облачный Mac (MacinCloud, GitHub Actions + macOS runner) или знакомый с Mac.
