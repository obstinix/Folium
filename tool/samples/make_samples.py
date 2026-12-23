"""Writes the test documents into the current folder. Needs Pillow and reportlab,
and sample.xps from make_xps.ps1."""
import base64, io, struct, sys, zipfile, zlib
from PIL import Image, ImageDraw
def png(text, color, size=(600,900), fmt='PNG'):
    im=Image.new('RGB',size,color); d=ImageDraw.Draw(im); d.text((60,60),text,fill='white',font_size=48); d.ellipse((150,300,450,600),fill='gold')
    b=io.BytesIO(); im.save(b,fmt); return b.getvalue()
# OXPS: ECMA-388 differs from XPS in its namespaces and relationship types
z=zipfile.ZipFile('sample.xps'); o=zipfile.ZipFile('sample.oxps','w',zipfile.ZIP_DEFLATED)
for n in z.namelist():
    d=z.read(n)
    if n.lower().endswith(('.fpage','.fdoc','.fdseq','.rels','.xml')):
        for a,b in ((b'http://schemas.microsoft.com/xps/2005/06',b'http://schemas.openxps.org/oxps/v1.0'),):
            d=d.replace(a,b)
    o.writestr(n,d)
o.close()
c=zipfile.ZipFile('sample.cbz','w')
for i in range(1,13): c.writestr(f'page{i}.jpg',png(f'Comic page {i}',(30+i*12,60,110),fmt='JPEG'))
c.close()
img=base64.b64encode(png('Cover',(120,40,60),(400,600))).decode()
paras=''.join(f'<p>Paragraph {i}: the quick brown fox jumps over the lazy dog, again and again, until the page is full.</p>' for i in range(60))
open('sample.fb2','w',encoding='utf-8').write(f'''<?xml version="1.0" encoding="UTF-8"?>
<FictionBook xmlns="http://www.gribuser.ru/xml/fictionbook/2.0" xmlns:l="http://www.w3.org/1999/xlink"><description><title-info><genre>prose</genre><author><first-name>Anna</first-name><last-name>Reader</last-name></author><book-title>Образец FB2</book-title><coverpage><image l:href="#cover.png"/></coverpage><date>2020</date><lang>ru</lang></title-info><publish-info><publisher>Rubrium Press</publisher><year>2021</year><isbn>978-0-306-40615-7</isbn></publish-info></description>
<body><section><title><p>Chapter One</p></title>{paras}</section><section><title><p>Глава вторая</p></title><p>Привет, мир.</p>{paras}</section></body><binary id="cover.png" content-type="image/png">{img}</binary></FictionBook>''')
pic=png('RTF image',(20,90,70),(300,200)).hex()
open('sample.rtf','w',encoding='ascii').write(r'''{\rtf1\ansi\ansicpg1252\deff0{\fonttbl{\f0\froman Times New Roman;}{\f1\fswiss Arial;}}{\colortbl;\red200\green0\blue0;}{\info{\title RTF Sample}{\author Anna Reader}}
{\pard\qc\b\fs40 Rubrium RTF sample\par}
\pard Plain, {\b bold}, {\i italic}, {\ul underlined} and {\cf1 red text}. Caf\'e9 and \u8220?quotes\u8221? and \u1087?\u1088?\u1080?.\par
\pard\li720 Indented paragraph.\par
\trowd\cellx3000\cellx6000\intbl A1\cell B1\cell\row\trowd\cellx3000\cellx6000\intbl A2\cell B2\cell\row
\pard{\pict\pngblip\picwgoal4500\pichgoal3000 '''+pic+r'''}\par
\page Second page after a break.\par{\*\unknowngroup hidden text}}''')
open('sample.ps','w').write('''%!PS-Adobe-3.0
%%Pages: 2
/Times-Roman findfont 36 scalefont setfont 72 700 moveto (Rubrium PostScript sample) show
0.2 0.4 0.7 setrgbcolor 72 400 200 150 rectfill showpage
0 setgray /Helvetica findfont 24 scalefont setfont 72 700 moveto (Second page) show showpage
%%EOF
''')
open('corrupt.pdf','wb').write(b'%PDF-1.7\n'+b'\x00garbage'*50)
open('corrupt.epub','wb').write(b'PK\x03\x04broken')

# RAR5 comic. The pages are stored uncompressed: no free tool writes RAR.
def vint(n):
    out=b''
    while n>127: out+=bytes([n&127|128]); n>>=7
    return out+bytes([n])
def block(body): # size and checksum in front of a header
    sized=vint(len(body))+body
    return struct.pack('<I',zlib.crc32(sized))+sized
rar=b'Rar!\x1a\x07\x01\x00'+block(vint(1)+vint(0)+vint(0))
for i in range(1,6):
    page,name=png(f'RAR5 page {i}',(110,50+i*12,60),fmt='JPEG'),f'page{i}.jpg'.encode()
    rar+=block(vint(2)+vint(2)+vint(len(page))+vint(4)+vint(len(page))+vint(32)+struct.pack('<I',zlib.crc32(page))+vint(0)+vint(1)+vint(len(name))+name)+page
open('sample.cbr','wb').write(rar+block(vint(5)+vint(0)+vint(0)))

