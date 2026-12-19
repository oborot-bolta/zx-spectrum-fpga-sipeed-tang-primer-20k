[English](HARDWARE_EN.md) · **Русский** · [README](../README_RU.md) · [Руководство](HOWTO.md) · [UART](COM22.md) · [Релиз](../releases/m9-g23/README.md)

# HARDWARE — Sipeed Tang Primer 20K (SOM + Dock) for ZX Spectrum FPGA

*Таблицы пинов составлены 11.12.2026 по `constraints/zx_primer20k.cst`;
уточнения USB ниже сверены с RTL и отчётом G2.3. Для сборки используйте
сами ограничения, а не номера строк в этом справочнике.*

---

## 1. Клоки и сброс

| Сигнал | Пин | IO_TYPE | DRIVE | PULL_MODE | BANK_VCCIO | Назначение |
|---|---|---|---|---|---|---|
| `clk_27` | H11 | LVCMOS25 | 8 | UP | 2.5 | 27 MHz oscillator вход (такт для rPLL и CPU) |
| `rst_n` | T10 | — | — | UP | 1.8 | Кнопка сброса dock (асинхронный, синхронизируется в зел.) |

*Вторая кнопка дока — пин `C7` (`btn_nmi`), объявлена в `.cst`, активна низким уровнем, назначена на NMI DivMMC (M1). Дублируется клавишей F12 на USB-клавиатуре.*

*Источник: `constraints/zx_primer20k.cst` строки 21-25*

---

## 2. HDMI / TMDS

| Сигнал | Пин | IO_TYPE | DRIVE | PULL_MODE | BANK_VCCIO | Назначение |
|---|---|---|---|---|---|---|
| `tmds_clk_p` | G16,H15 | LVCMOS25 | 3.5 | NONE | 2.5 | TMDSclock positive (Bank 1, разделяется с user_led[3] и HDMI lane 2) |
| `tmds_data_p[0]` | H14,H16 | LVCMOS25 | 3.5 | NONE | 2.5 | TMDS data 0 positive |
| `tmds_data_p[1]` | J15,K16 | LVCMOS25 | 3.5 | NONE | 2.5 | TMDS data 1 positive |
| `tmds_data_p[2]` | K14,K15 | LVCMOS25 | 3.5 | NONE | 2.5 | TMDS data 2 positive (red lane) |

*Примечание: `_n` пары не имеют отдельных LOC — они driven от `_p` через TLVDS_OBUF (см. комментарии файла).`

*Источник: `constraints/zx_primer20k.cst` строки 39-48*

---

## 3. I2S + PA enable

| Сигнал | Пин | IO_TYPE | DRIVE | PULL_MODE | BANK_VCCIO | Назначение |
|---|---|---|---|---|---|---|
| `i2s_bck` | N15 | LVCMOS25 | 8 | NONE | 2.5 | I2S бак (букв. BCLK) |
| `i2s_ws` | P16 | LVCMOS25 | 8 | NONE | 2.5 | I2S слово (WS/LRCLK) |
| `i2s_din` | P15 | LVCMOS25 | 8 | NONE | 2.5 | I2S данные вход (от FPGA к PT8211) |
| `pa_en` | R16 | LVCMOS25 | 8 | NONE | 2.5 | Enable мощного усилителя (LPA4809), always on |

*Bank 1 общая с HDMI lane 2 (K14/K15) -> LVCMOS25 (2.5 V). PT8211 VIH соблюден.`

*Источник: `constraints/zx_primer20k.cst` строки 50-60*

---

## 4. Клавиатурная матрица (ZX 48K)

