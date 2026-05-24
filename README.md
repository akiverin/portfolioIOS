# Portfolio iOS

Нативное iOS-приложение портфолио Андрея Киверина на SwiftUI.

## Стек

- SwiftUI
- MVVM + Repository
- Firebase Auth REST API
- Firestore REST API
- AVKit для mp4-превью

## Что реализовано

- Главный экран с авторским hero-блоком, фотографией, опытом и информацией о работе.
- Отдельный каталог проектов с поиском, сортировкой, изображениями, mp4-обложками и деталями.
- Отдельные страницы достижений и грантов с поиском, датами, сортировкой и медиа-карточками.
- Форма обратной связи с отправкой сообщений в Firestore.
- Профиль с раздельными вкладками входа и регистрации через Firebase Auth REST API.
- Административная панель для пользователей с ролью `admin`.
- Настройки светлой, темной и системной темы приложения.
- Единые skeleton-загрузки, пустые состояния и ошибки для клиент-серверных экранов.
- Архитектура MVVM + Repository + REST-клиенты без внешних Swift Package зависимостей.

## Firebase

Для локального запуска нужен файл `portfolio/GoogleService-Info.plist`. Он добавлен в Xcode bundle и читается через `FirebaseConfig`, но не коммитится в репозиторий, потому что содержит конфигурацию Firebase-проекта.

Используемые коллекции Firestore:

- `projects`
- `achievements`
- `grants`
- `messages`
- `users`
- `badges`

## Запуск

Требования:

- Xcode 26.5 или новее
- iOS SDK 26.5
- локальный `portfolio/GoogleService-Info.plist`

1. Откройте `portfolio.xcodeproj` в Xcode.
2. Выберите схему `portfolio`.
3. Запустите приложение на симуляторе или устройстве.

Для проверки сборки из терминала:

```bash
xcodebuild -project portfolio.xcodeproj -scheme portfolio -destination 'generic/platform=iOS' -derivedDataPath DerivedData CODE_SIGNING_ALLOWED=NO build
```
