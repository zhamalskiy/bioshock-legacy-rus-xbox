# BioShock: Legacy Edition — русская локализация для Microsoft Store / Xbox App (скрипт установки)

Скрипт для установки готового фанатского русификатора **BioShock: Legacy Edition** в версию игры из Microsoft Store /
приложения Xbox (папка `XboxGames\BioShock- Legacy Edition`).

> **Важно:** сам русификатор (архив с установщиком и файлами локализации) в этом репозитории **не распространяется**.
> Скачайте его из оригинального проекта:
> [otirick/BioShock_Remastered_Legacy_Rus → Releases](https://github.com/otirick/BioShock_Remastered_Legacy_Rus/releases/latest).
> Здесь только скрипты, которые помогают поставить этот русификатор на версию из Microsoft Store / Xbox App.

В основе локализации лежат наработки сообщества:

- **Перевод текста и интерфейса (v1.35):** ZoG Forum Team ([zoneofgames.ru](https://www.zoneofgames.ru/)) —
  LinkOFF, makc_ar, StiGMaT, alexxx744 (на базе официальной локализации 1С);
- **Русская озвучка и видеоролики:** официальный дубляж 1С (2007), адаптация под BioShock Remastered —
  Siberian GRemlin ([Siberian-Studio.RU](https://siberian-studio.ru/));
- **Установщик и адаптация под Legacy Edition (v1.2):**
  [otirick/BioShock_Remastered_Legacy_Rus](https://github.com/otirick/BioShock_Remastered_Legacy_Rus).

## Зачем нужен скрипт

Установщик из оригинального проекта рассчитан на Steam-версию игры: он ищет контент в `ContentBaked\pc`. В версии из
Microsoft Store / Xbox App контент лежит в `Content\ContentBaked\x64`, поэтому установщик её просто не видит.

Скрипт `install_xbox.ps1` (запускается через `install_xbox.cmd`):

1. находит папку контента игры (`…\Content`);
2. создаёт junction-ссылку `ContentBaked\pc → ContentBaked\x64` (это обычная ссылка на папку, место на диске не
   занимает; удалить её можно командой `rmdir "…\Content\ContentBaked\pc"` — файлы при этом не тронутся);
3. запускает штатный установщик `bs1_rus_installer.exe` с правильным путём.

Бэкап оригинальных файлов и откат работают штатно.

## Что нужно

- Windows 10/11;
- BioShock: Legacy Edition, установленная через Microsoft Store / приложение Xbox (папка `XboxGames\BioShock- Legacy Edition`);
- оригинальный архив локализации `BioShock_Remastered_Legacy_Rus_v1.2.zip` — скачайте его со страницы
  [Releases проекта otirick](https://github.com/otirick/BioShock_Remastered_Legacy_Rus/releases/latest);
- права администратора не требуются;
- ~500 МБ свободного места на диске (резервная копия оригиналов + распакованный архив).

## Установка

1. Скачайте архив `BioShock_Remastered_Legacy_Rus_v1.2.zip` со страницы
   [Releases оригинального проекта](https://github.com/otirick/BioShock_Remastered_Legacy_Rus/releases/latest) и распакуйте
   его в любую удобную папку (не в папку игры). Получится папка `BioShock_Remastered_Legacy_Rus` с
   `bs1_rus_installer.exe`, `data\` и `Readme_rus.txt`.
2. Положите в эту же папку (рядом с `bs1_rus_installer.exe`) файлы из этого репозитория: **`install_xbox.cmd`** и
   **`install_xbox.ps1`**. Удобно скачать репозиторий целиком: `Code → Download ZIP`, затем скопировать оба файла.
3. Запустите **`install_xbox.cmd`**.
   - По умолчанию ставятся только **текст, интерфейс и субтитры** (включая новые дневники и газеты Legacy Edition
     и русские субтитры всех 10 эпизодов «Комментариев разработчиков»).
   - Чтобы поставить вместе с **русской озвучкой и русскими дорожками видеороликов**, запустите:
     `install_xbox.cmd -Voice`.
   - Если игра находится в нестандартном месте, путь к папке `Content` можно указать явно:
     `install_xbox.cmd -GameDir "D:\XboxGames\BioShock- Legacy Edition\Content"`.
4. Дождитесь сообщения «Готово».
5. В настройках игры включите субтитры, если они были выключены. Язык в игре оставьте **English** — русский
   текст подставляется в английский слот `int`.

### Ручная установка (то же самое без скрипта)

```bat
mklink /J "D:\XboxGames\BioShock- Legacy Edition\Content\ContentBaked\pc" "D:\XboxGames\BioShock- Legacy Edition\Content\ContentBaked\x64"
bs1_rus_installer.exe --install "D:\XboxGames\BioShock- Legacy Edition\Content" --no-voice
```

Без `--no-voice` дополнительно установится русская озвучка. Вместо CLI можно запустить `bs1_rus_installer.exe`
двойным кликом (GUI) — но тогда в поле «Папка с игрой» нужно указать именно папку `…\BioShock- Legacy Edition\Content`.

## Откат

```bat
install_xbox.cmd -Uninstall
```

Скрипт восстановит оригинальные английские файлы из `Content\Install_Rus_Legacy\Backup` и удалит бэкап.

То же самое доступно в GUI-установщике кнопкой «Удалить (откат)». Если резервная копия не создавалась, проще всего
переустановить игру в приложении Xbox (или выполнить проверку целостности в Steam, если это Steam-версия).

## Что меняется в файлах игры

| Файлы | Что делает |
|---|---|
| `ContentBaked\x64\Localizedint.lbf` | Русский текст, интерфейс, субтитры, новые дневники/газеты Legacy Edition |
| `ContentBaked\x64\FlashMovies\*.swf` (12 файлов) | Русский интерфейс; `fonts.swf` с кириллицей |
| `ContentBaked\x64\FlashMovies\*.swf.gsc` | Удаляются несовместимые кэши (лечение вылета `0xc0000005` при загрузке сохранений) |
| `ContentBaked\x64\FlashMovies\maps.swf`, `mapsPC.swf` | Адаптация размеров шрифтов карты |
| `ContentBaked\x64\BinkMovies\DC_*_INT.srt` | Русские субтитры «Комментариев разработчиков» (10 эпизодов) |
| `ContentBaked\x64\Sounds_Windows\streams_*_audio.fsb` | *Только с `-Voice`*: русская озвучка |
| `ContentBaked\x64\Maps\*_int.bsm` | *Только с `-Voice`*: подстановка русских реплик (патчер поддерживает 18- и 28-байтные заголовки USound Legacy Edition) |
| `ContentBaked\x64\BinkMovies\*.bik` | *Только с `-Voice`*: замена звуковой дорожки роликов на русскую |
| `Content\Install_Rus_Legacy\Backup\` | Резервная копия оригинальных файлов для отката |

## Важно знать

- Обновление игры через Microsoft Store / Xbox App или её переустановка вернут английские файлы — просто запустите
  `install_xbox.cmd` ещё раз.
- Первый и финальный видеоролики без субтитров на всех языках — особенность самой сборки Legacy Edition.
- Скрипт создаёт в папке игры junction `ContentBaked\pc` и папку `Content\Install_Rus_Legacy` (бэкап). Других
  изменений в системе он не делает.
- Работает и со Steam-версией: там `ContentBaked\pc` уже существует, junction не создаётся, установка проходит
  штатным путём.

## Параметры `install_xbox.ps1`

| Параметр | Описание |
|---|---|
| `-GameDir <путь>` | Папка `Content` (или корень игры). Если не указана — игра ищется автоматически (пакет Microsoft Store, `X:\XboxGames\BioShock- Legacy Edition\Content`) |
| `-Voice` | Дополнительно установить русскую озвучку и русские дорожки видеороликов |
| `-Uninstall` | Откат: вернуть оригинальные файлы из резервной копии |
| `-NoBackup` | Не создавать резервную копию (не рекомендуется) |

## Благодарности

- **ZoG Forum Team** (zoneofgames.ru) — LinkOFF, makc_ar, StiGMaT, alexxx744 — перевод текста и интерфейса v1.35.
- **1С** — официальный русский дубляж (2007).
- **Siberian GRemlin** (Siberian-Studio.RU) — адаптация озвучки и видеороликов под BioShock Remastered.
- **otirick** — установщик и адаптация под Legacy Edition v1.2
  ([BioShock_Remastered_Legacy_Rus](https://github.com/otirick/BioShock_Remastered_Legacy_Rus)).

## Лицензия

Скрипты этого репозитория распространяются по лицензии MIT (см. [LICENSE](LICENSE)). Материалы игры и русской
локализации (текст, интерфейс, озвучка, видео) в этот репозиторий не входят и остаются собственностью их
правообладателей: 2K Games, 1С, ZoG Forum Team, Siberian Studio.

Проект неофициальный и не связан с 2K Games, Irrational Games, 1С или Microsoft.