| Сигнал | Пин | IO_TYPE | DRIVE | PULL_MODE | BANK_VCCIO | Назначение |
|---|---|---|---|---|---|---|
| `kbd_row_n[7]` | B11 | LVCMOS18 | 8 | UP | 1.8 | Строка 7 (active low, driven) |
| `kbd_row_n[6]` | A11 | LVCMOS18 | 8 | UP | 1.8 | Строка 6 |
| `kbd_row_n[5]` | B12 | LVCMOS18 | 8 | UP | 1.8 | Строка 5 |
| `kbd_row_n[4]` | A14 | LVCMOS18 | 8 | UP | 1.8 | Строка 4 |
| `kbd_row_n[3]` | B14 | LVCMOS18 | 8 | UP | 1.8 | Строка 3 |
| `kbd_row_n[2]` | A15 | LVCMOS18 | 8 | UP | 1.8 | Строка 2 |
| `kbd_row_n[1]` | B13 | LVCMOS18 | 8 | UP | 1.8 | Строка 1 |
| `kbd_row_n[0]` | C12 | LVCMOS18 | 8 | UP | 1.8 | Строка 0 |
| `kbd_col_n[4]` | T8 | LVCMOS18 | — | UP | 1.8 | Колонка 4 (active low, sense, internal PULLUP) |
| `kbd_col_n[3]` | R8 | LVCMOS18 | — | UP | 1.8 | Колонка 3 |
| `kbd_col_n[2]` | T7 | LVCMOS18 | — | UP | 1.8 | Колонка 2 |
| `kbd_col_n[1]` | T6 | LVCMOS18 | — | UP | 1.8 | Колонка 1 |
| `kbd_col_n[0]` | P6 | LVCMOS18 | — | UP | 1.8 | Колонка 0 |

*Order follows mlapaj: rows 7→0 left-to-right, cols 4→0 left-to-right. No diodes — FPGA drives half-rows low, columns sensed with internal PULLUP.*

*Источник: `constraints/zx_primer20k.cst` строки 62-95*

---

## 5. USB host (дock ULPI PHY — USB3317)

| Сигнал | Пин | IO_TYPE | DRIVE | PULL_MODE | BANK_VCCIO | Назначение |
|---|---|---|---|---|---|---|
| `ulpi_data[0]` | G11 | LVCMOS25 | 8 | DOWN | 2.5 | Данные бита 0 |
| `ulpi_data[1]` | H12 | LVCMOS25 | 8 | DOWN | 2.5 | Данные бита 1 |
| `ulpi_data[2]` | J12 | LVCMOS25 | 8 | DOWN | 2.5 | Данные бита 2 |
| `ulpi_data[3]` | H13 | LVCMOS25 | 8 | DOWN | 2.5 | Данные бита 3 |
| `ulpi_data[4]` | T14 | LVCMOS25 | 8 | DOWN | 2.5 | Данные бита 4 |
| `ulpi_data[5]` | R13 | LVCMOS25 | 8 | DOWN | 2.5 | Данные бита 5 |
| `ulpi_data[6]` | P13 | LVCMOS25 | 8 | DOWN | 2.5 | Данные бита 6 |
| `ulpi_data[7]` | R12 | LVCMOS25 | 8 | DOWN | 2.5 | Данные бита 7 |
| `ulpi_clk` | T15 | LVCMOS25 | — | NONE | 2.5 | PHY CLKOUT 60 MHz (output от USB3317) |
| `ulpi_dir` | K12 | LVCMOS25 | 8 | DOWN | 2.5 | Направление данных (DIR) |
| `ulpi_nxt` | K13 | LVCMOS25 | 8 | UP | 2.5 | Next handshake сигнал |
| `ulpi_stp` | K11 | LVCMOS25 | 8 | NONE | 2.5 | Стоп handshake |
| `ulpi_rst_n` | F10 | LVCMOS18 | 8 | UP | 1.8 | RESETB PHY, активен низкий уровень; управляется `phy_rst_n_r` |

Шина PHY использует LVCMOS25 (2,5 В); например, `ulpi_data[0]`
в отчёте G2.3 — `G11/0` (банк 0). RESETB находится в банке 7 (1,8 В):
при запуске RTL удерживает его в нуле и при необходимости повторяет сброс.
Имена `ulpi_*` относятся к физическим выводам: рабочие образы используют
USB3317 в 6-pin serial mode, а не протокол ULPI. G2.3 с `--fs-usb`
поддерживает FS и LS за хабом.

*Источник: `constraints/zx_primer20k.cst` строки 97-136*

---

## 6. Debug UART (BL702)

| Сигнал | Пин | IO_TYPE | DRIVE | PULL_MODE | BANK_VCCIO | Назначение |
|---|---|---|---|---|---|---|
| `dbg_txd` | M11 | LVCMOS25 | 8 | NONE | 2.5 | FPGA TX -> BL702 UART1 RX (115200 8N1) |

