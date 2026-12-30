"""Export existing game imagery for local inspection; never modify game assets."""
from pathlib import Path
import json, os, subprocess, sys
from PIL import Image

ROOT = Path(__file__).resolve().parent
workspace = Path(os.environ['LOCALAPPDATA']) / 'Extra Cover/Pack Studio/workspace'
engine = Path(os.environ['LOCALAPPDATA']) / 'Programs/Pack Studio/resources/server/engine/C26Customizer.Cli.exe'
index = {line.split('\t', 1)[1]: int(line.split('\t', 1)[0])
         for line in (workspace / '.cache/paths.tsv').read_text().splitlines() if '\t' in line and line.split('\t', 1)[0].isdigit()}
process = subprocess.Popen([str(engine), 'serve'], stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
sequence = 0

def request(payload):
    global sequence
    sequence += 1
    payload['id'] = sequence
    process.stdin.write(json.dumps(payload) + '\n')
    process.stdin.flush()
    while True:
        line = process.stdout.readline()
        if not line:
            raise RuntimeError('Read-only image extraction engine closed')
        reply = json.loads(line)
        if reply.get('id') == sequence and reply.get('type') == 'result':
            if not reply.get('ok'):
                raise RuntimeError(str(reply))
            return reply

sources = {
 'pakistan': 'noesis/workspace/images/club_logos/small/i_pakistan.pc',
 'sri-lanka': 'noesis/workspace/images/club_logos/small/i_srilanka.pc'
}
target = ROOT / 'game/preview-badges'
target.mkdir(parents=True, exist_ok=True)
items = []
cached = {item['name']: item for item in json.loads((target / 'sources.json').read_text())} if (target / 'sources.json').exists() else {}
try:
    request({'cmd': 'open', 'blobset': r'E:\Games\Cricket 26 The Official Game of the Ashes\data\data-0.blobset.pc', 'mapping': str(workspace / '.cache/data-0.blobset.pc.mapping')})
    for name, source in sources.items():
        if cached.get(name, {}).get('source') == source and (target / (name + '.png')).exists():
            items.append(cached[name])
            print(name, 'reusing verified local PNG', flush=True)
            continue
        dds = target / (name + '.dds')
        reply = request({'cmd': 'read-texture', 'index': index[source], 'out': str(dds)})
        actual = reply.get('assetPath', '').lower()
        actual_normalised = actual.removeprefix('convant2-temp-intermediate/').removesuffix('.badds')
        if actual_normalised.removesuffix('.pc') != source.removesuffix('.pc'):
            raise RuntimeError('Stale catalog index: requested ' + source + ', read ' + actual)
        with Image.open(dds) as image:
            image.save(target / (name + '.png'))
            size = list(image.size)
        entry = {'name': name, 'source': source, 'uri': source.removeprefix('noesis/workspace/').removesuffix('.pc') + '.png', 'size': size}
        items.append(entry)
        print(name, size, 'PNG exported', flush=True)
finally:
    process.stdin.close()
    process.wait(timeout=10)
(target / 'sources.json').write_text(json.dumps(items, indent=2), encoding='utf-8')
