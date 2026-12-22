import base64, io, zipfile, sys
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
<FictionBook xmlns="http://www.gribuser.ru/xml/fictionbook/2.0" xmlns:l="http://www.w3.org/1999/xlink"><description><title-info><genre>prose</genre><author><first-name>Anna</first-name><last-name>Reader</last-name></author><book-title>Образец FB2</book-title><coverpage><image l:href="#cover.png"/></coverpage><date>2020</date><lang>ru</lang></title-info><publish-info><publisher>Folium Press</publisher><year>2021</year><isbn>978-0-306-40615-7</isbn></publish-info></description>
<body><section><title><p>Chapter One</p></title>{paras}</section><section><title><p>Глава вторая</p></title><p>Привет, мир.</p>{paras}</section></body><binary id="cover.png" content-type="image/png">{img}</binary></FictionBook>''')
pic=png('RTF image',(20,90,70),(300,200)).hex()
open('sample.rtf','w',encoding='ascii').write(r'''{\rtf1\ansi\ansicpg1252\deff0{\fonttbl{\f0\froman Times New Roman;}{\f1\fswiss Arial;}}{\colortbl;\red200\green0\blue0;}{\info{\title RTF Sample}{\author Anna Reader}}
{\pard\qc\b\fs40 Folium RTF sample\par}
\pard Plain, {\b bold}, {\i italic}, {\ul underlined} and {\cf1 red text}. Caf\'e9 and \u8220?quotes\u8221? and \u1087?\u1088?\u1080?.\par
\pard\li720 Indented paragraph.\par
\trowd\cellx3000\cellx6000\intbl A1\cell B1\cell\row\trowd\cellx3000\cellx6000\intbl A2\cell B2\cell\row
\pard{\pict\pngblip\picwgoal4500\pichgoal3000 '''+pic+r'''}\par
\page Second page after a break.\par{\*\unknowngroup hidden text}}''')
open('sample.ps','w').write('''%!PS-Adobe-3.0
%%Pages: 2
/Times-Roman findfont 36 scalefont setfont 72 700 moveto (Folium PostScript sample) show
0.2 0.4 0.7 setrgbcolor 72 400 200 150 rectfill showpage
0 setgray /Helvetica findfont 24 scalefont setfont 72 700 moveto (Second page) show showpage
%%EOF
''')
open('corrupt.pdf','wb').write(b'%PDF-1.7\n'+b'\x00garbage'*50)
open('corrupt.epub','wb').write(b'PK\x03\x04broken')
