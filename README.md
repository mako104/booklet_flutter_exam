# Booklet — трекер чтения

Мобильное приложение на Flutter: личная библиотека книг, онлайн-каталог, годовые цели чтения и прогресс.
Экзаменационный проект по дисциплине «Разработка приложений для мобильных устройств на Flutter/Dart», тема 9 — «Трекер чтения с каталогом книг, целями и прогрессом».

**Авторы:** команда из 3 человек:
- Жумажи Алия — [@mako104](https://github.com/mako104)
- Нургалиева Улпан — [@ulpanurga](https://github.com/ulpanurga)
- Сауытбай Альбина — [@sylvyns](https://github.com/sylvyns)


**Платформа:** Android (Flutter 3.x, Dart 3.5+).

## Описание

Пользователь регистрируется по email и паролю, ведёт личную библиотеку (название, автор, категория «работа / университет / хобби», количество страниц, заметки), отмечает прогресс чтения по страницам, ищет книги в онлайн-каталоге Open Library и добавляет их в библиотеку, ставит годовые цели «книги» или «страницы» и видит их выполнение. Интерфейс на казахском, русском и английском языках; язык и тема переключаются без перезапуска.

## Стек

| Область | Решение |
|---|---|
| Состояние | `flutter_bloc` (Cubit): `AuthCubit`, `LibraryCubit`, `GoalsCubit`, `CatalogCubit`, `ProfileCubit`, `SettingsCubit`, `NavCubit` |
| Авторизация | Firebase Auth (email + пароль), сессия сохраняется SDK |
| База данных | Cloud Firestore: `users/{uid}`, `users/{uid}/books`, `users/{uid}/goals` |
| HTTP | `dio` + `retrofit` — Open Library Search API (`GET /search.json`), DTO в `models/dto` |
| Push | Firebase Cloud Messaging |
| PDF | `pdfx` (просмотр), `file_picker`, `path_provider` |
| Локальные настройки | `shared_preferences`: язык, тема, сортировка библиотеки |
| Локализация | kk / ru / en, собственный `AppLocalizations`, переключение на лету |

## Реализованные функции

- Регистрация, вход, восстановление пароля, выход; валидация полей; понятные сообщения об ошибках (`core/error_mapper.dart`).
- Навигация `NavigationBar` + `IndexedStack`: **Библиотека, Каталог, Цели, Профиль** — состояние вкладок сохраняется.
- Библиотека: CRUD книг, поиск, фильтры по статусу и категории, «только избранное», сортировка (сохраняется), заметки, обновление прогресса.
- Читалка PDF: к книге можно прикрепить PDF, открыть его в приложении; страница чтения сохраняется как прогресс.
- Бесплатное чтение: для книг в открытом доступе (public domain) в каталоге есть фильтр «Бесплатное чтение» и кнопка «Читать» — книга открывается в приложении через Internet Archive.
- Каталог: поиск в Open Library, состояния _загрузка / пусто / ошибка + «Повторить»_, добавление в библиотеку.
- Цели: годовые цели по книгам или страницам. Цель «книги» учитывает завершённые книги года, цель «страницы» — страницы завершённых книг и уже прочитанные страницы книг со статусом «Читаю».
- Профиль: email и данные, редактирование (никнейм, о себе, любимый жанр), язык, тема, статус уведомлений, выход.
- FCM: запрос разрешения, сохранение токена в Firestore, показ уведомления в foreground (баннер), фоновый обработчик, реакция на нажатие (`data.tab` — открыть нужную вкладку).
- Анимации: плавное появление элементов списков, анимированный прогресс-бар, анимация кнопки «избранное», переходы между экранами.
- Единая тема в фирменных цветах Booklet, светлая и тёмная, свой значок приложения.

## Архитектура

```
lib/
  core/          тема, валидаторы, централизованный mapError
  l10n/          AppLocalizations + словари kk/ru/en
  models/        Book, ReadingGoal, AppUser, CatalogBook, dto/
  services/      auth, preferences, messaging (FCM), api/ (Retrofit + Dio)
  repositories/  Firestore и каталог (абстракции + реализации)
  cubit/         auth, library, goals, catalog, profile, settings, nav
  screens/       auth, library, catalog, goals, profile, home
  widgets/       переиспользуемые виджеты (анимации, состояния, карточка книги)
```

Зависимости: экран → Cubit → репозиторий → сервис/SDK. Все ошибки проходят через `mapError` и показываются локализованным ключом.

## Запуск

1. Установите Flutter SDK 3.24+ и Android Studio (Android SDK).
2. Если папки `android/` ещё нет, создайте её в корне проекта:
   `flutter create . --project-name booklet_exam --org kz.booklet --platforms=android`
   (файлы `lib/`, `pubspec.yaml`, `test/` при этом не затрагиваются).
3. Настройте Android по инструкции [docs/ANDROID_SETUP.md](docs/ANDROID_SETUP.md).
4. Настройте Firebase (ниже).
5. `flutter pub get`
6. `flutter run` или сборка APK: `flutter build apk --release`.
7. Тесты: `flutter test`; анализ: `flutter analyze`.

## Настройка Firebase

Секреты в репозиторий **не публикуются**: `lib/firebase_options.dart` и `android/app/google-services.json` находятся в `.gitignore`.

1. В [Firebase Console](https://console.firebase.google.com) создайте проект и добавьте Android-приложение с пакетом из `android/app/build.gradle.kts` (`applicationId`).
2. Включите **Authentication → Email/Password** и **Firestore Database**; опубликуйте правила из `firestore.rules`.
3. Скачайте `google-services.json` в `android/app/`.
4. Скопируйте `lib/firebase_options.example.dart` в `lib/firebase_options.dart` и подставьте значения проекта (или выполните `flutterfire configure`).
5. Для проверки push: скопируйте FCM-токен из Firestore (`users/{uid}`, поле с токеном) → Firebase Console → Messaging → «Send test message». Для перехода по нажатию добавьте в Custom data ключ `tab` со значением `library`, `catalog`, `goals` или `profile`.

Внешний API (Open Library) бесплатный и ключа не требует.

## Тестирование

Автоматические тесты — папка `test/` (`flutter test`). Ручной тест-план с ожидаемым и фактическим результатом — [docs/TEST_PLAN.md](docs/TEST_PLAN.md).

## Скриншоты

| Библиотека | Каталог | Цели | Профиль | Читалка PDF |
|---|---|---|---|---|
| ![Библиотека](docs/screenshots/library.png) | ![Каталог](docs/screenshots/catalog.png) | ![Цели](docs/screenshots/goals.png) | ![Профиль](docs/screenshots/profile.png) | ![Читалка](docs/screenshots/reader.png) |

## Известные ограничения

- Только Android; iOS не настраивался.
- Бесплатное чтение доступно только для книг в открытом доступе; прогресс онлайн-чтения не синхронизируется со страницами.
- Каталог зависит от доступности Open Library; страницы и обложки у части книг отсутствуют.
- Данные доступны офлайн в пределах кэша Firestore; поиск в каталоге требует интернета.
- Локальных уведомлений на foreground нет: используется баннер внутри приложения.
