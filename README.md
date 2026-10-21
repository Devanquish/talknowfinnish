# Talk Now Finnish — native macOS port

Нативный перенос EuroTalk / Talk Now Finnish для Apple Silicon на Swift/AppKit. Wine и эмуляция не используются. Текущая версия: **0.5**, перенос ещё не завершён.

## Что работает

Обучение во всех девяти разделах: Первые слова, Продукты, Цвета, Фразы, Тело, Числа, Время, Покупки, Страны. Всего 275 слов и выражений и 550 оригинальных финских записей. Доступны картинки, русские и финские подписи, оба голоса, повтор и последовательное прослушивание. В Продуктах также работают две игры.

Следующий этап: остальные игры и Quiz. Профили, сохранение прогресса, запись своего голоса, настройки и печать ещё не реализованы. Полное совпадение поведения с оригиналом не подтверждено.

## Содержимое

- `outputs/EuroTalk Native Source/Sources/` — весь код приложения на Swift, включая встроенные проверки.
- `outputs/EuroTalk Native Source/Tools/` — подготовка ресурсов/видео и сборка `.app`.
- `outputs/EuroTalk Native Source/Resources/*.json` — описание экранов, таблицы и каталоги ресурсов.
- `outputs/EuroTalk Source Recovery/Tools/` — Python и Java/Ghidra инструменты восстановления.
- `outputs/EuroTalk Source Recovery/Mac/` — извлечённые SuperTalk-скрипты; неподтверждённые фрагменты отделены.
- `outputs/EuroTalk Source Recovery/Windows/` — формы, таблицы классов/обработчиков и декомпилированный псевдокод. Это **не исходный Pascal-проект** и не готовый к сборке C.
- `outputs/EuroTalk Native Source/STATUS.md` — история реализации, проверки и ограничения.

Исходный ISO, EXE, оригинальные аудио/изображения/видео, готовые приложения, DMG, Ghidra/JDK и виртуальные окружения не включены. Медиа следует брать из своего экземпляра диска; лицензия на сторонние материалы этим репозиторием не предоставляется.

## Сборка

Требуются macOS на Apple Silicon, Xcode Command Line Tools (`swiftc`), Python 3 с Pillow и ffmpeg. Восстановление Windows-ресурсов отдельно использует pefile.

1. Поместите извлечённую папку `data` оригинального диска в `outputs/EuroTalk Data/Disc/data/` относительно корня репозитория. Сохраните структуру папок. Формы и таблицы восстановления уже включены.
2. Выполните из корня репозитория:

```sh
python3 -m venv .venv
.venv/bin/pip install -r requirements.txt
.venv/bin/python 'outputs/EuroTalk Native Source/Tools/prepare.py'
.venv/bin/python 'outputs/EuroTalk Native Source/Tools/prepare_video.py'
zsh 'outputs/EuroTalk Native Source/Tools/build.sh'
```

Результат: `outputs/EuroTalk Native 0.5.app`. Сборка самодостаточна после подготовки ресурсов и подписывается локальной ad-hoc подписью. Нотаризация Apple не выполняется. Для использования уже подготовленных ресурсов можно скопировать локальную папку Resources целиком и запустить только build.sh.

## Проверки

```sh
'outputs/EuroTalk Native 0.5.app/Contents/MacOS/EuroTalk' --self-test "$PWD/work/verification"
'outputs/EuroTalk Native 0.5.app/Contents/MacOS/EuroTalk' --practice-audio-test "$PWD/work/verification/audio.json"
```

Проверяйте `status: passed` в JSON-отчётах: один код завершения процесса не гарантирует успех. Первая проверка охватывает все учебные записи, изображения, маршруты меню и обе игры Food; вторая воспроизводит оба голоса и проверяет автоматический переход во всех восьми добавленных разделах. Полное сравнение с оригинальной программой остаётся отдельной задачей.
