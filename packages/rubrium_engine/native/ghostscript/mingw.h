/* Ghostscript expects Microsoft's compiler on Windows; Rubrium uses llvm-mingw
 * there, and only to run the engine's tests on a development machine. */
#ifndef RUBRIUM_GS_MINGW_H
#define RUBRIUM_GS_MINGW_H
#include <stdio.h>
#include <sys/types.h>
#include <sys/stat.h>
#define stat _stat64
#define fstat _fstat64
FILE *mswin_popen(const char *cmd, const char *mode);
#endif
