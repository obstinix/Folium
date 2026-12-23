# Ghostscript's PostScript interpreter with the pdfwrite device only. Its
# makefile needs Unix tools and runs programs it has just compiled, so the few
# files it would generate are kept in ghostscript/ and the rest is listed here.
rubrium_fetch(ghostscript "https://github.com/ArtifexSoftware/ghostpdl-downloads/releases/download/gs10081/ghostscript-10.08.1.tar.gz"
  a5e504299d3a605b86d7306d73f8be37a4531a492de2bccc22f4c3ff3b1c6594 ghostscript-10.08.1 GS)
include("${CMAKE_CURRENT_LIST_DIR}/../ghostscript/sources.cmake")
file(WRITE "${CMAKE_BINARY_DIR}/ghostscript.path" "${GS}")

set(GEN "${CMAKE_BINARY_DIR}/ghostscript")
foreach(header arch gconfig iconfig opdfread)
  configure_file("${CMAKE_CURRENT_LIST_DIR}/../ghostscript/${header}.h" "${GEN}/${header}.h" COPYONLY)
endforeach()
file(WRITE "${GEN}/gconfig_.h.in" "/* Everything is set on the command line. */\n")
configure_file("${GEN}/gconfig_.h.in" "${GEN}/gconfig_.h" COPYONLY)
configure_file("${CMAKE_CURRENT_LIST_DIR}/../ghostscript/gconfigd.h" "${GEN}/gconfigd.h" COPYONLY)
configure_file("${GS}/base/gsftopts.h" "${GEN}/gsftopts.h" COPYONLY)
configure_file("${GS}/libpng/scripts/pnglibconf.h.prebuilt" "${GEN}/pnglibconf.h" COPYONLY)

# libjpeg reads its limits from headers beside its sources, and PostScript
# allows more blocks than JPEG files do. Work on copies with the wider limits.
foreach(source IN LISTS GS_JPEG)
  get_filename_component(name "${source}" NAME)
  configure_file("${GS}/${source}" "${GEN}/${name}" COPYONLY)
  list(APPEND GS_JPEG_COPIES "${GEN}/${name}")
endforeach()
file(GLOB jpeg_headers "${GS}/jpeg/j*.h")
list(FILTER jpeg_headers EXCLUDE REGEX "/jmorecfg\\.h$")
foreach(header IN LISTS jpeg_headers)
  get_filename_component(name "${header}" NAME)
  configure_file("${header}" "${GEN}/${name}" COPYONLY)
endforeach()
configure_file("${GS}/jpeg/jpeglib.h" "${GEN}/jpeglib_.h" COPYONLY)
configure_file("${GS}/jpeg/jmorecfg.h" "${GEN}/jmcorig.h" COPYONLY)
configure_file("${GS}/base/gsjmorec.h" "${GEN}/jmorecfg.h" COPYONLY)
file(READ "${GS}/base/stdpre.h" jconfig)
file(READ "${GS}/base/gsjconf.h" gsjconf)
string(APPEND jconfig "\n${gsjconf}")
file(GENERATE OUTPUT "${GEN}/jconfig.h" CONTENT "${jconfig}")