*Bank 2 (2.5 V). Используется для отладки, выводит текст на COM-порт dock.*

*Источник: `constraints/zx_primer20k.cst` строки 138-141*

---

## 7. DDR3 — есть, но не используется как фреймбуфер

На SOM Sipeed Tang Primer 20K установлен DDR3 чип: `H5TQ1G63EFR-PBC, 1 Гбит (64M×16) = 128 МБ, x16, 48 выводов FPGA` (см. doc/ARCHITECTURE.md:10). Фреймбуфера нет: renderer пишет прямо в video domain (25.2 MHz). С M1 DDR3 работает как ОЗУ — DivMMC-RAM (0–63), ZX RAM (64–191, `rtl/div_ram.v`), образы `.TRD` (256–415) и окно General Sound (416–511); занято ~3,5 МБ.

*Источник: `doc/ARCHITECTURE.md:10`, `constraints/zx_primer20k.cst`, `rtl/zx_top.v:1832` (инстанс `ddr3_mem`), `rtl/div_ram.v` (карта банков).*

---

## 8. user_led

| Сигнал | Пин | IO_TYPE | DRIVE | PULL_MODE | BANK_VCCIO | Назначение |
|---|---|---|---|---|---|---|
| `user_led[0]` | L16 | LVCMOS25 | 8 | NONE | 2.5 | Бит 0 |
| `user_led[1]` | L14 | LVCMOS25 | 8 | NONE | 2.5 | Бит 1 |
| `user_led[2]` | N14 | LVCMOS25 | 8 | NONE | 2.5 | Бит 2 |
| `user_led[3]` | N16 | LVCMOS25 | 8 | NONE | 2.5 | Бит 3 |

*Старшие биты `{rst_n_sync, tmds_lock, heartbeat, usb_ok/blink-code}`. Bank 1 общая с HDMI.*

*Источник: `constraints/zx_primer20k.cst` строки 28-37*

---

## 9. Что на плате нет / не используется

| Подсистема | Примечание |
|---|---|
| `audio_l[15:0]`, `audio_r[15:0]` | Входы не подключены (tied low by Gowin при bring-up, см. комментарии `zx_primer20k.cst` стр. 14). Beeper управляет I2S/PT8211, а не эти входы. |
| DDR3 | Работает как ОЗУ с M1: DivMMC-RAM, ZX RAM, `.TRD`, окно GS (см. раздел 7). Фреймбуфера нет. |
| Programmer пины (JTAG/SPI) | Не определены в `zx_primer20k.cst` — программатор подключается через внешний разъем (обычно через USB-UART или separate header на SOM). |
| Joystick ports (`jsel/joy0/joy1`) | Убраны: раньше были unplaced top-level inputs, Gowin подтянул jsel к 5, что ломает маску клавиатуры. См. комментарии в файле стр. 15-17. |

---

## 10. TF-слот (реализован, M1)

Пины `N10/R14/M8/N11/D15` объявлены в `constraints/zx_primer20k.cst` (раздел
«DivMMC: TF slot») как `sd_clk/sd_mosi/sd_miso/sd_cs` и `D15` (card detect,
не используется).

Сверено с официальной таблицей пинов дока
(`terenceang/tang-primer-20k-starter`, `docs/pinout.md`, собран из схем Sipeed,
раздел «microSD (J2, SDIO, 10 k pull-ups, 33R series)»):

| Сигнал | Бол | Банк | Питание банка |
|---|---|---|---|
| `SDIO_CLK` | `N10` | 2 | 3.3 В |
| `SDIO_CMD` | `R14` | 2 | 3.3 В |
| `SDIO_D0` (MISO) | `M8` | 3 | 3.3 В |
| `SDIO_D3` / CS | `N11` | 2 | 3.3 В |
| `SDIO_DET` | `D15` | 1 | 3.3 В |

Прежняя запись «пины свободны, не проверены» была неверной дважды: пины заняты
именно слотом, и банки физически 3.3 В. В `.cst` для них объявлены
`LVCMOS25`/`LVCMOS18` — заниженное объявление (Gowin берёт `BankVccio` из `.cst`);
физический размах 3.3 В, перегрузки входа `M8` нет. Подробности —
`doc/DECISIONS.md`, запись 2026-12-11, и `doc/DIVMMC.md` §5.2.

