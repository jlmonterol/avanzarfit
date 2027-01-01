"""Genera assets/concepts/{es,en}/*.svg a partir de dibujos.js.

Uso: python tool/concept_art/generar.py, y abre http://127.0.0.1:8143 en un
navegador: la página dibuja todo, lo guarda y muestra los textos sin traducir.
"""
import http.server, json, os, re

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, '..', '..', 'assets', 'concepts')
PAGE = """<!doctype html><meta charset="utf-8"><style>body{--bg:#F4F8F0;--ink:#1A2B1E;--soft:#52604F;--blob:#DBEBD5;--line:#8FB588;--floor:#B4D6AC;--acc:#2F6D38;--onacc:#fff;--ok:#1F7A3A;font-family:Roboto,sans-serif}
#g{display:grid;grid-template-columns:repeat(4,1fr);gap:8px}svg{background:var(--bg)}</style><p id="m"></p><div id="g"></div><script src="dibujos.js"></script><script>
const out={};for(LANG of['es','en'])for(const k in D)out[LANG+'/'+k]=card(k);
document.getElementById('g').innerHTML=Object.values(out).join('');
fetch('/',{method:'POST',body:JSON.stringify(out)}).then(r=>r.text()).then(t=>document.getElementById('m').textContent=t+' Sin traducir: '+[...FALTAN].join(' | '))</script>"""


class Handler(http.server.BaseHTTPRequestHandler):
    def _send(self, text, kind):
        self.send_response(200)
        self.send_header('Content-Type', kind + '; charset=utf-8')
        self.end_headers()
        self.wfile.write(text.encode())

    def do_GET(self):
        if self.path == '/dibujos.js':
            self._send(open(os.path.join(HERE, 'dibujos.js'), encoding='utf-8').read(), 'text/javascript')
        else:
            self._send(PAGE, 'text/html')

    def do_POST(self):
        data = json.loads(self.rfile.read(int(self.headers['Content-Length'])))
        for name, svg in data.items():
            if not re.fullmatch(r'(es|en)/[a-z_]+', name):
                continue
            path = os.path.join(OUT, name + '.svg')
            os.makedirs(os.path.dirname(path), exist_ok=True)
            # Dos decimales bastan y ahorra espacio. Solo dentro de las
            # etiquetas: en los textos, "2.000 kcal" quedaría "2 kcal".
            svg = re.sub(r'<[^>]*>', lambda tag: re.sub(
                r'-?\d+\.\d{2,}', lambda m: f'{float(m[0]):.2f}'.rstrip('0').rstrip('.'), tag[0]), svg)
            open(path, 'w', encoding='utf-8', newline='\n').write(svg + '\n')
        self._send(f'{len(data)} dibujos guardados.', 'text/plain')

    def log_message(self, *args):
        pass


if __name__ == '__main__':
    print('Abre http://127.0.0.1:8143')
    http.server.ThreadingHTTPServer(('127.0.0.1', 8143), Handler).serve_forever()
