# Builds one shared library, rubrium_engine, for Android, iOS and desktop hosts.
cmake_minimum_required(VERSION 3.22)
project(rubrium_engine LANGUAGES C CXX ASM)

include(cmake/sources.cmake)

# Use packages that a project has published. GitHub's automatic archives of a tag
# change when the tag is moved.
rubrium_fetch(mupdf "https://mupdf.com/downloads/archive/mupdf-1.28.7-source.tar.gz"
  4052527c5064dc15033f8c2d842665afd409be520c9f52945ef703e5dec9d3ea mupdf-1.28.7-source MUPDF)
rubrium_fetch(djvulibre "https://downloads.sourceforge.net/project/djvu/DjVuLibre/3.5.30/djvulibre-3.5.30.tar.gz"
  ee5e457d4cfebe566f94b99e5e3d3cc7f5c79ddb741c2ac2ba2e456f00329644 djvulibre-3.5.30 DJVU)
rubrium_fetch(libmobi "https://github.com/bfabiszewski/libmobi/releases/download/v0.12/libmobi-0.12.tar.gz"
  9a6fb2c56b916f8fa8b15e0c71008d908109508c944ea1d297881d4e277bf7e7 libmobi-0.12 MOBI)
rubrium_fetch(libarchive "https://github.com/libarchive/libarchive/releases/download/v3.8.12/libarchive-3.8.12.tar.gz"
  6f7a14d9988277aa115ef9b6c83a4aaae8e0ff0aa5861ed1e743dbd81f4d7454 libarchive-3.8.12 LIBARCHIVE)

if(NOT CMAKE_BUILD_TYPE)
  set(CMAKE_BUILD_TYPE Release)
endif()
set(CMAKE_POSITION_INDEPENDENT_CODE ON)
set(CMAKE_C_STANDARD 11)
set(CMAKE_CXX_STANDARD 14)
set(CMAKE_C_VISIBILITY_PRESET hidden)
set(CMAKE_CXX_VISIBILITY_PRESET hidden)
set(CMAKE_VISIBILITY_INLINES_HIDDEN ON)
add_compile_options(-w -ffunction-sections -fdata-sections)
# Messages name the source file. Leave out where it lay on the builder's computer.
add_compile_options("-ffile-prefix-map=${CMAKE_BINARY_DIR}/=" "-ffile-prefix-map=${CMAKE_CURRENT_LIST_DIR}/=" "-ffile-prefix-map=${RUBRIUM_SOURCE_CACHE}/=")

# --- MuPDF and its bundled libraries --------------------------------------------
# File lists come from MuPDF's own Makelists, so upgrades stay mechanical.
file(STRINGS "${MUPDF}/Makelists" MAKELISTS)
function(mupdf_sources name out)
  set(files "")
  foreach(line IN LISTS MAKELISTS)
    if(line MATCHES "^${name}_SRC \\+= ([^ $]+)[ \t]*$")
      list(APPEND files "${MUPDF}/${CMAKE_MATCH_1}")
    endif()
  endforeach()
  if(NOT files)
    message(FATAL_ERROR "No ${name} sources found in Makelists")
  endif()
  set(${out} "${files}" PARENT_SCOPE)
endfunction()

option(RUBRIUM_FUZZ "Also build the fuzz target; see fuzz/README.md" OFF)
if(RUBRIUM_FUZZ)
  add_compile_options(-fsanitize=address,fuzzer-no-link -fno-omit-frame-pointer -gline-tables-only)
endif()

set(T "${MUPDF}/thirdparty")
set(MUPDF_INCLUDES
  "${MUPDF}/include" "${MUPDF}/scripts/freetype" "${T}/freetype/include" "${T}/gumbo-parser/src"
  "${T}/harfbuzz/src" "${MUPDF}/scripts/libjpeg" "${T}/libjpeg" "${T}/lcms2/include" "${T}/zlib"
  "${T}/jbig2dec" "${T}/openjpeg/src/lib/openjp2" "${T}/brotli/c/include" "${T}/cmark-gfm/src"
  "${MUPDF}/scripts/cmark-gfm" "${T}/cmark-gfm/extensions" "${T}/extract/include" "${T}/extract/src")
