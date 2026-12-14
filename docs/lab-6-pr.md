# [ЛР-6] Хранилище и платформа: Каталог молекул

## Что сделано

Каталог молекул ChEMBL дополнен постоянным хранением настроек, офлайн-данными,
избранным, адаптивной раскладкой и экспортом. Ветка `feature/lab-6_storage`
создана от `main` после слияния ЛР3. Основные таргеты — Web и Windows,
использовавшийся в ЛР2.

- Сохранена цепочка API-клиент → датасорс → репозиторий → Cubit → экран.
  Рядом с сетевым датасорсом добавлены `ILocalMoleculeDataSource`
  и `LocalMoleculeDataSource` на `SharedPreferencesAsync`.
  Выбор источника данных выполняет репозиторий.
- Тема и язык сохраняются через `SettingsStorage`, обёртку над
  `SharedPreferencesWithCache`. В `main` вызывается
  `WidgetsFlutterBinding.ensureInitialized()`, затем до `runApp` ожидается
  создание хранилища. Начальное состояние `AppSettingsCubit` содержит
  сохранённые тему и язык. Ключи настроек — константы внутри хранилища.
  При отказе хранилища приложение запускается с настройками по умолчанию;
  неудачная запись настроек сопровождается сообщением о применении только
  для текущего запуска.
- Для локального формата добавлены `StoredMoleculeDto`,
  `StoredMoleculePropertiesDto` и `StoredMoleculePageDto`, генерация
  `fromJson`/`toJson` через `json_serializable` и мапперы в обе стороны.
  Сгенерированные `*.g.dart` включены в изменения.
- Каждая успешная страница сохраняется сразу как JSON-строка под своим ключом.
  Ключ учитывает нормализованный поисковый запрос, смещение и размер страницы.
  Вместе с молекулами сохраняются общее количество и следующее смещение.
  Страницы разных поисков не смешиваются. Несовместимый или повреждённый
  формат трактуется как отсутствие сохранённых данных.
- При `NetworkLoadException` или `TimeoutLoadException` репозиторий читает
  сохранённую страницу. Если её нет, исходная ошибка передаётся на экран
  с кнопкой «Повторить». Ответы 404 и ошибки сервера кэшем не заменяются.
  Успешный пустой результат поиска отличается от отсутствующего кэша.
- Флаг `fromCache` передаётся из репозитория через модель страницы
  и состояние `MoleculeListCubit` до плашки «Показаны сохранённые данные».
  При подгрузке страниц учитывается наличие кэшированных данных в списке.
- Добавлены `IFavoritesRepository`, `FavoritesRepository`, общий
  `FavoritesCubit` в корне приложения, звезда в детали и экран «Избранное».
  Сохраняются все поля модели: ID, название, URL структуры и свойства.
  Названия и свойства доступны без сети, изображения при недоступности
  заменяются существующими заглушками. Снять звезду можно также в избранном.
  При ошибке записи остаётся прежний сохранённый список и выводится сообщение.
  Ошибка записи не скрывает избранное и не блокирует повторную попытку.
- Добавлен адаптивный каркас с условием
  `MediaQuery.sizeOf(context).width >= 840`. В широком окне список остаётся
  слева, выбранная деталь открывается справа; при выборе другой записи
  меняется деталь. В узком окне детали открываются поверх списка,
  «Назад» возвращает к списку. Поиск, данные и позиция прокрутки сохраняются,
  в том числе при смене ширины окна.
- Список, избранное, детали молекул и механизмы находятся внутри одного
  `ShellRoute`. Ключ детали задан по ID молекулы, чтобы смена маршрута
  создавала Cubit для новой записи.
- Избранное экспортируется в читаемый `molecule_favorites.json`.
  Условный импорт выбирает реализацию: `package:web` и скачивание в браузере;
  `path_provider` и `dart:io` на Windows. Результат представлен sealed-классом
  `ExportResult`: `SavedTo`, `Downloaded`, `NotSupported`, `ExportFailed`.
  Каждый исход сопровождается сообщением; при записи на диск показывается путь.
  На Windows каждый экспорт получает уникальное имя с временной меткой,
  предыдущие выгрузки не перезаписываются.
- Добавлен собственный service worker для файлов приложения и локальная загрузка
  CanvasKit. Ожидание регистрации worker ограничено 10 секундами; при
  неудаче загрузка Flutter продолжается. Worker не кэширует ChEMBL API: данные выбирает репозиторий.
  Сетевой клиент учитывает Offline браузера, чтобы HTTP-кэш не скрывал
  отсутствие сети.
- Обновлены русский и английский интерфейсы и README с командами запуска
  обоих таргетов. Для браузера указан фиксированный порт `8080`, чтобы адрес
  приложения и его хранилище не менялись при перезапуске.

### Проверка

Успешно выполнены генерация DTO, `flutter analyze --no-pub`,
`flutter build web --no-pub --no-web-resources-cdn` и `flutter build windows --no-pub`.
Тесты для ЛР6 не добавлялись и не запускались.

В Web вручную проверены:

- сохранение темы и языка после обновления страницы;
- добавление молекулы в избранное, восстановление после обновления,
  снятие звезды без доступа к API и сохранение удаления после обновления;
- сохранённый список с плашкой и избранное с названиями, свойствами
  и заглушками изображений при недоступном API;
