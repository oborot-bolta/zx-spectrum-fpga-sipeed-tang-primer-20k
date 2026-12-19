[English](README.md) · **Русский**

[Руководство](doc/HOWTO.md) · [Плата](doc/HARDWARE.md) · [UART](doc/COM22.md) · [Релиз](releases/m9-g23/README.md)

# ZX Spectrum 48K на Sipeed Tang Primer 20K

Полноценный клон ZX Spectrum 48K на FPGA GW2A-LV18PG256C8/I7 (Tang Primer 20K
SOM + dock). Видео выводится по HDMI, звук — через I2S ЦАП PT8211-S,
ввод — с USB-клавиатуры: ULPI PHY USB3317 в 6-pin FS/LS serial mode и ядро
`nand2mario/usb_hid_host`. Матрица ZX читается через I/O-порт `$FE`, как на
настоящей машине.

Проект собран в Gowin EDA 1.9.12: синтез и PnR проходят, **0 setup и 0 hold
violations**, битстрим `board/impl/pnr/zx_primer20k.fs`.

## Как пользоваться

### Модели и клавиши

| Клавиша | Действие |
|---|---|
| **F1** | Sinclair ZX Spectrum 128K (меню `128`) |
| **F2** | Pentagon 1024: 1 МБ RAM (64 страницы по 16К через `$DFFD`), меню `PENTAGON` |
| **F3** | ZX Spectrum 48K (модель после включения) |
| **F12** | NMI: вход в esxDOS 0.9.0 (DivMMC); в окне TR-DOS — NMI TR-DOS |
| **C7** (кнопка платы) | дублирует F12 (NMI) |

- F1/F2/F3 переключают модель **на ходу** (машина перезапускается); одно
  нажатие — одна команда, удержание не повторяет переключение. После F1/F2
  дождитесь загрузки esxDOS и проверки памяти: у F1 заголовок `128`, у F2 —
  `PENTAGON`.
- F12 есть только на USB-клавиатуре (в матрице ZX этой клавиши нет).
  В TR-DOS окно `$0000-$3FFF` занято TR-DOS, поэтому F12 обрабатывает
  TR-DOS/NMI.SYS, а не esxDOS; нажимайте F12 в TR-DOS только если готовы
  передать управление коду из RAM (`doc/HOWTO.md`, раздел M1/TR-DOS).

### SD, DivMMC и esxDOS

