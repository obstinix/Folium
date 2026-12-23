# DjVuLibre 3.5.30 is the newest release. These are the fixes made since then in
# its repository (May to December 2026) for reading damaged or hostile files,
# and three limits of our own, marked "Rubrium". To be dropped, one by one, when
# a release contains them.
set(D "${DJVU}/libdjvu")

# Zones of text must be nested in order. Rubrium: a page has a limited number of
# them (CVE-2026-149828).
correct_file("${D}/DjVuText.cpp")
correct("  if ( ztype<PAGE || ztype>CHARACTER )\n" [[
  if (++zones_read > 200000)
    G_THROW( ERR_MSG("DjVuText.corrupt_text") );
  if ( ztype<PAGE || ztype>CHARACTER || (parent && ztype <= parent->ztype) )
]])
correct("void \nDjVuTXT::Zone::decode(" "static thread_local int zones_read = 0;\n\nvoid \nDjVuTXT::Zone::decode(")
correct("    page_zone.decode(gbs, textsize);" "    zones_read = 0;\n    page_zone.decode(gbs, textsize);")
use_corrected(DJVU_SOURCES "${D}/DjVuText.cpp")

# Never read past the runs of a line.
correct_file("${D}/MMRDecoder.cpp")
correct("pr < prevruns)" "pr < prevruns || a0 < 0)")
correct("  const unsigned short *xr = scanruns();\n" "  const unsigned short *xre;\n  const unsigned short *xr = scanruns(&xre);\n")
correct("    int count = *xr++;" "    if (xr > xre) return 0;\n    int count = *xr++;")
correct("      int a1 = a0 + *xr++;" "      if (xr > xre) return 0;\n      int a1 = a0 + *xr++;")
correct("        const unsigned short *s = dcd.scanruns();" "        const unsigned short *send;\n        const unsigned short *s = dcd.scanruns(&send);")
correct("              int xend = x + *s++;" "              if (s > send)\n                G_THROW(invalid_mmr_data);\n              int xend = x + *s++;")
use_corrected(DJVU_SOURCES "${D}/MMRDecoder.cpp")

# A thread that cannot start is an error, not an endless wait. No recursion over
# damaged thumbnails (CVE-2026-145798). Names of parts stay in the document's own
# folder (CVE-2026-149829).
correct_file("${D}/DjVuDocument.cpp")
correct("   init_thr.create(static_init_thread, this);\n" [[
   if (init_thr.create(static_init_thread, this) != 0)
     {
       GP<DjVuDocument> life_saver=this;
       init_life_saver=0;
       flags |= DOC_INIT_FAILED;
       init_thread_flags |= FINISHED;
       G_THROW("DjVuDocument: cannot create initialization thread");
     }
]])
correct("        req->image_file=get_djvu_file(req->page_num);\n        req->thumb_file=0;\n" "        req->thumb_file=0;\n        req->image_file=get_djvu_file(req->page_num);\n")
correct("GURL::UTF8(file->get_load_name(),init_url.base())" "GURL::UTF8(safe_component(file->get_load_name()),init_url.base())")
correct("GURL::UTF8(id,init_url.base())" "GURL::UTF8(safe_component(id),init_url.base())")
correct("void\nDjVuDocument::start_init(" [[
static GUTF8String
safe_component(const GUTF8String &raw)
{
  const char *s = raw;
  const char *last = s;
  for (const char *p = s; *p; ++p)
    if (*p == '/' || *p == '\\')
      last = p + 1;
  GUTF8String base(last);
  if (base.length() == 0 || base == "." || base == "..")
    G_THROW( ERR_MSG("DjVmDir.bad_file") "\t" + raw );
  return base;
}

void
DjVuDocument::start_init(]])
use_corrected(DJVU_SOURCES "${D}/DjVuDocument.cpp")

# The same for the thread that decodes a page. Parts that include each other end
# in an error.
correct_file("${D}/DjVuFile.cpp")
correct("chunks_number(-1),\ninitialized(false)" "chunks_number(-1),\ninitialized(false), decode_thread(0)")
correct("static GP<GPixmap> (*djvu_decode_codec)" "static thread_local int incl_depth = 0;\n\nstatic GP<GPixmap> (*djvu_decode_codec)")
correct("      file=pcaster->id_to_file(this, incl_str);\n" [[
      if (incl_depth >= 32)
        G_THROW("DjVuFile: INCL chunks nested too deeply (corrupted file?)");
      incl_depth++;
      G_TRY
      {
        file=pcaster->id_to_file(this, incl_str);
      }
      G_CATCH_ALL
      {
        incl_depth--;
        G_RETHROW;
      }
      G_ENDCATCH;
      incl_depth--;
]])
correct("      decode_thread->create(static_decode_func, this);\n    }\n  }\n  G_CATCH_ALL\n  {\n" [[
      if (decode_thread->create(static_decode_func, this) != 0)
        G_THROW("DjVuFile: cannot create decoding thread");
    }
  }
  G_CATCH_ALL
  {
    GP<DjVuFile> life_saver=this;
    decode_life_saver=0;
]])
use_corrected(DJVU_SOURCES "${D}/DjVuFile.cpp")

# Rubrium: a few bytes may claim a picture of any size. More dots than an A0
# poster at 300 dpi are refused (CVE-2026-149827 and CVE-2026-149826).
correct_file("${D}/IW44Image.cpp")
correct("  bw = (w+0x20-1) & ~0x1f;\n" "  if ((double)w * h > 160e6)\n    G_THROW( ERR_MSG(\"IW44Image.zero\") );\n  bw = (w+0x20-1) & ~0x1f;\n")
use_corrected(DJVU_SOURCES "${D}/IW44Image.cpp")
correct_file("${D}/JPEGDecoder.cpp")
correct("  (void) jpeg_read_header(&cinfo, TRUE);\n" [[
  (void) jpeg_read_header(&cinfo, TRUE);
  if ((double)cinfo.image_width * cinfo.image_height > 160e6)
  {
    jpeg_destroy_decompress(&cinfo);
    G_THROW("JPEGDecoder: this picture is too large");
  }
]])
use_corrected(DJVU_SOURCES "${D}/JPEGDecoder.cpp")

# Shapes with wide empty margins make a small file take very long.
correct_file("${D}/JB2Image.cpp")
correct("      if (p<pe)\n        break;\n    }\n}\n" [[
      if (p<pe)
        break;
    }
  const int maxscan = 15;
  if (right < 0 || top < 0 || (w-1) - right > maxscan || (h-1) - top > maxscan || left > maxscan || bottom > maxscan)
    G_THROW( ERR_MSG("JB2Image.bad_number") );
}
]])
use_corrected(DJVU_SOURCES "${D}/JB2Image.cpp")

# Two loops that never ended (CVE-2026-145799 and CVE-2026-146832).
correct_file("${D}/DjVuMessageLite.cpp")
correct("      if(format_end > format_start)\n      { " "      if (format_end <= format_start)\n        break;\n      else\n      { ")
use_corrected(DJVU_SOURCES "${D}/DjVuMessageLite.cpp")
correct_file("${D}/GURL.cpp")
correct("  while((ptr=strstr(start, \"/../\")))\n  {\n" "  while((ptr=strstr(start, \"/../\")))\n  {\n    const size_t before = strlen(start);\n")
correct("        collapse(ptr1, ptr-ptr1+3);\n        break;\n      }\n    }\n" "        collapse(ptr1, ptr-ptr1+3);\n        break;\n      }\n    }\n    if (strlen(start) == before)\n      break;\n")
use_corrected(DJVU_SOURCES "${D}/GURL.cpp")