- ошибка подключения с «Повторить» в отдельном origin без сохранённых данных;
- узкое окно 400 px и широкое 1280 px, смена выбранной молекулы справа;
- сохранение прокрутки после сценария «широкий список → деталь →
  узкое окно → Назад»;
- скачивание JSON и сообщение на экране. Файл появился в папке
  «Загрузки», его содержимое проверено.

Дополнительно в Chrome выполнен сценарий F12 → Network → Offline →
обновление страницы. Проверка повторена с включённым Disable cache:
приложение загрузилось через собственный service worker, список показал
плашку «Показаны сохранённые данные», избранное — название и свойства
молекулы с заглушкой изображения. Повторное обновление списка также успешно.
Внешние картинки могут отмечаться ошибками в Network; файлы приложения
возвращаются из Cache Storage. HTTP-кэш API для офлайн-плашки не используется.

На Windows проверены запуск, восстановление избранного и тёмной темы после
перезапуска, экспорт JSON и сообщение с фактическим путём к созданному файлу.
Два последовательных экспорта создали разные файлы с временными метками;
содержимое прежних выгрузок осталось неизменным.

### Запуск

Из корня проекта:

```bash
flutter pub get
flutter gen-l10n
dart run build_runner build
```

Web:

```bash
flutter build web --no-web-resources-cdn
python -m http.server 8080 --directory build/web
```

Открыть `http://localhost:8080`, дождаться загрузки списка, затем включить
Offline и обновить страницу. Для этой проверки используется Web-сборка;
отладочный `flutter run` требует доступного отладочного сервера.

Windows:

```bash
flutter run -d windows
```

Для Windows нужны Visual Studio с компонентом «Desktop development with C++»
и поддержка символических ссылок для Flutter-плагинов.

## Скриншоты

### Offline и обновление страницы в Chrome

| Список с плашкой | Избранное с названием и заглушкой |
| --- | --- |
| ![Список из кэша](https://raw.githubusercontent.com/Kontorin/molecule-catalog-flutter/feature/lab-6_storage/docs/screenshots/lab6-web-offline.jpg) | ![Избранное после обновления в Offline](https://raw.githubusercontent.com/Kontorin/molecule-catalog-flutter/feature/lab-6_storage/docs/screenshots/lab6-web-favorites-offline.jpg) |

Без сохранённых данных отображается ошибка с кнопкой «Повторить»:

![Ошибка без кэша](https://raw.githubusercontent.com/Kontorin/molecule-catalog-flutter/feature/lab-6_storage/docs/screenshots/lab6-web-no-cache.jpg)

### Local Storage

![Ключи настроек, кэша и избранного](https://raw.githubusercontent.com/Kontorin/molecule-catalog-flutter/feature/lab-6_storage/docs/screenshots/lab6-web-storage.png)

### Узкое и широкое окно

| Узкий список | Деталь в узком окне |
| --- | --- |
| <img src="https://raw.githubusercontent.com/Kontorin/molecule-catalog-flutter/feature/lab-6_storage/docs/screenshots/lab6-web-narrow.jpg" alt="Список при ширине 400 px" width="260"> | <img src="https://raw.githubusercontent.com/Kontorin/molecule-catalog-flutter/feature/lab-6_storage/docs/screenshots/lab6-web-detail-narrow.jpg" alt="Деталь при ширине 400 px" width="260"> |

Широкое окно: список слева, выбранная деталь справа.

![Две колонки](https://raw.githubusercontent.com/Kontorin/molecule-catalog-flutter/feature/lab-6_storage/docs/screenshots/lab6-web-wide.jpg)

### Избранное после обновления страницы

<img src="https://raw.githubusercontent.com/Kontorin/molecule-catalog-flutter/feature/lab-6_storage/docs/screenshots/lab6-web-favorites.jpg" alt="Избранное после обновления страницы" width="400">

### Экспорт в браузере

Сообщение после нажатия «Экспортировать избранное»:

<img src="https://raw.githubusercontent.com/Kontorin/molecule-catalog-flutter/feature/lab-6_storage/docs/screenshots/lab6-web-export.jpg" alt="Сообщение о скачивании избранного" width="400">

![Скачанный файл избранного](https://raw.githubusercontent.com/Kontorin/molecule-catalog-flutter/feature/lab-6_storage/docs/screenshots/lab6-web-download.png)

### Второй таргет — Windows

| Избранное после перезапуска | Экспорт с путём к файлу |
| --- | --- |
| ![Windows](https://raw.githubusercontent.com/Kontorin/molecule-catalog-flutter/feature/lab-6_storage/docs/screenshots/lab6-windows.png) | ![Экспорт Windows](https://raw.githubusercontent.com/Kontorin/molecule-catalog-flutter/feature/lab-6_storage/docs/screenshots/lab6-windows-export.png) |

## Известные проблемы

- Сохраняются страницы каталога и избранное. Кэширование ранее открытых
  деталей — желательный пункт задания — не реализовано.
  Детали и механизмы требуют сети.
- Изображения не сохраняются отдельно. Без доступа к серверу изображений
  используются заглушки, что допускается заданием.
- Для записей ChEMBL без названия используется ID, как в ЛР3.

## Вопросы

Нет.