**Релиз M9 G2.3 для Tang Primer 20K:** [битстрим для SRAM](releases/m9-g23/zx_primer20k.fs)
и [контрольные суммы](releases/m9-g23/README.md). Исходники RTL находятся
в `rtl/`. Готовый `.fs` можно использовать без локальной сборки. Для
пересборки дополнительно нужны Gowin EDA и локальные файлы ROM/esxDOS,
см. [HOWTO](doc/HOWTO.md#usb-fs--хаб-m9).

**Готовый комплект для G2.3:** [скачать `sd-card.zip`](releases/m9-g23/sd-card.zip).
Это установочный набор на основе esxDOS 0.9.0, не копия вашей карты. Внутри
есть `SYS/`, `BIN/`, тесты `SDCHECK.TAP` и `DISK.TRD`, а также General Sound
(`GS105B.ROM`, `.gsload`, `.gsc`, `BELLS.MOD`). Игр, прошивальщиков и образа
FPGA в архиве нет.

1. Сделайте резервную копию существующей карты или возьмите запасную
   FAT16/FAT32. Выключите плату перед извлечением карты.
2. Распакуйте **содержимое** ZIP прямо в корень карты, без внешнего
   каталога: должны получиться `X:\SYS\NMI.SYS`, `X:\SYS\ESXDOS.SYS`,
   `X:\BIN\GSLOAD`, `X:\SDCHECK.TAP` и `X:\GS105B.ROM`. Не смешивайте
   системные файлы разных версий esxDOS. `SYS/NMI.SYS` из ZIP уже штатный:
   G2.3 с `--trd-nmi` добавляет поддержку TRD в RAM, файл заменять не нужно.
3. Безопасно извлеките карту из ПК и вставьте её в выключенную плату.
   Если G2.3 была загружена в SRAM, после включения загрузите её туда
   повторно. Flash для этой проверки не нужен.

**Что проверить:**

| Проверка | Как сделать |
|---|---|
| esxDOS | В BASIC нажмите **F12**: в каталоге должны быть видны файлы из ZIP. |
| TAP | Из корня карты в BASIC выполните `.tapein SDCHECK.TAP`, затем `LOAD ""`. Тест должен вывести `SD TAP OK`. |
| TR-DOS | В 48 BASIC нажмите **F12**, выберите `DISK.TRD` и нажмите Enter. В TR-DOS выполните `CAT`, затем `RUN "TEST"` — ожидается `TR-DOS READ OK`. Если меню только подключило диск и вернуло в BASIC, войдите в TR-DOS через `RANDOMIZE USR 15616`. |
| General Sound | Из корня карты выполните `.gsload`, затем `.gsc BELLS.MOD`. |

SHA-256 архива: `ac493a42088257332cf8159991d4ead18bdf4262322a56a2dad00574d267274e`.
Архив проверен на целостность; новая карта с этим комплектом ещё не проверена
на плате.

#### Запуск с уже подготовленной SD-карты

1. Подготовьте SD-карту FAT16/FAT32: в корне должны лежать системные файлы
   esxDOS 0.9.0 (`SYS/NMI.SYS`, `SYS/ESXDOS.SYS`, каталог `BIN/` и т.д.).
   Карту вставляйте/вынимайте **только при выключенной плате**.
2. Включите плату, дождитесь BASIC. Нажмите **F12** (или кнопку C7) — откроется
   файловый менеджер/командная строка esxDOS (DivMMC). Если DDR3 ещё не
   откалибровалась, дождитесь загрузки (до 1.33 с; иначе будет обычный 48K
   без DivMMC).
3. Из BASIC/esxDOS доступны dot-команды esxDOS: `.ls`, `.cd`, `.gsload`,
   `.gsc` и т.д. Для TR-DOS-образов `.TRD` используйте сборку с `--trd-nmi`:
   F12 → меню esxDOS/TR-DOS, выбор `.TRD`, запуск (подробности и ограничения —
   `doc/HOWTO.md`, разделы «F12 и образы TRD», «DivMMC и SD»).
4. Выход из esxDOS/возврат в BASIC — через меню esxDOS; F12 повторно вызывает
   NMI. Если в меню/esxDOS что-то не читается с SD — проверьте FAT, наличие
   `SYS/NMI.SYS` и что версия esxDOS соответствует прошивке ROM.

### General Sound (GS): `.gsload` и `.gsc`

На SD-карте нужны (готовый набор лежит в `out_review/m3-gs/sd/`, либо
`GS105B.ROM` и `gsload` создаёт сборка `prepare_models.py --gs` в `<build>/sd/`):

- `GS105B.ROM` — BIOS General Sound 1.05b (32 КиБ), в корень карты;
- `/BIN/gsload` — dot-команда загрузки BIOS;
- `/BIN/gsc` — GeneralSound Control v0.2 (Nihirash), плеер/управление
  (в дереве — `out_review/m3-gs/sd/gsc`);
- файлы `.MOD` (4-канальные ProTracker, например `BELLS.MOD`, `CAN_CAN.MOD`) —
  в любой доступный каталог, например в корень.

Порядок запуска:

1. Нажмите **F12**, выйдите в esxDOS (командная строка) или запускайте
   dot-команды из BASIC после старта esxDOS. Перейдите в каталог, где лежит
   `GS105B.ROM` (по умолчанию `.gsload` ищет `GS105B.ROM` в **текущем**
   каталоге; `.gsload IMAGE.ROM` загружает другой файл).
2. Выполните `.gsload`. Успех печатает `GS BIOS 1.05b loaded`; после этого
   процессор GS отпущен из сброса. Ошибки: `GS BIOS load failed`, код в A:
   `3` — файл короче 32 КиБ, `4` — неверная сигнатура (`F3 C3 48 01`),
   `6` — отказ записи/DDR3.
3. Запустите музыку: `.gsc ИМЯ.MOD` (например `.gsc BELLS.MOD`).
   Управление: `.gsc pause`, `.gsc continue`, `.gsc rewind`, `.gsc init`
   (можно первой буквой: `p`, `c`, `r`, `i`). `gsc` должен быть доступен как
   dot-команда (в `/BIN` или в текущем каталоге), а `.MOD` — в текущем каталоге.
4. BIOS GS и образ в DDR3 переживают тёплый сброс/смену модели ZX; после
   **выключения питания** загрузите BIOS снова — до `.gsload` процессор GS
   удерживается в сбросе (чтение `$B7` даёт `$A0`).
5. GS звучит одновременно с AY/beeper через HDMI и I2S. Для панорамы MOD как
   на PC (ProTracker/OpenMPT) можно заранее переставить каналы:
   `python out_review/m3-gs/remap_mod.py` → `out_review/m3-gs/sd-remap/*.MOD`
   (подробнее — `doc/HOWTO.md`, «Стерео и громкость General Sound»).

## Что реализовано

- **CPU**: TV80 (T80) на 3.5025 МГц, IM1/IM2, NMI, INT через ULA.
- **Память**: 48K ОЗУ + 16K ПЗУ в BSRAM, карта 48K, порт `$7FFD` (включая
  readback и shadow-страницу `R[pgx]`).
- **ULA**: счётчики hc/vc, `off_b`, прерывание 50 Гц, contention, бордюр,
  `ear`/`mic`.
- **Видео**: 640×480@60 (CEA, 800×525, 25.2 МГц), bitmap-direct рендер
  (без шрифтовой ПЗУ), экран ZX 2× (512×384) с настоящим бордюром,
  собственный HDMI-TX (TMDS + data islands) напрямую из videодомена
  (без фреймбуфера/DDR3).
- **Звук**: AY-3-8912 (`$FFFD`/`$BFFD`, такт 1.75125 МГц) + beeper +
  Covox + SAA1099 (`$FF`/`$1FF`, 6 голосов, стерео; включается `OUT 239,1`)
  -> микшер/DC-blocker -> I2S PT8211 и HDMI (48 кГц PCM, 2 канала, ASP/ACR
  в data islands).
- **Клавиатура**: USB HID через USB3317 (6-pin FS/LS serial mode). По
  умолчанию (`FS_USB=0`) работает проверенный LS-путь `nand2mario/usb_hid_host`;
  новый FS-путь M9 (`FS_USB=1`, сборка `--fs-usb`: `ser_fs_link` + `usb_sie` +
  `usb_host_hub` на 60 МГц) поднимает root-хаб, питает/сбрасывает порты и
  перечисляет одну boot-HID-клавиатуру — LS за FS-хабом (через PRE) или
  напрямую FS. Пустой хаб уже проверен на железе (`ok=1`, без `conerr`);
  несколько HID (мышь/геймпад) — в G2.3 с `--fs-usb`.
  `hid_bridge.v` превращает boot-отчёт в маску 8×5, `cdc_mask.v` переносит её
  в домен 25.2 МГц toggle-handshake, `zx_top.v` сливает с матрицей:
  `kbd_col_eff = kbd_col_n & ~hid_col`. Матрица 8×5 выведена на 13 GPIO
  (внешняя ZX-клавиатура), без диодов — для неё возможен ghosting; USB-путь
  маску задаёт точно.
- **Kempston**: порт `$1F` возвращает `$00`; входы `jsel/joy0/joy1` удалены из
  `zx_top` и заменены `localparam` (JSEL=JOY0=JOY1=0). Причина: Gowin сам
  размещал неограниченные порты на свободных пинах с подтяжкой, `jsel`
  получался 5, оверлей джойстика в `keyboard.v` занулял маску строки `$EF`,
  и ROM обрывал скан (`Spectrum48.asm:763-764`) — клавиатура не работала.
  Падов на плате нет.
- **UART**: только отладочный (`dbg_txd`, M11 → BL702), см. «Телеметрия».

Чего нет: ленты (TAP/TZX). Для нескольких HID за USB-хабом нужна сборка
G2.3 с `--fs-usb`.

### USB-хаб (G2.3)

Клавиатура, мышь и геймпад через один хаб проверены на плате в SRAM.
Образ с `--fs-usb --no-tsfm` сохраняет TurboSound 2×AY и General Sound,
но не включает FM-часть TSFM.

#### USB-хаб: быстрая проверка без игр

1. Загрузите образ G2.3 `out_review/m9-g23-final/board/impl/pnr/zx_primer20k.fs`
   через USB-JTAG **только в SRAM**. Flash и SD не меняйте. Подключите к
   плате USB-хаб, а клавиатуру, мышь и геймпад — к отдельным портам хаба.
2. Откройте BASIC и проверьте, что клавиатура вводит цифры. Выполните
   `PRINT IN 31`: без нажатий должно быть `0`, вправо — `1`, влево — `2`,
   вниз — `4`, вверх — `8`, огонь — `16`. В играх выбирайте **Kempston**.
3. До и после движения мыши прочитайте X (`PRINT IN 64479`) и Y
   (`PRINT IN 65503`). Переподключите только мышь: она должна вернуться,
   а клавиатура и геймпад — остаться рабочими.

В 48 BASIC: **P** → `PRINT`, **Ctrl+Shift** и отпустить → курсор `E`,
**Ctrl+I** → `IN`. Не набирайте `IN` по буквам. Проверенный геймпад —
PS через USB-переходник **Twin USB Joystick**. Полная инструкция:
[USB FS / хаб (M9)](doc/HOWTO.md#usb-fs--хаб-m9).

## Дерево проекта

```
rtl/            zx_top.v, clkgen.v, ula.v, render.v, ula_plus.v, ulp_ports.v,
                zx_mem.v, zx_rom.v,
                divmmc.v, keyboard.v, i2s_pt8211.v, cpu/ (TV80 + sync-адаптер)
rtl/usb/        usb3317_ser.v, hid_bridge.v, cdc_mask.v, uart_tx.v,
                ser_log.v, kbd_probe.v, usb_hid_host/usb_hid_host.v,
                usb_hid_host/usb_hid_host_rom.v
                (старые файлы usb_host.v, ulpi_link.v, usb_sie.v, usb_log.v
                 остались в дереве, но не инстанцируются)
ip/             DVI_TX, rPLL/CLKDIV (.vo для синтеза); DDR3/VFB больше не
                используются (лежат на будущее)
constraints/    zx_primer20k.cst (пины), zx_primer20k.sdc (тайминг)
board/          zx_primer20k.gprj, build.tcl, zx48.hex, esxdos090.hex
sim/            tb_zx_top.v, blackbox.v, zx48.hex, zx48_fast.hex,
                esxdos090.hex, make_fastrom.py
doc/            ARCHITECTURE.md (подробная спецификация), ROADMAP.md,
                карты пинов
ref/            референсные проекты (в сборку не входят)
```

## Сборка (Gowin)

```
cd board
C:\Gowin\Gowin_V1.9.12_x64\IDE\bin\gw_sh.exe build.tcl
```

`build.tcl` открывает проект, ставит top-модуль и `-use_sspi_as_gpio 1`
(вход `rst_n` висит на T10 — это pin конфигурационного SSPI; прошиваемся по
JTAG, поэтому SSPI не нужен).

Результат: `board/impl/pnr/zx_primer20k.fs`.

**Важно:** Gowin и `$readmemh` не переваривают кириллицу в пути. Если проект
лежит в пути с русскими буквами, соберите ASCII-копию:

```
robocopy "C:\Users\ALEX\Documents\Проект по умолчанию\zx-spectrum-fpga" ^
         C:\zxwork\zx-spectrum-fpga /E /XD ref
C:\Gowin\Gowin_V1.9.12_x64\IDE\bin\gw_sh.exe C:/zxwork/build.tcl
```

`$readmemh` в `zx_rom.v` читает `zx48.hex` относительно рабочего каталога,
поэтому запускать надо из каталога `board` (файл там есть).

## Прошивка

```
openFPGALoader -b tangprimer20k -f board/impl/pnr/zx_primer20k.fs
```

Либо Gowin Programmer (JTAG). `-f` пишет во flash; без него — только в SRAM.

## Симуляция (Icarus Verilog)

Из каталога `sim/`:

```
iverilog -g2005 -DFASTROM -o zx_fast.vvp blackbox.v ..\rtl\zx_top.v ..\rtl\clkgen.v ^
  ..\rtl\zx_rom.v ..\rtl\zx_mem.v ..\rtl\ula.v ..\rtl\render.v ^
  ..\rtl\ula_plus.v ..\rtl\ulp_ports.v ..\rtl\saa1099.v ^
  ..\rtl\divmmc.v ..\rtl\trdos_ovl.v ..\rtl\div_ram.v ..\rtl\dbg\stat_log.v ^
  ddr3_mem_model.v ^
  ..\rtl\keyboard.v ..\rtl\ay38910.v ..\rtl\turbosound.v ..\rtl\audio_mix.v ..\rtl\i2s_pt8211.v ^
  ..\rtl\hdmi_packets.v ..\rtl\hdmi_tmds_enc.v ..\rtl\hdmi_tx.v ^
  ..\rtl\usb\usb3317_ser.v ..\rtl\usb\hid_bridge.v ..\rtl\usb\hid_kbd.v ^
  ..\rtl\usb\usb_hid_host\usb_hid_host.v ^
  ..\rtl\usb\usb_hid_host\usb_hid_host_rom.v ..\rtl\usb\cdc_mask.v ^
  ..\rtl\usb\uart_tx.v ..\rtl\usb\ser_log.v ..\rtl\usb\kbd_probe.v ^
  ..\rtl\cpu\tv80n_sync.v ^
  ..\rtl\cpu\tv80\tv80_core.v ..\rtl\cpu\tv80\tv80_mcode.v ^
  ..\rtl\cpu\tv80\tv80_alu.v ..\rtl\cpu\tv80\tv80_reg.v tb_zx_top.v
vvp zx_fast.vvp +frames=52
```

Юнит-тесты (каждый завершается `$fatal` при ошибке, код возврата != 0):

```
iverilog -g2005 -o tb_ay.vvp    tb_ay.v    ..\rtl\ay38910.v
iverilog -g2005 -o tb_audio.vvp tb_audio.v ..\rtl\audio_mix.v
iverilog -g2005 -o hdmi.vvp     tb_hdmi.v  blackbox.v ..\rtl\hdmi_tmds_enc.v ^
  ..\rtl\hdmi_packets.v ..\rtl\hdmi_tx.v
iverilog -g2005 -o align.vvp    tb_hdmi_align.v blackbox.b \
  ..\rtl\hdmi_tmds_enc.v ..\rtl\hdmi_packets.v ..\rtl\hdmi_tx.v
iverilog -g2005 -o aytest.vvp   tb_aytest.v ..\rtl\ay_test.v ^
  ..\rtl\ay38910.v ..\rtl\audio_mix.v
iverilog -g2005 -o audrate.vvp  tb_audio_rate.v ..\rtl\hdmi_packets.v
```

`tb_hdmi` проверяет round-trip TMDS-кодировщика по всем 256 значениям,
таблицы control/TERC4 и guard bands, BCH-ECC всех пакетов (ACR, AIF, AVI,
ASP) и конвейер флагов `mode` в `hdmi_tx`.  `tb_hdmi_align` повторяет
конвейер `render` (rgb/den/синхро на такт позже счётчиков) и сверяет
`mode`, `video_data`, `pkt_cnt`, `D3` и preamble-биты для каждого пикселя
проверяемых строк, включая guard band строки 524 (`ALIGN PASS`).
`tb_aytest` гоняет `ay_test` (тот же генератор, что включает `AY_TEST=1`)
с реальными `ce_7mn`/`ce_ay`: 439.57 Гц и 882.69 Гц, три канала в фазе,
размах микшера 12891 (`AYTEST PASS`).  `tb_audio_rate` подаёт `aud_wr`
ровно 48 кГц и острова по 4 слота на строку: каждый сэмпл уходит в ASP
ровно один раз и по порядку, `writes/pop = 4.000` (`AUDIO-RATE PASS`).

`blackbox.v` — поведенческие заглушки IP (rPLL, CLKDIV, `OSER10` и
`TLVDS_OBUF` для собственного TMDS-передатчика, DVI_TX — для отката; VFB и
DDR3MI остались в файле на будущее), в Gowin-проект его добавлять нельзя.
`OSER10` в стенде только защёлкивает параллельное слово по `PCLK` и сдвигает
его по `FCLK`: фаза `FCLK` не моделируется, поэтому тестбенчи проверяют
параллельные слова, а не последовательный поток.

`-DFASTROM` подставляет `zx48_fast.hex`: настоящая ПЗУ с пропатченной
инструкцией `0002: LD DE,$FFFF -> LD DE,$7FFF`, чтобы тест ОЗУ занимал меньше
кадров вместо ~120. Патч генерируется `python make_fastrom.py`. Для полной
загрузки настоящей ПЗУ собирайте без `-DFASTROM` (используется `zx48.hex`,
нужно ~120 кадров).

Ожидаемый результат быстрого прогона (52 кадра): `RESULT: PASS`, `blk=1228`,
`wht=305972`, `border=7`, `INTA=17`, чёрные пиксели только в строках
`v=416..431` (баннер внизу экрана; тест ловит дубликаты/сдвиг картинки).
Баннер появляется на 35-м кадре, поэтому 40 кадров — в притык.

В стенде ULPI PHY не моделируется (`ulpi_clk` = 0), так что USB-путь
(`usb3317_ser` → `usb_hid_host` → `hid_bridge`) всё время в сбросе, а
HID-маска равна 0: проверяется, что USB-путь не мешает
матрице клавиатуры (все 8 масок KSCAN + нажатие `F`).

PC/SP к концу прогона зависят от момента останова — главное, что выполнение
ушло из теста ОЗУ в BASIC.

## Распиновка

Пины заданы в `constraints/zx_primer20k.cst` (источник — `ref/cam2hdmi_top.cst`
для HDMI/LED и `ref/mlapaj-speccy` для клока/сброса/клавиатуры).

### HDMI (TMDS, LVDS25, bank 0/1)

| Сигнал | Боллы |
|---|---|
| `tmds_clk_p/n` | G16 / H15 |
| `tmds_data_p/n[0]` (blue) | H14 / H16 |
| `tmds_data_p/n[1]` (green) | J15 / K16 |
| `tmds_data_p/n[2]` (red) | K14 / K15 |

### Звук (PT8211-S) и усилитель

| Сигнал | Болл | Примечание |
|---|---|---|
| `i2s_bck` | N15 | BCK, 1.575 МГц |
| `i2s_ws` | P16 | LRCK, ~49.2 кГц |
| `i2s_din` | P15 | DATA |
| `pa_en` | R16 | HP-усилитель, всегда 1 |

Bank 1 общий с HDMI-линией 2, поэтому VCCIO = 2.5 В (PT8211 это принимает).

### Сброс и светодиоды

| Сигнал | Болл | Примечание |
|---|---|---|
| `rst_n` | T10 | кнопка, bank 1.8 В, pull-up |
| `user_led[0]` | L16 | питание (всегда 1) |
| `user_led[1]` | L14 | heartbeat ~0.75 Гц |
| `user_led[2]` | N14 | `tmds_lock` |
| `user_led[3]` | N16 | `rst_n_sync` |

### Клавиатура (13 проводов + GND)

Выходы строк (active low, bank 1.8 В) и входы столбцов (active low,
внутренний pull-up):

| | bit 0 | bit 1 | bit 2 | bit 3 | bit 4 | bit 5 | bit 6 | bit 7 |
|---|---|---|---|---|---|---|---|---|
| `kbd_row_n` | C12 | B13 | A15 | B14 | A14 | B12 | A11 | B11 |
| `kbd_col_n` | P6 | T6 | T7 | R8 | T8 | — | — | — |

Матрица (строка 0 = CAPS, столбцы 0..4 = D0..D4):

```
r0 CAPS Z    X    C    V      r4 0    9    8    7    6
r1 A    S    D    F    G      r5 P    O    I    U    Y
r2 Q    W    E    R    T      r6 ENTER L   K    J    H
r3 1    2    3    4    5      r7 SPACE SYM M    N    B
```

Диодов нет: некоторые комбинации из 2+ клавиш могут «звенеть» (ghosting) —
то же ограничение, что у GPIO-клавиатур MiSTer.

### Видеотракт

`render` формирует поток 640×480@60 прямо в домене `video_clk` (25.2 МГц) и
отдаёт его в `DVI_TX_Top` напрямую: без DDR3-фреймбуфера, без калибровки и с
нулевой задержкой кадра. Экран ZX (256×192) выводится с целочисленным 2×
(512×384) по центру; 64 px слева/справа и 48 px сверху/снизу заливаются
цветом бордюра.

Раньше здесь стояли `Video_Frame_Buffer` + `DDR3MI`. При одном и том же vsync
на стороне записи и чтения VFB выводил кадр, который в этот момент ещё
дописывался, поэтому баннер «Sinclair» дублировался посередине экрана и
дрожал. На 640×480 при 25.2 МГц фреймбуфер вообще не нужен.

## Частоты

| Клок | Частота | Откуда |
|---|---|---|
| `clk_27` | 27 МГц | вход платы (H11) |
| `serial_clk` | 126 МГц | rPLL: VCO 504 МГц, IDIV=2, FBDIV=13, ODIV=4 |
| `video_clk` | 25.2 МГц | CLKDIV /5 от `serial_clk` |
| `ce_7mn` | 7.005 МГц | аккумулятор 36435/2^17 от `video_clk` |
| Z80 `clk7` | 3.5025 МГц | защёлкнутый `hc_next[0]`, фазирован с `hc` |

## Ресурсы (GW2A-18C)

| Ресурс | Использовано |
|---|---|
| Logic (LUT/ALU) | 3979 / 20736 (20%) |
| Registers | 1500 / 16173 (10%) |
| CLS | 2578 / 10368 (25%) |
| BSRAM | 33 / 46 (72%) |
| IOLOGIC | 8 / 207 (4%) |
| rPLL | 1 / 4 |
| CLKDIV | 1 / 8 |

BSRAM: 24 SDPB + 8 SDPX9B (48K ОЗУ + 16K ПЗУ) + буфер телеметрии. После
удаления DDR3/VFB освободилось 14 блоков — запас под DivMMC ROM/RAM. Логики
занимато 20%, так что AY-3-8912 и DivMMC по ресурсам проходят.

### Телеметрия отладки

Включена по умолчанию и отдаёт строку в UART BL702 (dock «USB-JTAG&UART»,
115200 8N1, пин `dbg_txd` = M11). Строка начинается с `SER `, длина 95 байт,
всего 33 из 46 блоков BSRAM. Поля: `V` (маска из USB, 40 бит hex),
`F` (чтений `$FE` за окно / число событий), `D`/`P` (слово строки `$FD` и
сырые пины в тот же момент), `X` (было ли чтение `$FE`), `H` (какие полуряды
адресованы с сброса; `H=FF` — ROM обошёл всю матрицу), `Q` (какие пины
колонок были низкими при драйве строки).

Формируют её `rtl/usb/kbd_probe.v` (съём данных) и `rtl/usb/ser_log.v`
(строка + `uart_tx.v`). Для боевой сборки телеметрию можно снять: она нужна
только при отладке ввода.

## Замечания

- ПЗУ — оригинальный 48K ROM (Amstrad, свободно распространяемый). См.
  `ref/rom/ROM_NOTES.md`.
- `zx48_fast.hex` — только для симуляции, в битстрим не попадает.
- Подробная спецификация (карта памяти, тайминги ULA, протокол клавиатуры,
  INTA/IM2, handshake рендера) — `doc/ARCHITECTURE.md`.