*Примечание: при переносе на другую ревизию board schematic нужно сверять с новым `.cst`, так как назначения пинов могут меняться.*

---

## 11. Важное предупреждение

**Ошибка: пин, выбранный не по `.cst`**

Каждое назначение пина в документации **обязательно** сверяться с `constraints/zx_primer20k.cst`. Если при переносе на другую ревизию платы (или смене SOM) назначения пинов изменятся — документация станет недействительной. Все пины, таблицы и `BANK_VCCIO` взяты именно из этого файла; гарантировать корректность можно только при условии однозначного соответствия сигнала LOC-порту в этом файле.

*Нарушение этого правила приведет к непредсказуемому поведению (LVCMOS25 на Bank 1.8 V, выходы в conflict и т.д.).*

---

## 12. Домены тактирования и сбросы (из `rtl/clkgen.v` + `rtl/zx_top.v`)

| Домен | Частота | Источник | Синхронизаторы / Сброс |
|---|---|---|---|
| `clk_27` | 27 MHz | Осциллятор (H11) | Асинхронный `rst_n` |
| `serial_clk` | 126 MHz | rPLL (VCO 504 MHz, IDIV=2, FBDIV=13, ODIV=4) | `tmds_lock` (lock detect) |
| `video_clk` | 25.2 MHz | CLKDIV /5 от serial_clk | — |
| `ce_7mn` | ~7.005 MHz | Фазаккор на video_clk (17-bit acc, N=36435) | Синхронен video_clk, сброс `!rst_n` |
| `clk7` | 3.5025 MHz | из `rtl/ula.v` (registered `hc_next[0]`) | Синхронизируется через `rst_n_sync` |
| `usb_clk12` | 12 MHz | ULPI CLKOUT /5 (CLKDIV) | 2FF-синхронизация на `rst_n` |
| `hdmi_arst_n` | — | `rst_n & tmds_lock` | Асинхронный assert, 2FF release на `video_clk` (hdmi_rst_s1, hdmi_rst_s2) |
| `rst_n_sync` | — | 2FF на `video_clk` от raw `rst_n` | `rst_s1`, `rst_s2` (двойной триггер) |

*Синхронизаторы (2FF):*
- `rst_n_sync` — сброс CPU/ULA/render/keyboard/I2S (zx_top.v стр. 124-129)
- `hdmi_arst_n` — сброс HDMI_TX (zx_top.v стр. 109-120)
- `ser_act_12` — флаг активности USB HID (zx_top.v стр. 515-518)

*Резетри-цепочки:*
- `rst_n` -> `rst_n_sync` (2FF на video_clk)
- `rst_n` & `tmds_lock` -> `hdmi_rst_n` -> `hdmi_rst_s1/2` (2FF на video_clk, асинхронный assert)
- `ulpi_rst_n` — driven always-on с 27 MHz домена (phy_rst_n_r), пульсируется по 1 ms после конфигурации

*Источник: `rtl/clkgen.v` строки 1-95, `rtl/zx_top.v` строки 89-139, 353-521*

---

## 13. Ссылки на источники

- `constraints/zx_primer20k.cst` — полный список LOC, IO_TYPE, PULL_MODE, BANK_VCCIO
- `rtl/clkgen.v` — генерация clkgen, PLL, CLKDIV, ce_7mn
- `rtl/zx_top.v` — топ-модуль,reset tree, CPU, ULA, keyboard, USB, HDMI, AY, audio mix, LEDs

---

Проверено: пины сверены скриптом с constraints/zx_primer20k.cst (41 IO_LOC), расхождений нет; DDR3 — по doc/ARCHITECTURE.md:10.

## 14. Открытые вопросы / что не подтверждено

- Нет данных о эффективности ULPI-сериального перехода на этой плате (см. doc/USB_ULPI_OPEN.md — пакет не завершил пакет после нескольких регистраций, NXT исчез).
- Точная частота `clk7` (3.5025 MHz) зависит от делителя в ula.v — требуется проверка по симуляции.
- Поведение `audio_l`/`audio_r` входов при отсутствии подключения ( tied low by Gowin ) — не проверялось в симуляции.

---
