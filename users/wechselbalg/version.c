// Leer mit Absicht: macht nur, dass make bei jedem Build neu uebersetzt und der
// Stempel (WB_BUILD_STAMP/WB_GIT_REV aus rules.mk) frisch ist. Die Zeichenketten
// selbst werden in wechselbalg.c verwendet.
#include "wechselbalg.h"
const char wb_version_string[] = "wb " WB_BUILD_STAMP " " WB_GIT_REV;
