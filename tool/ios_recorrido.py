"""Recorre la app en el simulador SIMULADOR y guarda la salida en registro.txt.
Lo usan los flujos de .github/workflows, después de compilar para el simulador
la prueba de la variable PRUEBA (por defecto, el recorrido completo).

A veces el simulador se queda sin responder y la herramienta de Flutter espera
para siempre. Si pasa, guarda lo que se ve, lo reinicia y prueba una vez más.
Una prueba que falla de verdad no se repite.

Con PUERTO_CAPTURAS, la app pide cada captura a este programa y espera: la toma
el simulador completo, con la barra de estado, como se ve en el iPhone.
"""
import http.server, os, re, signal, subprocess, sys, threading

LIMIT = int(os.environ.get('LIMITE_S', 900))  # Lo normal son unos 6 minutos.
ATTEMPTS = 2
TARGET = os.environ.get('PRUEBA', 'integration_test/app_test.dart')
APP = 'com.jlavanzarfit.app'
device = os.environ['SIMULADOR']
shots = os.environ['SHOTS']
port = os.environ.get('PUERTO_CAPTURAS')


def simctl(*args):
    try:
        subprocess.run(['xcrun', 'simctl', *args], timeout=240)
    except subprocess.TimeoutExpired:
        print('simctl no respondió:', *args, flush=True)


class Capturas(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        ok = False
        if re.fullmatch(r'/(es|en)/\w+', self.path):
            file = f'{shots}{self.path}.png'
            os.makedirs(os.path.dirname(file), exist_ok=True)
            try:
                ok = subprocess.run(['xcrun', 'simctl', 'io', device, 'screenshot', '--type=png', file],
                                    timeout=60).returncode == 0
            except subprocess.TimeoutExpired:
                pass
        self.send_response(200 if ok else 500)
        self.send_header('Content-Length', '0')
        self.end_headers()


def drive(log):
    """Código de salida, o None si se pasó del límite."""
    with open(log, 'wb') as out, open(log, 'rb') as tail:
        process = subprocess.Popen(
            ['flutter', 'drive', '--driver=test_driver/integration_test.dart',
             f'--target={TARGET}',
             '--use-application-binary=build/ios/iphonesimulator/Runner.app', '-d', device],
            stdout=out, stderr=subprocess.STDOUT, start_new_session=True)
        waited, code = 0, None
        while code is None and waited < LIMIT:
            try:
                code = process.wait(timeout=5)
            except subprocess.TimeoutExpired:
                waited += 5
            sys.stdout.write(tail.read().decode('utf-8', 'replace'))
            sys.stdout.flush()
        if code is None:
            os.killpg(process.pid, signal.SIGKILL)
            process.wait()
        return code


os.makedirs(shots, exist_ok=True)
if port:
    server = http.server.ThreadingHTTPServer(('127.0.0.1', int(port)), Capturas)
    threading.Thread(target=server.serve_forever, daemon=True).start()
for attempt in range(1, ATTEMPTS + 1):
    if port:  # Se pierde al reiniciar el simulador.
        simctl('status_bar', device, 'override', '--time', '9:41', '--batteryState', 'charged',
               '--batteryLevel', '100', '--wifiBars', '3', '--cellularMode', 'active', '--cellularBars', '4')
    code = drive('registro.txt' if attempt == 1 else f'registro_{attempt}.txt')
    if code is not None:
        sys.exit(code)
    print(f'::warning::Intento {attempt}: el simulador no respondió en {LIMIT} s', flush=True)
    simctl('io', device, 'screenshot', f'{shots}/bloqueo_{attempt}.png')
    if attempt < ATTEMPTS:
        simctl('shutdown', device)
        simctl('bootstatus', device, '-b')
        simctl('uninstall', device, APP)
sys.exit('El simulador se bloqueó en todos los intentos.')
