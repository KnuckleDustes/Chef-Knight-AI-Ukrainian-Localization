Chef Knight - AI-generated Ukrainian localization
Chef Knight - українська AI-локалізація

============================================================
УКРАЇНСЬКОЮ
============================================================

Це неофіційний український переклад для Chef Knight.

Переклад зроблений за допомогою AI та трохи відредагований вручну.
Тому в назві прямо вказано, що це AI-generated переклад.

У цьому архіві немає файлів гри.
Скрипт бере файл із вашої встановленої копії Chef Knight і створює патч локально.


ШВИДКЕ ВСТАНОВЛЕННЯ

1. Встановіть Chef Knight у Steam.

2. Розпакуйте цей архів у будь-яку папку.

3. Відкрийте папку з розпакованим патчем у Провіднику Windows.

4. Натисніть на шлях угорі вікна Провідника.
   Це поле, де показано шлях до папки.

5. Вставте туди цю команду та натисніть Enter:

powershell -ExecutionPolicy Bypass -File .\patch-chef-knight-ai-ukrainian.ps1 -Install

6. Готово. Скрипт сам створить патч і встановить його в папку гри.

Також можна відкрити PowerShell у папці з патчем вручну
і запустити ту саму команду.

Під час встановлення скрипт створить резервну копію:

Chef Knight_Data\Managed\Unity.Localization.dll.uk-ai-backup


ЯКЩО ГРА ВСТАНОВЛЕНА В ІНШОМУ МІСЦІ

Якщо скрипт не знайшов гру автоматично, вкажіть шлях до гри:

powershell -ExecutionPolicy Bypass -File .\patch-chef-knight-ai-ukrainian.ps1 -Install -GamePath "X:\Steam\steamapps\common\Chef Knight"


ЩО ТАКЕ ПАПКА tools?

Під час запуску скрипт може ненадовго створити папку:

tools

Вона потрібна для завантаження та розпакування Mono.Cecil - невеликого інструмента,
який дозволяє створити патч із вашого локального файлу гри.

Це не файл гри, не мод і не щось небезпечне.
Після завершення роботи скрипт автоматично видаляє папку tools.


РУЧНЕ ВСТАНОВЛЕННЯ БЕЗ АВТОМАТИЧНОЇ ЗАМІНИ

Якщо ви не хочете, щоб скрипт сам замінював файл у папці гри,
запустіть його без -Install:

powershell -ExecutionPolicy Bypass -File .\patch-chef-knight-ai-ukrainian.ps1

Після цього з'явиться папка:

dist\Chef Knight Ukrainian AI Translation Patch

Скопіюйте вміст цієї папки у папку гри з копіюванням із заміною файлів.

Типовий шлях гри:

D:\Steam\steamapps\common\Chef Knight

Або:

C:\Program Files (x86)\Steam\steamapps\common\Chef Knight


ЯК ВИДАЛИТИ ПАТЧ

Найпростіший спосіб:

1. Відкрийте Steam.
2. Натисніть правою кнопкою на Chef Knight.
3. Виберіть Properties.
4. Відкрийте Installed Files.
5. Натисніть Verify integrity of game files.

Steam поверне оригінальний файл гри.


ВІДОМІ ОБМЕЖЕННЯ

- Це AI-generated переклад, тому можуть бути неточності.
- Деякі окремі написи можуть залишитися англійською.
- Патч перевірявся на Steam-версії гри v1.0.1.


============================================================
ENGLISH
============================================================

This is an unofficial Ukrainian translation patch for Chef Knight.

The translation was generated with AI and lightly edited by hand.
The project name says AI-generated because I want to be honest about it.

This archive does not include any game files.
The script uses your own installed copy of Chef Knight and creates the patch locally.


QUICK INSTALLATION

1. Install Chef Knight on Steam.

2. Extract this archive anywhere.

3. Open the extracted patch folder in Windows File Explorer.

4. Click the path/address bar at the top of the File Explorer window.
   This is the field that shows the current folder path.

5. Paste this command there and press Enter:

powershell -ExecutionPolicy Bypass -File .\patch-chef-knight-ai-ukrainian.ps1 -Install

6. Done. The script will create the patch and install it into the game folder.

You can also open PowerShell in the patch folder manually
and run the same command.

During installation, the script creates a backup:

Chef Knight_Data\Managed\Unity.Localization.dll.uk-ai-backup


IF THE GAME IS INSTALLED SOMEWHERE ELSE

If the script cannot find the game automatically, pass the game path:

powershell -ExecutionPolicy Bypass -File .\patch-chef-knight-ai-ukrainian.ps1 -Install -GamePath "X:\Steam\steamapps\common\Chef Knight"


WHAT IS THE tools FOLDER?

During launch, the script may briefly create this folder:

tools

It is used to download and unpack Mono.Cecil, a small tool that lets the script
create the patch from your own local game file.

It is not a game file, not a mod, and not something dangerous.
After finishing, the script automatically deletes the tools folder.


MANUAL INSTALLATION WITHOUT AUTOMATIC REPLACEMENT

If you do not want the script to replace the file in the game folder automatically,
run it without -Install:

powershell -ExecutionPolicy Bypass -File .\patch-chef-knight-ai-ukrainian.ps1

The script will create this folder:

dist\Chef Knight Ukrainian AI Translation Patch

Copy the contents of that folder into the game folder and allow file replacement.

Common game path:

D:\Steam\steamapps\common\Chef Knight

Or:

C:\Program Files (x86)\Steam\steamapps\common\Chef Knight


HOW TO UNINSTALL

The easiest way:

1. Open Steam.
2. Right-click Chef Knight.
3. Choose Properties.
4. Open Installed Files.
5. Click Verify integrity of game files.

Steam will restore the original game file.


KNOWN LIMITATIONS

- This is an AI-generated translation, so some text may be inaccurate.
- Some separate UI text may remain in English.
- Tested with the Steam version of the game v1.0.1.


============================================================
DISCLAIMER
============================================================

This is an unofficial fan project.
It is not affiliated with or endorsed by the developers of Chef Knight,
Valve, Steam, or Unity Technologies.

All original game files and trademarks belong to their owners.
