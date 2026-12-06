SRC += wechselbalg.c

# Versionsstempel (Taste A_VERS auf _ADJUST, tippt ihn am Host aus). Er entsteht
# bei JEDEM Build neu: Zeit + Git-Stand, "+" hinten = uncommittete Aenderungen.
# version.c wird hier angefasst, damit make es immer neu uebersetzt -- sonst
# bliebe der Stempel im alten Objekt stehen, weil QMK Aenderungen an OPT_DEFS
# nicht als Grund fuer einen Neubau sieht. Keine Leerzeichen im Wert (Quoting).
SRC += version.c
WB_BUILD_STAMP := $(shell date '+%Y-%m-%d-%H%M')
WB_GIT_REV     := $(shell git -C $(USER_PATH) describe --always --abbrev=7 --exclude '*' --dirty=+ 2>/dev/null || echo nogit)
$(shell touch $(USER_PATH)/version.c)
OPT_DEFS += -DWB_BUILD_STAMP=\"$(WB_BUILD_STAMP)\" -DWB_GIT_REV=\"$(WB_GIT_REV)\"
#SRC += features/custom_shift_keys.c

# Die abgeleitete Per-Key-Farbsprache (C8). Ausdruecklich opt-in und nicht an
# RGB_MATRIX_ENABLE gehaengt: GMMK Pro und K3 Pro haben RGB Matrix auch an, und
# die sollen ihre Beleuchtung nicht ungefragt wechseln. Angeschaltet wird sie
# in der Keymap-rules.mk des Boards -- die wird VOR dieser Datei eingelesen
# (build_keyboard.mk Zeile 146 vs. 429), `WB_RGB_LANGUAGE = yes` steht hier
# also schon fest.
ifeq ($(strip $(WB_RGB_LANGUAGE)), yes)
    SRC += rgb_language.c
    OPT_DEFS += -DWB_RGB_LANGUAGE
endif

# Die Status-LED (Liatris-NeoPixel an GP25). Eigener kleiner PIO-Treiber, weil
# QMKs WS2812-Treiber genau eine Kette kennt -- deshalb strikt opt-in und nur
# fuer RP2040-Boards mit einer solchen LED sinnvoll.
ifeq ($(strip $(WB_STATUS_LED)), yes)
    SRC += status_led.c
    OPT_DEFS += -DWB_STATUS_LED
    WB_NEEDS_STATUS_STATE = yes
endif

# Der seitliche Lichtbalken der GMMK Pro als Statusanzeige (umschaltbar gegen
# die Animation, Taste auf _ADJUST). Braucht nur die Zustandslogik, keine
# eigene Hardware -- die 16 LEDs haengen an der normalen RGB-Matrix.
ifeq ($(strip $(WB_SIDEBAR_STATUS)), yes)
    OPT_DEFS += -DWB_SIDEBAR_STATUS
    WB_NEEDS_STATUS_STATE = yes
endif

# Palette und Zustandsabfrage, geteilt von beiden Anzeigen (2026-08-06).
ifeq ($(strip $(WB_NEEDS_STATUS_STATE)), yes)
    SRC += status_state.c
endif

# ENCODER_ENABLE = no
ENCODER_MAP_ENABLE = no
EXTRAKEY_ENABLE = yes
# Mouse Keys wieder an: der Grund fuer die Abschaltung (macOS deaktivierte bei
# angeschlossener Maus das Touchpad) ist per macOS-Einstellung erledigt. Ohne
# das waren im _NAV-Layer die komplette rechte Daumenreihe und drei Tasten in
# Reihe 3 stumm -- ohne Compile-Fehler.
MOUSEKEY_ENABLE = yes
NKRO_ENABLE = yes
CONSOLE_ENABLE = no
COMMAND_ENABLE = no
KEYBOARD_SHARED_EP = no
UNICODE_ENABLE = yes
TAP_DANCE_ENABLE = yes
LAYER_LOCK_ENABLE = yes
CAPS_WORD_ENABLE = yes
LTO_ENABLE = yes
KEY_OVERRIDE_ENABLE = no
SPACE_CADET_ENABLE = no
GRAVE_ESC_ENABLE = no
# MAGIC_ENABLE traegt MAC_TOG/CG_TOGG (Ctrl<->GUI, EEPROM-persistent) und
# NK_TOGG. Beides war ohne es stillschweigend tot.
# Kostet rund 1 KB und sprengt damit die AVR-Boards -- deshalb hier der
# Default "no", den die Boards mit grossem Controller (RP2040/STM32) in ihrer
# eigenen rules.mk auf yes ziehen. Sobald die AVR-Boards auf bessere
# Controller umgezogen sind, kann das hier global auf yes.
# `?=`, weil die Keymap-rules.mk vor dieser Datei eingelesen wird
# (builddefs/build_keyboard.mk: Keymap Zeile 146, Userspace Zeile 429) --
# mit `=` wuerde die Board-Einstellung wieder ueberschrieben.
MAGIC_ENABLE ?= no
STARTUP_NUMLOCK_ON = yes

# ifeq ($(strip $(TAP_DANCE_ENABLE)), yes)
#   SRC += tap_dance.c
# endif

EXTRAFLAGS += -flto
