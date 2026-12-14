# make_pdf_font.py | 2026-12-14
# KierO by Tomasz Ortyl / Kreatywny Tomek
# Generuje codea/PdfFont.lua: wycinek Liberation Sans (SIL OFL 1.1) do osadzenia
# w PDF rozliczenia (łacinka, litery bałtyckie/rumuńskie/tureckie, cyrylica)
# oraz tabelę unicode -> glif + szerokość (jednostki 1/1000 em).
# Uruchom: python3 tools/make_pdf_font.py /sciezka/LiberationSans-Regular.ttf
import sys, base64, io
from fontTools.ttLib import TTFont
from fontTools import subset

src = sys.argv[1] if len(sys.argv) > 1 else '/usr/share/fonts/truetype/liberation/LiberationSans-Regular.ttf'
out = sys.argv[2] if len(sys.argv) > 2 else __file__.rsplit('/', 2)[0] + '/codea/PdfFont.lua'
uni = list(range(0x20, 0x7F)) + list(range(0xA0, 0x180)) + list(range(0x218, 0x21C)) \
    + list(range(0x400, 0x460)) + [0x490, 0x491] + list(range(0x2010, 0x2027)) \
    + [0x2030, 0x2039, 0x203A, 0x20AC, 0x20B4, 0x2116, 0x2122, 0x2212]
opts = subset.Options()
opts.name_IDs = ['*']; opts.notdef_outline = True; opts.layout_features = []
opts.hinting = False; opts.glyph_names = False; opts.drop_tables += ['FFTM', 'GPOS', 'GSUB', 'GDEF', 'kern']
font = TTFont(src)
s = subset.Subsetter(opts); s.populate(unicodes=uni); s.subset(font)
buf = io.BytesIO(); font.save(buf); data = buf.getvalue()
font = TTFont(io.BytesIO(data))
upm = font['head'].unitsPerEm
order = font.getGlyphOrder()
cmap = font.getBestCmap()
hmtx = font['hmtx']
rows = []
for cp in sorted(cmap):
    gid = order.index(cmap[cp])
    width = round(hmtx[cmap[cp]][0] * 1000 / upm)
    rows.append('%x:%x:%x' % (cp, gid, width))
b64 = base64.b64encode(data).decode()
lines = [b64[i:i + 120] for i in range(0, len(b64), 120)]
with open(out, 'w') as f:
    f.write('-- PdfFont.lua | 2026-12-14\n-- KierO by Tomasz Ortyl / Kreatywny Tomek\n')
    f.write('-- Wycinek Liberation Sans 2.1.5 do PDF (Digitized data (c) 2010 Google Corporation,\n')
    f.write('-- (c) 2012 Red Hat, Inc.; SIL Open Font License 1.1). Plik generuje tools/make_pdf_font.py.\n')
    f.write('-- PDF_FONT.metrics: "unicode:glif:szerokosc" szesnastkowo; PDF_FONT.data: base64.\n')
    f.write('PDF_FONT = {\n    name = "LiberationSans",\n')
    f.write('    ascent = %d, descent = %d, capHeight = %d,\n' % (
        round(font['hhea'].ascent * 1000 / upm), round(font['hhea'].descent * 1000 / upm),
        round(getattr(font['OS/2'], 'sCapHeight', 0) * 1000 / upm or 729)))
    f.write('    bbox = "%d %d %d %d",\n' % tuple(round(v * 1000 / upm) for v in (
        font['head'].xMin, font['head'].yMin, font['head'].xMax, font['head'].yMax)))
    f.write('    metrics = "' + ' '.join(rows) + '",\n')
    f.write('    data = table.concat({\n')
    for l in lines: f.write('        "%s",\n' % l)
    f.write('    }),\n}\n')
print(out, len(data), 'bytes font,', len(rows), 'chars')
