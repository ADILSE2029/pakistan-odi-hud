"""Read-only PE string-reference inspection for UI asset interoperability.

Writes only local research notes under ignored game/. Never patches or runs
the game, attaches to a process, or changes any game file.
"""
import json, re, struct, sys, types, sysconfig, importlib.util
from pathlib import Path

root = Path(__file__).resolve().parent
tooling = root.parent / 'ct2025-main-menu/.tooling/python'
sys.path.insert(0, str(tooling))
# Capstone 5.0.1's loader still imports two packaging helpers removed from
# Python 3.14. Supply only their path lookup functions, without modifying it.
if importlib.util.find_spec('distutils') is None:
    compat = types.ModuleType('distutils')
    compat.sysconfig = types.ModuleType('distutils.sysconfig')
    compat.sysconfig.get_python_lib = lambda: sysconfig.get_path('purelib')
    sys.modules['distutils'] = compat
    sys.modules['distutils.sysconfig'] = compat.sysconfig
if importlib.util.find_spec('pkg_resources') is None:
    resources = types.ModuleType('pkg_resources')
    resources.resource_filename = lambda package, part: str(tooling / package / part)
    sys.modules['pkg_resources'] = resources
from capstone import Cs, CS_ARCH_X86, CS_MODE_64
from capstone.x86 import X86_OP_MEM, X86_REG_RIP
exe = Path('E:/Games/Cricket 26 The Official Game of the Ashes/cricket26.exe')
data = exe.read_bytes()
pe = struct.unpack_from('<I', data, 0x3c)[0]
count = struct.unpack_from('<H', data, pe + 6)[0]
optional_size = struct.unpack_from('<H', data, pe + 20)[0]
image_base = struct.unpack_from('<Q', data, pe + 24 + 24)[0]
sections = []
for i in range(count):
    offset = pe + 24 + optional_size + i * 40
    name = data[offset:offset+8].rstrip(b'\0').decode()
    virtual_size, rva, raw_size, raw = struct.unpack_from('<IIII', data, offset + 8)
    sections.append((name, rva, raw_size, raw))

def va(offset):
    for name, rva, size, raw in sections:
        if raw <= offset < raw + size:
            return image_base + rva + offset - raw
    raise ValueError(offset)

targets = {}
for value in [b'renderThumbnail', b'paRenderer::RenderThumbnail - ReleaseTag', b'playerModelThumbnailRender']:
    positions = [m.start() for m in re.finditer(re.escape(value) + b'\0', data)]
    for position in positions:
        targets[va(position)] = value.decode()
hits = []
for match in re.finditer(rb'[\x48\x4c]\x8d[\x05\x0d\x15\x1d\x25\x2d\x35\x3d]....', data, flags=re.DOTALL):
    try:
        address = va(match.start())
    except ValueError:
        continue
    target = address + 7 + struct.unpack_from('<i', data, match.start()+3)[0]
    if target in targets:
        hits.append((targets[target], hex(address)))
out = root / 'game/portrait-renderer-research'
out.mkdir(exist_ok=True)
(out / 'references.json').write_text(json.dumps(hits, indent=2))
print(json.dumps(hits))
def file_offset(address):
    for name, rva, size, raw in sections:
        if image_base + rva <= address < image_base + rva + size:
            return raw + address - image_base - rva
    raise ValueError(address)

exception_rva, exception_size = struct.unpack_from('<II', data, pe + 24 + 112 + 3 * 8)
exception_offset = file_offset(image_base + exception_rva)
functions = [struct.unpack_from('<III', data, exception_offset + i) for i in range(0, exception_size, 12)]
decoder = Cs(CS_ARCH_X86, CS_MODE_64)
decoder.detail = True
seen = set()
for label, address in hits + [('Lua thumbnail binding', '0x141148f10'), ('argument conversion', '0x14114a380'), ('argument types', '0x14114a540')]:
    addr = int(address, 16)
    bounds = next(((image_base+b, image_base+e) for b,e,u in functions if image_base+b <= addr < image_base+e), None)
    if bounds is None or bounds in seen:
        continue
    # MSVC chained unwind records may cover only the first block of a function.
    if addr == 0x140f1af80:
        bounds = (addr, 0x140f1b110)
    if addr == 0x140f1a740:
        bounds = (addr, 0x140f1aee0)
    seen.add(bounds)
    begin, end = bounds
    text = []
    for instruction in decoder.disasm(data[file_offset(begin):file_offset(end)], begin):
        notes = []
        for operand in instruction.operands:
            if operand.type == X86_OP_MEM and operand.mem.base == X86_REG_RIP:
                value = instruction.address + instruction.size + operand.mem.disp
                try:
                    offset = file_offset(value)
                    value_bytes = data[offset:offset+160].split(b'\0', 1)[0]
                    if value_bytes and all(32 <= b < 127 for b in value_bytes):
                        notes.append(repr(value_bytes.decode()))
                except ValueError:
                    pass
        text.append(f'{instruction.address:x}: {instruction.mnemonic:8} {instruction.op_str:50}' + (' ; ' + ', '.join(notes) if notes else ''))
    (out / (hex(begin) + '.asm.txt')).write_text('\n'.join(text))
print('Read-only provider functions:', len(seen))

print('Native Lua argument descriptors:')
start=0x14114a540;end=0x14114a78d
last=None
for ins in decoder.disasm(data[file_offset(start):file_offset(end)], start):
    if ins.mnemonic=='lea' and ins.op_str.startswith('rdx, [rip'):
        mem=ins.operands[1].mem;last=ins.address+ins.size+mem.disp
    if ins.mnemonic=='mov' and ins.op_str.startswith('r8d,') and last:
        arg=ins.operands[1].imm
        try:
            base=file_offset(last); info=[]
            for off in range(0,96,8):
                ptr=struct.unpack_from('<Q',data,base+off)[0]
                try:
                    raw=data[file_offset(ptr):file_offset(ptr)+120].split(b'\0',1)[0]
                    if raw and all(32<=b<127 for b in raw):info.append((off,raw.decode()))
                except ValueError:pass
            print(arg,hex(last),info)
        except ValueError:pass

descriptor=0x141e5f460
for match in re.finditer(rb'[\x48\x4c]\x8d[\x05\x0d\x15\x1d\x25\x2d\x35\x3d]....',data,flags=re.DOTALL):
    try: address=va(match.start())
    except ValueError:continue
    target=address+7+struct.unpack_from('<i',data,match.start()+3)[0]
    if target!=descriptor:continue
    bounds=next(((image_base+b,image_base+e) for b,e,u in functions if image_base+b<=address<image_base+e),None)
    if not bounds:continue
    begin,end=bounds
    strings=[]
    for ins in decoder.disasm(data[file_offset(begin):file_offset(min(end,begin+10000))],begin):
        for operand in ins.operands:
            if operand.type==X86_OP_MEM and operand.mem.base==X86_REG_RIP:
                ptr=ins.address+ins.size+operand.mem.disp
                try:
                    raw=data[file_offset(ptr):file_offset(ptr)+120].split(b'\0',1)[0]
                    if raw and all(32<=b<127 for b in raw):strings.append(raw.decode())
                except ValueError:pass
    if strings: print('arg8 descriptor context',hex(address),strings[:18])
