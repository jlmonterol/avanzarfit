"""Recorre la app en el simulador SIMULADOR y guarda la salida en registro.txt.
Lo usa .github/workflows/ios.yml, después de compilar para el simulador.

A veces el simulador se queda sin responder y la herramienta de Flutter espera
para siempre. Si pasa, guarda lo que se ve, lo reinicia y prueba una vez más.
Una prueba que falla de verdad no se repite.
"""
import os, signal, subprocess, sys

LIMIT = int(os.environ.get('LIMITE_S', 900))  # Lo normal son unos 6 minutos.
ATTEMPTS = 2
APP = 'com.jlavanzarfit.app'
device = os.environ['SIMULADOR']
shots = os.environ['SHOTS']


def simctl(*args):
    try:
        subprocess.run(['xcrun', 'simctl', *args], timeout=240)
    except subprocess.TimeoutExpired:
        print('simctl no respondió:', *args, flush=True)


def drive(log):
    """Código de salida, o None si se pasó del límite."""
    with open(log, 'wb') as out, open(log, 'rb') as tail:
        process = subprocess.Popen(
            ['flutter', 'drive', '--driver=test_driver/integration_test.dart',
             '--target=integration_test/app_test.dart',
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
for attempt in range(1, ATTEMPTS + 1):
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
