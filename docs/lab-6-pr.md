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
- Обновлены русский и английский интерфейсы и README с командами запуска
  обоих таргетов. Для браузера указан фиксированный порт `8080`, чтобы адрес
  приложения и его хранилище не менялись при перезапуске.

### Проверка

Успешно выполнены генерация DTO, `flutter analyze --no-pub`,
`flutter build web --no-pub` и `flutter build windows --no-pub`.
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

Для проверки недоступности API использовалась временная блокировка запросов
к ChEMBL через CSP локального сервера. Код приложения для этого не менялся.
После снятия блокировки проверен возврат к сетевым данным.
Сценарий F12 → Network → Offline → обновление страницы отдельно ещё
не подтверждён. Для Windows подтверждена сборка; ручные сценарии
сохранения настроек, избранного, офлайн-данных и экспорта ещё нужно пройти.

### Запуск

Из корня проекта:

```bash
flutter pub get
flutter gen-l10n
dart run build_runner build
```

Web:

```bash
flutter run -d chrome --web-port 8080
```

Windows:

```bash
flutter run -d windows
```

Для Windows нужны Visual Studio с компонентом «Desktop development with C++»
и поддержка символических ссылок для Flutter-плагинов.

## Скриншоты

### Сохранённые данные при недоступном API

| Список с плашкой | Избранное с названием и заглушкой |
| --- | --- |
| ![Список из кэша](https://raw.githubusercontent.com/Kontorin/molecule-catalog-flutter/feature/lab-6_storage/docs/screenshots/lab6-web-offline.jpg) | ![Избранное без доступа к API](https://raw.githubusercontent.com/Kontorin/molecule-catalog-flutter/feature/lab-6_storage/docs/screenshots/lab6-web-favorites-offline.jpg) |

Без сохранённых данных отображается ошибка с кнопкой «Повторить»:

![Ошибка без кэша](https://raw.githubusercontent.com/Kontorin/molecule-catalog-flutter/feature/lab-6_storage/docs/screenshots/lab6-web-no-cache.jpg)

### Local Storage

**Осталось приложить:** F12 → Application → Local Storage → адрес приложения.
На снимке должны быть видны ключи настроек, страницы и избранного:
`theme_mode`, `locale`, `molecule_page__0_20`, `molecule_favorites`.
Перед снимком изменить тему и язык, загрузить список и добавить молекулу
в избранное. Рекомендуемое имя файла: `lab6-web-storage.png`.

<!-- После добавления снимка заменить абзац выше изображением:
![Local Storage](https://raw.githubusercontent.com/Kontorin/molecule-catalog-flutter/feature/lab-6_storage/docs/screenshots/lab6-web-storage.png)
-->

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

**Осталось приложить:** снимок загрузок браузера или папки «Загрузки»,
где виден скачанный `molecule_favorites.json`.
Рекомендуемое имя снимка: `lab6-web-download.png`.

<!-- После добавления снимка заменить абзац выше изображением:
![Скачанный JSON](https://raw.githubusercontent.com/Kontorin/molecule-catalog-flutter/feature/lab-6_storage/docs/screenshots/lab6-web-download.png)
-->

### Второй таргет — Windows

**Осталось приложить:** приложение Windows со списком или избранным
и сообщение после экспорта с полным путём к `molecule_favorites.json`.
Рекомендуемые имена: `lab6-windows.png`, `lab6-windows-export.png`.

<!-- После добавления снимков заменить абзац выше таблицей:
| Приложение Windows | Экспорт с путём к файлу |
| --- | --- |
| ![Windows](https://raw.githubusercontent.com/Kontorin/molecule-catalog-flutter/feature/lab-6_storage/docs/screenshots/lab6-windows.png) | ![Экспорт Windows](https://raw.githubusercontent.com/Kontorin/molecule-catalog-flutter/feature/lab-6_storage/docs/screenshots/lab6-windows-export.png) |
-->

## Известные проблемы

- Сохраняются страницы каталога и избранное. Кэширование ранее открытых
  деталей — желательный пункт задания — не реализовано.
  Детали и механизмы требуют сети.
- Изображения не сохраняются отдельно. Без доступа к серверу изображений
  используются заглушки, что допускается заданием.
- Для записей ChEMBL без названия используется ID, как в ЛР3.

## Вопросы

Нет.
