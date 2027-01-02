"""Enciende el primer simulador que coincida con MODELOS y deja su código en la
variable SIMULADOR. Lo usa .github/workflows/ios.yml.

MODELOS: nombres por orden de preferencia, separados por |.
En ellos, .* vale por cualquier texto.
"""
import json, os, re, subprocess, sys

runtimes = json.loads(subprocess.check_output(['xcrun', 'simctl', 'list', 'devices', 'available', '-j']))['devices']


def version(name):
    return tuple(int(n) for n in re.findall(r'\d+', name.rsplit('iOS', 1)[-1]))


ios = sorted((r for r in runtimes if '.iOS-' in r), key=version, reverse=True)
for model in os.environ['MODELOS'].split('|'):
    pattern = '.*'.join(re.escape(part) for part in model.split('.*'))
    for runtime in ios:
        for device in runtimes[runtime]:
            if re.fullmatch(pattern, device['name']):
                print(device['name'], runtime, device['udid'])
                subprocess.check_call(['xcrun', 'simctl', 'bootstatus', device['udid'], '-b'])
                with open(os.environ['GITHUB_ENV'], 'a') as f:
                    f.write(f"SIMULADOR={device['udid']}\n")
                sys.exit()
sys.exit('No hay un simulador para ' + os.environ['MODELOS'] + '\n' +
         '\n'.join(d['name'] for r in ios for d in runtimes[r]))