set(GS_DEFINES
  NDEBUG NOCONTRIB BUILD_PDF=1 "GX_COLOR_INDEX_TYPE=unsigned long long"
  HAVE_UNISTD_H=1 HAVE_STDARG_H=1 HAVE_STDINT_H=1 HAVE_INTTYPES_H=1 HAVE_LIMITS_H=1 HAVE_STRING_H=1
  HAVE_DIRENT_H=1 HAVE_NDIR_H=0 HAVE_SYS_DIR_H=0 HAVE_SYS_NDIR_H=0 HAVE_SYS_TIME_H=1 HAVE_SNPRINTF HAVE_RESTRICT=1
  HAVE_STRERROR HAVE_ISNAN HAVE_ISINF
  # gsio.h forbids printf by redefining it, which breaks Android's own headers.
  gsio_INCLUDED
  CHECK_INTERRUPTS GS_DOT_VERSION=10.08.1 "WHICH_CMS=\"lcms2mt\""
  SHARE_FT=0 SHARE_ZLIB=0 SHARE_JPEG=0 SHARE_LCMS=0 SHARE_JPX=0 PDF_INCLUDED ENABLE_BROTLI=1
  "FT_CONFIG_OPTIONS_H=\"gsftopts.h\"" FT_CONFIG_OPTION_SYSTEM_ZLIB
  OPJ_STATIC STANDARD_SLOW_VERSION MUTEX_pthread=0 USE_JPIP USE_OPENJPEG_JP2 OPJ_HAVE_STDINT_H=1 OPJ_HAVE_INTTYPES_H=1
  "JBIG_EXTERNAL_MEMENTO_H=\"../base/memento.h\""
  PNG_ARM_NEON_OPT=0 PNG_INTEL_SSE_OPT=0 PNG_NO_ASSEMBLER_CODE)
if(WIN32)
  list(APPEND GS_DEFINES HAVE_SYS_TIMES_H=0 __WIN32__)
  set(GS_PLATFORM base/gp_mswin.c base/gp_wgetv.c base/gp_wpapr.c base/gp_stdia.c base/gp_utf8.c base/gp_winfs.c
    base/gp_ntfs.c base/gp_win32.c base/gp_nxpsprn.c)
else()
  list(APPEND GS_DEFINES HAVE_SYS_TIMES_H=1 HAVE_MKSTEMP HAVE_FSEEKO HAVE_SETLOCALE HAVE_PREAD_PWRITE=1 HAVE_POPEN_PROTO=1
    OPJ_HAVE_FSEEKO=1 OPJ_HAVE_POSIX_MEMALIGN=1 GS_RECURSIVE_MUTEXATTR=PTHREAD_MUTEX_RECURSIVE)
  if(NOT APPLE)
    list(APPEND GS_DEFINES HAVE_FILE64 HAVE_MKSTEMP64 HAVE_BYTESWAP_H HAVE_BSWAP32 OPJ_HAVE_MALLOC_H=1)
  endif()
  set(GS_PLATFORM ${GS_PLATFORM_UNIX})
endif()

function(gs_part name)
  cmake_parse_arguments(P "" "" "INCLUDES;DEFINES" ${ARGN})
  set(files "")
  foreach(source IN LISTS P_UNPARSED_ARGUMENTS)
    if(IS_ABSOLUTE "${source}")
      list(APPEND files "${source}")
    else()
      list(APPEND files "${GS}/${source}")
    endif()
  endforeach()
  add_library(gs_${name} OBJECT ${files})
  list(TRANSFORM P_INCLUDES PREPEND "${GS}/")
  target_include_directories(gs_${name} PRIVATE "${GEN}" ${P_INCLUDES})
  target_compile_definitions(gs_${name} PRIVATE ${GS_DEFINES} ${P_DEFINES})
  target_compile_options(gs_${name} PRIVATE -fno-builtin -fno-common -fno-strict-aliasing -U__SSE__)
  if(WIN32)
    target_compile_options(gs_${name} PRIVATE -include "${CMAKE_CURRENT_SOURCE_DIR}/ghostscript/mingw.h")
  endif()
  set_target_properties(gs_${name} PROPERTIES C_STANDARD 99 C_EXTENSIONS ON)
endfunction()