set(MUPDF_DEFINES
  FZ_ENABLE_JS=0 FZ_ENABLE_BARCODE=0 FZ_ENABLE_OCR_OUTPUT=0 FZ_ENABLE_DOCX_OUTPUT=0 FZ_ENABLE_ODT_OUTPUT=0
  TOFU_CJK_EXT TOFU_HISTORIC TOFU_SYMBOL
  HAVE_LCMS2MT LCMS2MT_PREFIX=lcms2mt_ OPJ_STATIC OPJ_HAVE_INTTYPES_H OPJ_HAVE_STDINT_H CMARK_GFM_STATIC_DEFINE)

function(third_party name)
  cmake_parse_arguments(P "" "" "DEFINES;OPTIONS;INCLUDES" ${ARGN})
  mupdf_sources(${name} files)
  string(TOLOWER "mu_${name}" target)
  add_library(${target} OBJECT ${files})
  # A library's own headers go first: gumbo and cmark both ship a parser.h.
  target_include_directories(${target} PRIVATE ${P_INCLUDES} ${MUPDF_INCLUDES})
  target_compile_definitions(${target} PRIVATE ${MUPDF_DEFINES} ${P_DEFINES})
  target_compile_options(${target} PRIVATE ${P_OPTIONS})
endfunction()

third_party(FREETYPE DEFINES "FT_CONFIG_MODULES_H=\"slimftmodules.h\"" "FT_CONFIG_OPTIONS_H=\"slimftoptions.h\"" FT2_BUILD_LIBRARY)
third_party(GUMBO)
third_party(HARFBUZZ INCLUDES "${MUPDF}/include/mupdf"
  DEFINES HAVE_FALLBACK=1 HAVE_FREETYPE HAVE_OT HAVE_ROUND HAVE_UCDN HB_NO_MT HB_NO_PRAGMA_GCC_DIAGNOSTIC
    hb_malloc_impl=fz_hb_malloc hb_calloc_impl=fz_hb_calloc hb_free_impl=fz_hb_free hb_realloc_impl=fz_hb_realloc
  OPTIONS -fno-exceptions -fno-rtti -fno-threadsafe-statics)
third_party(LIBJPEG)
third_party(LCMS2)
third_party(ZLIB DEFINES HAVE_UNISTD_H HAVE_STDARG_H)
third_party(JBIG2DEC DEFINES HAVE_STDINT_H "JBIG_EXTERNAL_MEMENTO_H=\"mupdf/memento.h\"")
third_party(OPENJPEG DEFINES MUTEX_pthread=0)
third_party(BROTLI)
third_party(CMARKGFM INCLUDES "${T}/cmark-gfm/src")

file(GLOB MUPDF_SOURCES CONFIGURE_DEPENDS
  "${MUPDF}/source/fitz/*.c" "${MUPDF}/source/pdf/*.c" "${MUPDF}/source/xps/*.c" "${MUPDF}/source/svg/*.c"
  "${MUPDF}/source/html/*.c" "${MUPDF}/source/reflow/*.c" "${MUPDF}/source/cbz/*.c")
# Some of MuPDF's files are built from corrected copies.
include(cmake/correct.cmake)

