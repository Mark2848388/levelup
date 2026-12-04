# LevelUp 👑

**Геймифицированный трекер тренировок и привычек**

![LevelUp](assets/images/logo.png)

## Возможности

- 🏋️ **15+ видов тренировок** (силовые, бег, плавание, скалолазание, йога, HIIT и др.)
- 🔥 **Стрики** и ежедневные привычки
- ⭐ **XP / Уровни / Ранги** (Бронза → Серебро → Золото → Алмаз → Грандмастер)
- 📊 **Статистика** с графиками (fl_chart)
- 🍎 **Подсчёт калорий** и БЖУ
- 👥 **Друзья** + онлайн-статусы
- 🏆 **Недельный лидерборд**
- ⚔️ **1v1 челленджи** («кто наберёт больше XP»)
- 🎖️ **Достижения**
- 📝 **Заметки** с графиком выполнения
- 🔐 **Авторизация** (email / Google / VK — готово к подключению)
- ☁️ **Supabase** для профиля, прогресса, друзей, челленджей и лидерборда

## Стек

- **Flutter** 3.24+
- **Provider** — state management
- **Supabase Flutter** — backend
- **fl_chart** — графики
- **Google Fonts**
- **GitHub Actions** — автосборка

## Быстрый старт

```bash
cd levelup_app
flutter pub get
flutter run
```

### Демо-режим

По умолчанию приложение работает с **mock-данными**.  
На экране входа нажмите «Продолжить с Google» или «Войти по почте (демо)» — откроется полный интерфейс с пользователем **Марк (Уровень 42, Грандмастер)**.

### Подключение Supabase

1. Создайте проект на [supabase.com](https://supabase.com)
2. Создайте таблицы (см. `supabase/schema.sql`)
3. Передайте ключи:

```bash
flutter run --dart-define=SUPABASE_URL=https://xxx.supabase.co \
            --dart-define=SUPABASE_ANON_KEY=your-anon-key
```

Или измените значения в `lib/services/supabase_service.dart`.

## Структура

```
lib/
├── main.dart
├── theme/app_theme.dart          # тёмная неоновая тема
├── models/                       # User, Workout, Habit, Challenge, Achievement
├── services/supabase_service.dart
├── providers/app_provider.dart   # вся бизнес-логика + mock
├── screens/                      # все экраны из макета
└── widgets/                      # GradientButton, XpBar, StatCard
```

## Иконки приложения

Иконки сгенерированы из `assets/images/logo.png` через `flutter_launcher_icons`.

## GitHub Actions

Workflow `.github/workflows/build.yml` собирает APK и Web при пуше в `main`.

## Дизайн

Полностью повторяет приложенные макеты: фиолетово-неоновая палитра, пиксельный логотип с короной, карточки ранга, XP-бар, нижняя навигация с центральной кнопкой «+».