set(GS_CORE_INCLUDES psi base devices devices/vector pdf freetype/include lcms2mt/include brotli/c/include zlib jbig2dec openjpeg/src/lib/openjp2 toolbin/halftone/gen_ordered)
gs_part(core ${GS_BASE} ${GS_PLATFORM} base/gconf.c base/gscdef.c psi/iconf.c INCLUDES ${GS_CORE_INCLUDES})
gs_part(pdf ${GS_PDF} INCLUDES ${GS_CORE_INCLUDES})
gs_part(freetype ${GS_FREETYPE} INCLUDES freetype/include zlib DEFINES FT2_BUILD_LIBRARY DARWIN_NO_CARBON)
gs_part(jpeg ${GS_JPEG_COPIES} base/jmemcust.c INCLUDES base)
gs_part(brotli ${GS_BROTLI} INCLUDES brotli/c/include DEFINES verbose=-1)
gs_part(lcms ${GS_LCMS} INCLUDES lcms2mt/include)
gs_part(openjpeg ${GS_OPENJPEG} INCLUDES openjpeg/src/lib/openjp2)
gs_part(jbig2 ${GS_JBIG2} INCLUDES jbig2dec)
gs_part(png ${GS_PNG} INCLUDES libpng zlib)
gs_part(zlib ${GS_ZLIB} INCLUDES zlib DEFINES verbose=-1)

# The build hook writes this file after configuring; see hook/ghostscript_resources.dart.
set(GS_RESOURCES "${CMAKE_BINARY_DIR}/ghostscript_resources.bin")
set(ASM "#if defined(__APPLE__)\n#define SYM(x) _##x\n.section __TEXT,__const\n#elif defined(_WIN32)\n#define SYM(x) x\n.section .rdata,\"dr\"\n#else\n#define SYM(x) x\n.section .rodata\n#endif\n.globl SYM(rubrium_gs_resources)\n.balign 16\nSYM(rubrium_gs_resources):\n.incbin \"${GS_RESOURCES}\"\n#if defined(__ELF__)\n.section .note.GNU-stack,\"\",%progbits\n#endif\n")
file(GENERATE OUTPUT "${CMAKE_BINARY_DIR}/gs_resources.S" CONTENT "${ASM}")
set_source_files_properties("${CMAKE_BINARY_DIR}/gs_resources.S" PROPERTIES GENERATED ON LANGUAGE ASM OBJECT_DEPENDS "${GS_RESOURCES}")

add_library(rubrium_ps SHARED src/rubrium_ps.c "${CMAKE_BINARY_DIR}/gs_resources.S"
  $<TARGET_OBJECTS:gs_core> $<TARGET_OBJECTS:gs_pdf> $<TARGET_OBJECTS:gs_freetype> $<TARGET_OBJECTS:gs_jpeg>
  $<TARGET_OBJECTS:gs_brotli> $<TARGET_OBJECTS:gs_lcms> $<TARGET_OBJECTS:gs_openjpeg> $<TARGET_OBJECTS:gs_jbig2>
  $<TARGET_OBJECTS:gs_png> $<TARGET_OBJECTS:gs_zlib>)
target_include_directories(rubrium_ps PRIVATE "${GEN}" "${GS}/psi" "${GS}/base")
set_target_properties(rubrium_ps PROPERTIES PREFIX "lib" LINKER_LANGUAGE C)
if(ANDROID OR CMAKE_SYSTEM_NAME STREQUAL "Linux")
  target_link_libraries(rubrium_ps PRIVATE m dl)
  file(WRITE "${CMAKE_BINARY_DIR}/rubrium_ps.map" "{ global: fp_*; local: *; };\n")
  target_link_options(rubrium_ps PRIVATE -Wl,--gc-sections -Wl,-z,max-page-size=16384 "-Wl,--version-script=${CMAKE_BINARY_DIR}/rubrium_ps.map")
elseif(WIN32)
  target_link_options(rubrium_ps PRIVATE -static -Wl,--gc-sections)
  target_link_libraries(rubrium_ps PRIVATE winspool comdlg32 gdi32 ws2_32)
elseif(APPLE)
  file(WRITE "${CMAKE_BINARY_DIR}/rubrium_ps.exports" "_fp_*\n")
  target_link_options(rubrium_ps PRIVATE -Wl,-dead_strip "-Wl,-exported_symbols_list,${CMAKE_BINARY_DIR}/rubrium_ps.exports")
  set_target_properties(rubrium_ps PROPERTIES INSTALL_NAME_DIR "@rpath")
endif()
set_source_files_properties("${GS}/base/gen_ordered.c" PROPERTIES COMPILE_DEFINITIONS GS_LIB_BUILD)