# PDFs: password protected (the password is "rubrium"), long, and full of pictures.
from reportlab.lib.pagesizes import A4
from reportlab.lib.pdfencrypt import StandardEncryption
from reportlab.lib.utils import ImageReader
from reportlab.pdfgen import canvas
pdf=canvas.Canvas('locked.pdf',pagesize=A4,encrypt=StandardEncryption('rubrium',canPrint=1))
for i in range(3): pdf.drawString(72,720,f'Locked page {i+1}'); pdf.showPage()
pdf.save()
pdf=canvas.Canvas('large.pdf',pagesize=A4); pdf.setTitle('Large Test Document'); pdf.setAuthor('Rubrium Tests')
for i in range(2000):
    if i%100==0: pdf.bookmarkPage(f'p{i}'); pdf.addOutlineEntry(f'Part {i//100+1}',f'p{i}')
    for k in range(45): pdf.drawString(72,770-k*15,f'Page {i+1}, line {k+1}: the quick brown fox jumps over the lazy dog.')
    pdf.showPage()
pdf.save()
pdf=canvas.Canvas('images.pdf',pagesize=(800,600)); pdf.setTitle('Image Heavy Document')
for i in range(24):
    im=Image.effect_noise((1600,1200),80).convert('RGB'); ImageDraw.Draw(im).text((80,80),f'Picture {i+1}',fill='white',font_size=120)
    b=io.BytesIO(); im.save(b,'JPEG',quality=80); pdf.drawImage(ImageReader(b),0,0,800,600); pdf.showPage()
pdf.save()

# EPUB with contents, a picture, a footnote link and enough text to turn pages.
def chapter(n,body): return f'<?xml version="1.0" encoding="utf-8"?><html xmlns="http://www.w3.org/1999/xhtml"><head><title>Chapter {n}</title></head><body><h1 id="top">Chapter {n}</h1>{body}</body></html>'
words=lambda n: ''.join(f'<p>Chapter {n}, paragraph {i}: a reader turns the page and the story goes on, line after line, until the lamp burns low.</p>' for i in range(1,31))
epub=zipfile.ZipFile('sample.epub','w',zipfile.ZIP_DEFLATED)
epub.writestr('mimetype','application/epub+zip',zipfile.ZIP_STORED)
epub.writestr('META-INF/container.xml','<?xml version="1.0"?><container version="1.0" xmlns="urn:oasis:names:tc:opendocument:xmlns:container"><rootfiles><rootfile full-path="OEBPS/book.opf" media-type="application/oebps-package+xml"/></rootfiles></container>')
epub.writestr('OEBPS/cover.jpg',png('Rubrium',(21,20,23),fmt='JPEG'))
epub.writestr('OEBPS/c1.xhtml',chapter(1,'<p><img src="cover.jpg" alt=""/></p><p>See the <a href="c3.xhtml#note">note</a>.</p>'+words(1)))
epub.writestr('OEBPS/c2.xhtml',chapter(2,words(2)))
epub.writestr('OEBPS/c3.xhtml',chapter(3,words(3)+'<p id="note">Note: the end.</p>'))
epub.writestr('OEBPS/nav.xhtml','<?xml version="1.0" encoding="utf-8"?><html xmlns="http://www.w3.org/1999/xhtml" xmlns:epub="http://www.idpf.org/2007/ops"><head><title>Contents</title></head><body><nav epub:type="toc"><ol>'+''.join(f'<li><a href="c{n}.xhtml">Chapter {n}</a></li>' for n in (1,2,3))+'</ol></nav></body></html>')
epub.writestr('OEBPS/toc.ncx','<?xml version="1.0" encoding="utf-8"?><ncx xmlns="http://www.daisy.org/z3986/2005/ncx/" version="2005-1"><head/><docTitle><text>Rubrium Sampler</text></docTitle><navMap>'+''.join(f'<navPoint id="n{n}" playOrder="{n}"><navLabel><text>Chapter {n}</text></navLabel><content src="c{n}.xhtml"/></navPoint>' for n in (1,2,3))+'</navMap></ncx>')
epub.writestr('OEBPS/book.opf','<?xml version="1.0" encoding="utf-8"?><package xmlns="http://www.idpf.org/2007/opf" version="3.0" unique-identifier="id"><metadata xmlns:dc="http://purl.org/dc/elements/1.1/"><dc:identifier id="id">urn:isbn:9780306406157</dc:identifier><dc:title>Rubrium Sampler</dc:title><dc:creator>Anna Reader</dc:creator><dc:language>en</dc:language><meta property="dcterms:modified">2026-01-01T00:00:00Z</meta></metadata><manifest><item id="nav" href="nav.xhtml" media-type="application/xhtml+xml" properties="nav"/><item id="ncx" href="toc.ncx" media-type="application/x-dtbncx+xml"/><item id="cover" href="cover.jpg" media-type="image/jpeg" properties="cover-image"/>'+''.join(f'<item id="c{n}" href="c{n}.xhtml" media-type="application/xhtml+xml"/>' for n in (1,2,3))+'</manifest><spine toc="ncx">'+''.join(f'<itemref idref="c{n}"/>' for n in (1,2,3))+'</spine></package>')
epub.close()