# MuPDF 1.28.7 reads "page-break-before" but then moves a value that is no
# longer used, so breaks inside a chapter are lost. A page that is still empty
# is not left behind.
correct_file("${MUPDF}/source/html/html-layout.c")
correct("static int layout_block(fz_context *ctx, layout_data *ld, fz_html_box *box)\n{" [[
/* Rubrium: does the box show words or pictures below `top`? */
static int box_has_ink(fz_html_box *box, float top)
{
	if (box->type == BOX_FLOW)
	{
		for (fz_html_flow *flow = box->u.flow.head; flow; flow = flow->next)
			if ((flow->type == FLOW_WORD || flow->type == FLOW_IMAGE) && flow->y >= top)
				return 1;
		return 0;
	}
	for (fz_html_box *child = box->down; child; child = child->next)
		if (box_has_ink(child, top))
			return 1;
	return 0;
}

/* Rubrium: is the page on which this box is about to start still empty? */
static int page_is_blank(layout_data *ld, fz_html_box *box)
{
	float page_h = ld->page[B] - ld->page[T];
	float top = page_h > 0 ? ld->bounds[T] - fmodf(ld->bounds[T] - ld->page[T], page_h) : ld->page[T];
	for (; box->up; box = box->up)
		for (fz_html_box *before = box->up->down; before && before != box; before = before->next)
			if (before->s.layout.b > top && box_has_ink(before, top))
				return 0;
	return 1;
}

static int layout_block(fz_context *ctx, layout_data *ld, fz_html_box *box)
{]])
correct("eop = layout_block_page_break(ctx, ld, &ld->used[B], style->page_break_before);"
  "eop = page_is_blank(ld, box) ? 0 : layout_block_page_break(ctx, ld, &ld->bounds[T], style->page_break_before);")
correct("float em = box->s.layout.em = fz_from_css_number(style->font_size, top_em, top_em, top_em);"
  "float em = box->s.layout.em = font_size_in(top, style->font_size);")
correct("// Compute new em, padding, border, margin.\n" [[
#define N_BASE 'b'
#define N_ROOT 'r'

/* Rubrium: see css-apply.c for these two units. */
static float font_size_in(fz_html_box *top, fz_css_number size)
{
	fz_html_box *root = top;
	float em = top->s.layout.em;
	if (size.unit != N_BASE && size.unit != N_ROOT)
		return fz_from_css_number(size, em, em, em);
	while (root->up)
		root = root->up;
	if (size.unit == N_ROOT && root != top && root->down && root->down->tag && !strcmp(root->down->tag, "html"))
		root = root->down;
	return size.value * root->s.layout.em;
}

// Compute new em, padding, border, margin.
]])
use_corrected(MUPDF_SOURCES "${MUPDF}/source/html/html-layout.c")

# MuPDF takes "18px", "12pt" and "1rem" as they stand, so such text would not
# follow the size the reader chose. It becomes a share of that size: 16 px and
# 12 pt are what browsers and books call normal.
correct_file("${MUPDF}/source/html/css-apply.c")
correct("else if (value->type == CSS_LENGTH) style->font_size = number_from_value(value, 12, N_LENGTH);"
  "else if (value->type == CSS_LENGTH) style->font_size = share_of_chosen_size(value);")
correct("void\nfz_apply_css_style(" [[
#define N_BASE 'b' /* times the size the reader chose */
#define N_ROOT 'r' /* times the size of the html element */

static fz_css_number
share_of_chosen_size(fz_css_value *value)
{
	fz_css_number size = number_from_value(value, 12, N_LENGTH);
	size_t n = strlen(value->data);
	if (size.unit != N_LENGTH)
		return size;
	if (n > 3 && !strcmp(value->data + n - 3, "rem"))
		return make_number(size.value / 16, N_ROOT);
	if (n > 2 && !strcmp(value->data + n - 2, "px"))
		return make_number(size.value / 16, N_BASE);
	return make_number(size.value / 12, N_BASE);
}

void
fz_apply_css_style(]])
# "!important" outranks a style written on the element itself, as CSS has it.
correct("return important * 1000 + b * 100" "return important * 15000 + b * 100")
correct("prop->value, INLINE_SPECIFICITY)" "prop->value, INLINE_SPECIFICITY + prop->important * 15000)")
use_corrected(MUPDF_SOURCES "${MUPDF}/source/html/css-apply.c")

# Many ebooks wrap their cover in an SVG drawing of 100 % by 100 %. MuPDF takes
# a percentage as a share of US Letter paper, and then stretches the result over
# the page. Such a drawing has the shape of its viewBox, and keeps it.
correct_file("${MUPDF}/source/svg/svg-run.c")
correct("void\nsvg_parse_document_bounds(fz_context *ctx, svg_document *doc, fz_xml *root)\n{" [[
/* Rubrium: the size of the viewBox, if nothing else gives the drawing a size. */
static int
svg_sized_by_viewbox(fz_xml *root, float *w, float *h)
{
	const char *w_att = fz_xml_att(root, "width");
	const char *h_att = fz_xml_att(root, "height");
	const char *viewbox_att = fz_xml_att(root, "viewBox");
	float x, y;
	if (!viewbox_att)
		return 0;
	if ((w_att && (!strchr(w_att, '%') || fz_atof(w_att) <= 0)) || (h_att && (!strchr(h_att, '%') || fz_atof(h_att) <= 0)))
		return 0;
	svg_lex_viewbox(viewbox_att, &x, &y, w, h);
	return *w > 0 && *h > 0;
}

void
svg_parse_document_bounds(fz_context *ctx, svg_document *doc, fz_xml *root)
{]])
correct("	if (w_att == NULL && h_att == NULL && viewbox_att != NULL)\n" "	if (svg_sized_by_viewbox(root, &doc->width, &doc->height))\n		;\n	else if (w_att == NULL && h_att == NULL && viewbox_att != NULL)\n")
correct("	state.fontsize = DEF_FONTSIZE;\n\n	state.opacity = 1;" [[
	/* Rubrium: percentages are shares of this, and have to come to the size above. */
	if (svg_sized_by_viewbox(root, &state.viewport_w, &state.viewport_h))
	{
		const char *w_att = fz_xml_att(root, "width");
		const char *h_att = fz_xml_att(root, "height");
		state.viewbox_w = w_att ? state.viewport_w * 100 / fz_atof(w_att) : state.viewport_w;
		state.viewbox_h = h_att ? state.viewport_h * 100 / fz_atof(h_att) : state.viewport_h;
	}

	state.fontsize = DEF_FONTSIZE;

	state.opacity = 1;]])
use_corrected(MUPDF_SOURCES "${MUPDF}/source/svg/svg-run.c")

correct_file("${MUPDF}/source/html/html-parse.c")
correct("	if (display == DIS_INLINE || display == DIS_INLINE_BLOCK)\n	{\n		root_box = find_inline_context(ctx, g, root_box);\n		img_inline_box = new_box(ctx, g, node, BOX_INLINE, &local_style);" [[
	/* Rubrium: a drawing sized in percent both ways gets the width, the height
	 * that belongs to it, and the middle of the page. */
	if (fz_xml_is_tag(node, "svg") && fz_xml_att(node, "viewBox") &&
		local_style.width.unit == N_PERCENT && local_style.height.unit == N_PERCENT)
	{
		fz_css_style row_style = local_style;
		row_style.width.unit = N_AUTO;
		row_style.height.unit = N_AUTO;
		row_style.text_align = TA_CENTER;
		local_style.height.unit = N_AUTO;
		img_block_box = new_box(ctx, g, node, BOX_BLOCK, &row_style);
		append_box(ctx, find_block_context(ctx, root_box), img_block_box);
		img_inline_box = new_box(ctx, g, NULL, BOX_INLINE, &local_style);
		append_box(ctx, find_inline_context(ctx, g, img_block_box), img_inline_box);
		generate_image(ctx, img_inline_box, img, g);
		return;
	}

	if (display == DIS_INLINE || display == DIS_INLINE_BLOCK)
	{
		root_box = find_inline_context(ctx, g, root_box);
		img_inline_box = new_box(ctx, g, node, BOX_INLINE, &local_style);]])
# Where such a drawing holds nothing but one picture, the picture itself is
# sharper than a copy of the drawing, and fifty times smaller in a PDF.
correct("	fz_image *img = load_svg_image(ctx, g->zip, g->base_uri, g->xml, node);\n" "	fz_image *img = load_wrapped_picture(ctx, g, node, style);\n	if (!img)\n		img = load_svg_image(ctx, g->zip, g->base_uri, g->xml, node);\n")
correct("static void gen2_image_svg(" [[
static int in_percent(fz_xml *node, const char *name, const fz_css_number *styled)
{
	const char *att = fz_xml_att(node, name);
	return styled->unit == N_PERCENT || (styled->unit == N_AUTO && att && strchr(att, '%'));
}

static int spans(const char *att, float size)
{
	return att && (!strcmp(att, "100%") || (!strchr(att, '%') && fabsf(fz_atof(att) - size) < 1));
}

/* Rubrium: the only picture of a drawing sized in percent, if it fills the drawing. */
static fz_image *load_wrapped_picture(fz_context *ctx, struct genstate *g, fz_xml *node, fz_css_style *style)
{
	const char *viewbox = fz_xml_att(node, "viewBox"), *src, *x_att, *y_att;
	fz_xml *item, *picture = NULL;
	float box[4] = { 0 };

	if (!viewbox || !in_percent(node, "width", &style->width) || !in_percent(node, "height", &style->height))
		return NULL;
	for (item = fz_xml_down(node); item; item = fz_xml_next(item))
	{
		if (!fz_xml_tag(item) || fz_xml_is_tag(item, "title") || fz_xml_is_tag(item, "desc"))
			continue;
		if (picture || !fz_xml_is_tag(item, "image"))
			return NULL;
		picture = item;
	}
	if (!picture || fz_xml_att(picture, "transform") || fz_xml_att(picture, "style"))
		return NULL;
	for (int i = 0; i < 4; i++)
	{
		char *end;
		viewbox += strspn(viewbox, " ,\t\r\n");
		box[i] = fz_strtof(viewbox, &end);
		viewbox = end;
	}
	x_att = fz_xml_att(picture, "x");
	y_att = fz_xml_att(picture, "y");
	if ((x_att ? fz_atof(x_att) : 0) != box[0] || (y_att ? fz_atof(y_att) : 0) != box[1])
		return NULL;
	if (!spans(fz_xml_att(picture, "width"), box[2]) || !spans(fz_xml_att(picture, "height"), box[3]))
		return NULL;
	src = fz_xml_att_alt(picture, "xlink:href", "href");
	return src ? load_html_image(ctx, g->zip, g->base_uri, src) : NULL;
}

static void gen2_image_svg(]])

# EPUB files in XHTML name their language with "xml:lang", which decides how words
# are split at the end of a line.
correct("	lang_att = fz_xml_att(node, \"lang\");\n" "	lang_att = fz_xml_att(node, \"lang\");\n	if (!lang_att)\n		lang_att = fz_xml_att(node, \"xml:lang\");\n")
# Lines that are centred or set to the right have no holes to fill.
correct("box->style->hyphens == HYP_AUTO && lang" "box->style->hyphens == HYP_AUTO && box->style->text_align != TA_CENTER && box->style->text_align != TA_RIGHT && lang")
use_corrected(MUPDF_SOURCES "${MUPDF}/source/html/html-parse.c")

# A split word leaves at least three letters for the next line, not two, and is
# never split beside an apostrophe, as in "o'clock" or "didn't".
correct_file("${MUPDF}/source/fitz/hyphen.c")
correct("(i > 2) && (i < n - 2)" "(i > 2) && (i < n - 3) && !beside_apostrophe(orig, i)")
correct("void\nfz_hyphenate_word(" [[
static int beside_apostrophe(const int *word, int i)
{
	for (int k = i - 1; k <= i + 1; k++)
		if (word[k] == '\'' || word[k] == 0x2019)
			return 1;
	return 0;
}

void
fz_hyphenate_word(]])
use_corrected(MUPDF_SOURCES "${MUPDF}/source/fitz/hyphen.c")

add_library(mupdf OBJECT ${MUPDF_SOURCES})
target_include_directories(mupdf PRIVATE ${MUPDF_INCLUDES} "${MUPDF}/source/html" "${MUPDF}/source/svg")
if(IOS)
  target_include_directories(mupdf PRIVATE src/ios)
endif()
target_compile_definitions(mupdf PRIVATE ${MUPDF_DEFINES})
if(ANDROID_ABI STREQUAL "x86_64" OR (NOT ANDROID AND NOT APPLE AND CMAKE_SYSTEM_PROCESSOR MATCHES "AMD64|x86_64"))
  target_compile_options(mupdf PRIVATE -msse4.1)
endif()

# Fonts and hyphenation patterns are embedded with .incbin: far faster than
# compiling them as C arrays, and it works with every clang and gcc target.
file(GLOB BLOBS "${MUPDF}/resources/fonts/urw/*.cff" "${MUPDF}/resources/fonts/noto/*.otf"
  "${MUPDF}/resources/fonts/noto/*.ttf" "${MUPDF}/resources/fonts/sil/*.cff"
  "${MUPDF}/resources/fonts/droid/DroidSansFallback.ttf")
list(APPEND BLOBS "${MUPDF}/resources/hyphen/hyph-all.zip")
file(READ "${MUPDF}/source/fitz/noto.c" NOTO_C)
set(ASM "#if defined(__APPLE__)\n#define SYM(x) _##x\n.section __TEXT,__const\n#elif defined(_WIN32)\n#define SYM(x) x\n.section .rdata,\"dr\"\n#else\n#define SYM(x) x\n.section .rodata\n#endif\n")
foreach(blob IN LISTS BLOBS)
  get_filename_component(base "${blob}" NAME)
  string(REGEX REPLACE "[.-]" "_" symbol "${base}")
  string(APPEND ASM ".globl SYM(_binary_${symbol})\n.balign 16\nSYM(_binary_${symbol}):\n.incbin \"${blob}\"\n.Lend_${symbol}:\n.byte 0\n.globl SYM(_binary_${symbol}_size)\n.balign 4\nSYM(_binary_${symbol}_size):\n.long .Lend_${symbol} - SYM(_binary_${symbol})\n")
endforeach()
string(APPEND ASM "#if defined(__ELF__)\n.section .note.GNU-stack,\"\",%progbits\n#endif\n")
file(GENERATE OUTPUT "${CMAKE_BINARY_DIR}/blobs.S" CONTENT "${ASM}")
set_source_files_properties("${CMAKE_BINARY_DIR}/blobs.S" PROPERTIES GENERATED ON LANGUAGE ASM OBJECT_DEPENDS "${BLOBS}")

# --- DjVuLibre -----------------------------------------------------------------
file(GLOB DJVU_SOURCES "${DJVU}/libdjvu/*.cpp")
include(cmake/djvulibre_corrections.cmake)
configure_file(src/djvu_config.h "${CMAKE_BINARY_DIR}/djvu/config.h" COPYONLY)
add_library(djvu OBJECT ${DJVU_SOURCES})
target_include_directories(djvu PRIVATE "${CMAKE_BINARY_DIR}/djvu" "${DJVU}" "${DJVU}/libdjvu" "${MUPDF}/scripts/libjpeg" "${T}/libjpeg")
target_compile_definitions(djvu PRIVATE HAVE_CONFIG_H NEED_JPEG_DECODER DJVUAPI_EXPORT= DDJVUAPI= MINILISPAPI= $<$<NOT:$<BOOL:${WIN32}>>:UNIX=1>)

# --- libmobi --------------------------------------------------------------------
# USE_ENCRYPTION stays undefined: Rubrium contains no DRM decryption code.
file(GLOB MOBI_SOURCES "${MOBI}/src/*.c")
list(FILTER MOBI_SOURCES EXCLUDE REGEX "/(encryption|sha1|randombytes|miniz)\\.c$")
add_library(mobi OBJECT ${MOBI_SOURCES})
target_include_directories(mobi PRIVATE "${MOBI}/src" "${T}/zlib")
target_compile_definitions(mobi PRIVATE USE_XMLWRITER HAVE_STRDUP HAVE_UNISTD_H "PACKAGE_VERSION=\"0.12\"")

# --- libarchive (its own readers for RAR and RAR5; no unrar code) --------------------
foreach(option OPENSSL MBEDTLS NETTLE LIBB2 LZ4 LZO LZMA ZSTD ZLIB BZip2 LIBXML2 BSDXML EXPAT WIN32_XMLLITE
    PCREPOSIX PCRE2POSIX LIBGCC CNG TAR CPIO CAT UNZIP XATTR ACL ICONV TEST INSTALL WERROR)
  set(ENABLE_${option} OFF CACHE BOOL "" FORCE)
endforeach()
set(POSIX_REGEX_LIB "NONE" CACHE STRING "" FORCE)
set(BUILD_SHARED_LIBS OFF CACHE BOOL "" FORCE)
add_subdirectory("${LIBARCHIVE}" "${CMAKE_BINARY_DIR}/libarchive" EXCLUDE_FROM_ALL)

# --- Rubrium ------------------------------------------------------------------------
set(ENGINE_SOURCES src/rubrium_engine.c src/rubrium_context.c src/rubrium_djvu.c src/rubrium_reading_copy.c "${CMAKE_BINARY_DIR}/blobs.S"
  $<TARGET_OBJECTS:mupdf> $<TARGET_OBJECTS:mu_freetype> $<TARGET_OBJECTS:mu_gumbo> $<TARGET_OBJECTS:mu_harfbuzz>
  $<TARGET_OBJECTS:mu_libjpeg> $<TARGET_OBJECTS:mu_lcms2> $<TARGET_OBJECTS:mu_zlib> $<TARGET_OBJECTS:mu_jbig2dec>
  $<TARGET_OBJECTS:mu_openjpeg> $<TARGET_OBJECTS:mu_brotli> $<TARGET_OBJECTS:mu_cmarkgfm>
  $<TARGET_OBJECTS:djvu> $<TARGET_OBJECTS:mobi>)
set(ENGINE_INCLUDES "${MUPDF}/include" "${DJVU}" "${MOBI}/src" "${LIBARCHIVE}/libarchive")
set(ENGINE_DEFINES ${MUPDF_DEFINES} DDJVUAPI= MINILISPAPI= LIBARCHIVE_STATIC)
if(RUBRIUM_FUZZ)
  add_executable(rubrium_fuzz fuzz/fuzz.c ${ENGINE_SOURCES})
  target_include_directories(rubrium_fuzz PRIVATE src ${ENGINE_INCLUDES})
  target_compile_definitions(rubrium_fuzz PRIVATE ${ENGINE_DEFINES})
  target_link_libraries(rubrium_fuzz PRIVATE archive_static $<$<BOOL:${ANDROID}>:log>)
  target_link_options(rubrium_fuzz PRIVATE -fsanitize=address,fuzzer)
  set_target_properties(rubrium_fuzz PROPERTIES LINKER_LANGUAGE CXX)
  return()
endif()
add_library(rubrium_engine SHARED ${ENGINE_SOURCES})
target_include_directories(rubrium_engine PRIVATE ${ENGINE_INCLUDES})
target_compile_definitions(rubrium_engine PRIVATE ${ENGINE_DEFINES})
target_link_libraries(rubrium_engine PRIVATE archive_static)
set_target_properties(rubrium_engine PROPERTIES PREFIX "lib" LINKER_LANGUAGE CXX)
if(ANDROID OR CMAKE_SYSTEM_NAME STREQUAL "Linux")
  target_link_libraries(rubrium_engine PRIVATE m $<$<BOOL:${ANDROID}>:log>)
  file(WRITE "${CMAKE_BINARY_DIR}/rubrium_engine.map" "{ global: fe_*; local: *; };\n")
  target_link_options(rubrium_engine PRIVATE -Wl,--gc-sections -Wl,-z,max-page-size=16384 "-Wl,--version-script=${CMAKE_BINARY_DIR}/rubrium_engine.map")
elseif(WIN32)
  target_link_options(rubrium_engine PRIVATE -static -Wl,--gc-sections)
  target_link_libraries(rubrium_engine PRIVATE bcrypt)
elseif(APPLE)
  # DjVuLibre asks CoreFoundation how to spell file names.
  target_link_libraries(rubrium_engine PRIVATE "-framework CoreFoundation")
  file(WRITE "${CMAKE_BINARY_DIR}/rubrium_engine.exports" "_fe_*\n")
  target_link_options(rubrium_engine PRIVATE -Wl,-dead_strip "-Wl,-exported_symbols_list,${CMAKE_BINARY_DIR}/rubrium_engine.exports")
  set_target_properties(rubrium_engine PROPERTIES INSTALL_NAME_DIR "@rpath")
endif()

# --- PostScript, in a library of its own ---------------------------------------------
include(cmake/ghostscript.cmake)
