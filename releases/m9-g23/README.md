[English](README_EN.md) · **Русский** · [README](../../README_RU.md) · [Руководство](../../doc/HOWTO.md) · [Плата](../../doc/HARDWARE.md) · [UART](../../doc/COM22.md)

# M9 G2.3 — образ для Tang Primer 20K

- Исходники: `a7998aa` (`usb: support simultaneous HID devices behind a hub`).
- Устройство: Gowin GW2A-LV18PG256. Gowin EDA 1.9.12.
- Параметры: `--gs --trd-nmi --pack-install --fs-usb --no-tsfm --place 1`.
- Образ: [`zx_primer20k.fs`](zx_primer20k.fs), 7 264 150 байт.
- SHA-256: `3c2f2b5f39ff96192e1869698672991d1c3370973df668383298f48651dd110c`.

Проверены загрузка **в SRAM**, клавиатура, мышь и геймпад через один USB-хаб,
а также переподключение мыши. Flash и SD для теста не менялись.
Порядок проверки: [HOWTO](../../doc/HOWTO.md#usb-fs--хаб-m9).

Для SD: [`sd-card.zip`](sd-card.zip), 168 526 байт.
SHA-256: `ac493a42088257332cf8159991d4ead18bdf4262322a56a2dad00574d267274e`.
Распаковка и тесты TAP, TRD и General Sound — в [русском README проекта](../../README_RU.md#sd-divmmc-и-esxdos).

Для использования готового релиза ничего собирать не нужно. Для повторной
сборки нужен не только RTL: подготовьте Gowin EDA, `pyz80`, локальный
пакет esxDOS и ROM из каталогов `ref/tang9k-speccy` и
`ref/tang20k-speccy` (скрипт `board/prepare_models.py` сверяет контрольные
суммы). Ссылки `ref/*`
сами по себе не скачивают содержимое: `.gitmodules` в репозитории нет.
