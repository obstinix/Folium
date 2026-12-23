# Formats

What each format can do in Rubrium 1.0.0, how it is handled, and what it was tested with. "Yes" means a test or a check on a device covers it.

| Format | Import | Metadata | Read | Search | Highlight, notes | To PDF | Batch |
| --- | --- | --- | --- | --- | --- | --- | --- |
| PDF | Yes | Title, author | Yes, own pages | Yes¹ | Yes¹ | Not needed | – |
| EPUB | Yes | Full, cover | Yes, reflows | Yes | Yes | Yes | Yes |
| MOBI | Yes | Full, cover | Yes, reflows | Yes | Yes | Yes | Yes |
| AZW | Yes² | Full, cover | Yes, reflows | Yes | Yes | Yes | Yes |
| AZW3 | Yes | Full, cover | Yes, reflows | Yes | Yes | Yes | Yes |
| FB2 | Yes | Full, cover | Yes, reflows | Yes | Yes | Yes | Yes |
| RTF | Yes | Title, author | Yes, reflows | Yes | Yes | Yes | Yes |
| DjVu | Yes | File name | Yes, own pages | Yes¹ | Yes¹ | Yes | Yes |
| XPS, OXPS | Yes | File name | Yes, own pages | Yes | Yes | Yes | Yes |
| PostScript, EPS | Yes | File name | Yes, own pages | Yes¹ | Yes¹ | Yes | Yes |
| CBZ, CBR | Yes | File name | Yes, own pages | No text | Bookmarks only | Yes | Yes |

¹ If the document contains text. Scans without a text layer have none, and Rubrium does no text recognition.
² AZW is Amazon's name for a MOBI file. Tested with a MOBI book named `.azw`, because no DRM-free file straight from Amazon was available.

Metadata can be corrected by hand for every format.

## Notes on each format

**EPUB.** Version 2 and 3, with embedded fonts and styles. Scripts, audio and video do not run. Tested with several Project Gutenberg books and a generated one.

**MOBI, AZW, AZW3.** Turned into EPUB at import by libmobi, which is built without its decryption code. Tested with Project Gutenberg's files and libmobi's own samples (old and new layouts, Huffman compression, several encodings). Print Replica (`.azw4`) and KFX books are not supported. Books with DRM are refused with an explanation. Print Replica (`.azw4`) and KFX books cannot be opened.

**PDF.** Password-protected files ask for the password each time they are opened. Forms can be read but not filled in. Tested with 2,000 pages, with large pictures, with a password, and with damaged files.

**FB2.** Tested with Cyrillic text, a cover and nested sections. Zipped `.fb2.zip` files need to be unpacked first.

**RTF.** Read by Rubrium's own converter: styles, colours, tables, lists as text, PNG and JPEG pictures, page breaks and Unicode. WMF and EMF pictures, headers, footers and footnotes are left out.

**DjVu.** Bilevel, colour and layered pages and the text layer. In converted PDFs the pictures are exact copies of the pages, so colour scans become large, and searchable text outside the Latin alphabet can be lost. Documents spread over several files cannot be added, only those in one file.

**XPS, OXPS.** Tested with a file written by Windows and the same content in the standardised namespace. JPEG XR pictures are not drawn.

**PostScript, EPS.** Run through Ghostscript once, at import, into a PDF. Programs have no access to files or other programs, may use 512 MB of memory and 1 GB of storage, and are stopped after five minutes.

**CBZ, CBR.** Pages in natural order (2 before 10). CBR is tested with RAR4 (compressed) and RAR5 (stored); compressed RAR5 relies on libarchive's own tests. Archives with a password are refused, and so are CBR files that unpack to more than 2 GB or 20,000 pages.

## Converting to PDF

Books that reflow are laid out for A4, Letter or A5 in one of three text sizes, with their contents list kept as PDF bookmarks. Documents with their own pages keep each page's size. Text stays text wherever the source has it.

Large collections convert one at a time. If the system closes Rubrium, the running conversion is marked as interrupted and can be started again; it does not continue in the background.
