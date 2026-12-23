# Настройка Android-части

После `flutter create` (см. README) внесите правки. Имена файлов — Kotlin DSL (`.kts`).

## 1. Разрешения — `android/app/src/main/AndroidManifest.xml`

Перед тегом `<application>`:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
```

## 2. SDK — `android/app/build.gradle.kts`

```kotlin
android {
    compileSdk = 36
    defaultConfig {
        minSdk = 23
    }
}
```

## 3. Единая версия compileSdk для плагинов — конец `android/build.gradle.kts`

```kotlin
subprojects {
    afterEvaluate {
        extensions.findByType(com.android.build.gradle.LibraryExtension::class.java)?.apply {
            compileSdk = 36
        }
    }
}
```

Если на этом шаге Gradle выдаёт ошибку ссылки на `com.android.build.gradle.LibraryExtension`, этот блок можно пропустить — достаточно обновить плагины (`flutter pub upgrade`).

## 4. Google Services (Firebase)

`android/settings.gradle.kts`, в блок `plugins { ... }`:

```kotlin
id("com.google.gms.google-services") version "4.4.2" apply false
```

`android/app/build.gradle.kts`, в блок `plugins { ... }`:

```kotlin
id("com.google.gms.google-services")
```

Файл `google-services.json` положите в `android/app/` (в Git он не попадает).

## 5. Значок приложения

```
dart run flutter_launcher_icons
```

## 6. Если Gradle падает из-за блокировки файлов (Windows)

Закройте все процессы dart/java, выполните `flutter clean`, добавьте папку проекта в исключения Windows Defender и запускайте сборку один раз.
