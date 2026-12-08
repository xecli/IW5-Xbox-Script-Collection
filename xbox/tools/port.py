# Mechanical part of the port of Resxt's Plutonium IW5 scripts to CodXe mods (MW3 Xbox 360 TU24).
# Reads the original .gsc files as text (they are never run), applies the edits listed in mods.py and writes
# <mod>/source/scripts/<name>.gsc. The scripts that were rewritten or finished by hand (the menu, the map vote)
# are not produced here; they live only in their mod's source folder.
#
# Usage: python -I port.py <Plutonium-IW5-Scripts folder> <xbox folder>
#
# Three kinds of edit:
#  1. Names. gsc-tool 1.4.10 does not know every name the stock scripts use: an unknown name in the stock
#     scripts is a number (shown as _id_XXXX). A port that spelled such a name out would compile, but it would
#     read a different field, or call a function the game does not have. NAMES maps each one to its number;
#     they were found by reading the game's own scripts (common_mp and patch_mp of TU24).
#  2. Per file edits from mods.py: exact text replaced by other text. An edit that no longer matches stops
#     the run.
#  3. A header with the origin, the credit and the list of changes.
import os, re, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import mods

# PC name -> (kind, Xbox name). kind f = function (calls and ::references), m = field (after a dot).
NAMES = {
    '_hasperk': ('f', '_id_27AF'),
    '_unsetperk': ('f', '_id_282E'),
    'killshouldaddtokillstreak': ('f', '_id_2CCE'),
    'iskillstreakweapon': ('f', '_id_2829'),
    'playsoundonplayers': ('f', '_id_2D68'),
    'isroundbased': ('f', '_id_26EC'),
    'iscacprimaryweapon': ('f', '_id_2827'),
    'giveloadout': ('f', '_id_2A52'),
    'clearkillstreaks': ('f', '_id_2DD6'),
    'notifymessage': ('f', '_id_0EBE'),
    'nukeslowmo': ('f', '_id_30F7'),
    'nuke_empjam': ('f', '_id_30FC'),
    'nukeeffect': ('f', '_id_30F5'),
    'teambased': ('m', '_id_26D9'),
    'streakname': ('m', '_id_28FB'),
    'guid': ('m', '_id_192B'),
    'finalkillcam_winner': ('m', '_id_2CFE'),
    'iconname': ('m', '_id_0EB9'),
    'teamtweaks': ('m', '_id_2706'),
    'killcam': ('m', '_id_2B9B'),
    'autoassign': ('m', '_id_2AD5'),
    'c4death': ('m', '_id_17AC'),
    'blockweapondrops': ('m', '_id_2836'),
}


WRAP = {
    'replacefunc': '// port: replacefunc of CodXe is script function 0x9E; gsc-tool has no name for it.\n'
                   'replacefunc( old, new )\n{\n    return _func_09E( old, new );\n}',
    'cmdexec': '// port: cmdexec of CodXe is script function 0x9C; gsc-tool has no name for it.\n'
               'cmdexec( command )\n{\n    return _func_09C( command );\n}',
}


def apply_names(text, used):
    def defined_here(name):
        return re.search(r'(?im)^' + re.escape(name) + r'[ \t]*\(', text) is not None

    for pc, (kind, xb) in NAMES.items():
        if kind == 'f':
            if defined_here(pc):
                continue
            pat = re.compile(r'(?i)(?<![\w.])' + re.escape(pc) + r'(?=[ \t]*\()|(?<=::)' + re.escape(pc) + r'\b')
        else:
            pat = re.compile(r'(?i)(?<=\.)' + re.escape(pc) + r'\b')

        def rep(m, pc=pc, xb=xb):
            used[m.group(0)] = xb
            return xb

        text = pat.sub(rep, text)
    return text


def strip_missing_weapons(text, notes):
    # iw5_cheytac (Intervention) and iw5_ak74u are weapons Plutonium added; the console game has neither.
    n = 0
    for w in ('cheytac', 'ak74u'):
        for pat in (r'"iw5_%s[a-z0-9_]*",[ \t]*' % w, r',[ \t]*"iw5_%s[a-z0-9_]*"' % w):
            text, k = re.subn(pat, '', text)
            n += k
    if n:
        notes.append('%d list entries for the Intervention (iw5_cheytac) and the AK-74u (iw5_ak74u) removed: '
                     'Plutonium added those weapons, the console game does not have them.' % n)
    return text


def port(src_root, out_root):
    for mod in mods.MODS:
        for s in mod.get('scripts', []):
            if s.get('hand') or s.get('kept'):
                continue
            text = open(os.path.join(src_root, s['src']), encoding='utf-8').read().replace('\r\n', '\n')
            notes = list(s.get('notes', []))
            for e in s.get('edits', []):
                if e[0] == 're' and len(e) == 3:
                    text, k = re.subn(e[1], lambda m, r=e[2]: r, text)
                    if not k:
                        raise SystemExit('%s: edit no longer matches: %r' % (s['src'], e[1][:60]))
                    continue
                old, new = e
                if old not in text:
                    raise SystemExit('%s: edit no longer matches: %r' % (s['src'], old[:60]))
                text = text.replace(old, new)
            if mod['mod'] in mods.AUTOCLASS:
                code = mods.AUTOCLASS_CODE
                if s.get('class_rules_gate'):
                    for g_old, g_new in mods.AUTOCLASS_GATE:
                        if code.count(g_old) != 1:
                            raise SystemExit(s['src'] + ': class rules gate does not match: ' + g_old.strip()[:50])
                        code = code.replace(g_old, g_new)
                if re.search(r'(?im)^main[ \t]*\(', text):
                    # the script has its own main(): call the starter from it instead of adding a second main()
                    text, k = re.subn(r'(?im)^(main[ \t]*\([ \t]*\)[ \t]*\n\{[ \t]*\n)',
                                      lambda m: m.group(1) + '\tAutoClassStart(); // port: see the end of the file\n',
                                      text, count=1)
                    if k != 1 or '\nMain()\n' not in code:
                        raise SystemExit(s['src'] + ': could not hook AutoClassStart into main()')
                    code = code.replace('\nMain()\n', '\nAutoClassStart()\n').replace(
                        '// CodXe calls main() before init(), at every map start and round.',
                        '// Called from the script\'s main(), which CodXe runs at every map start and round.')
                text = text.rstrip() + '\n\n' + code + '\n'
                notes.append(mods.AUTOCLASS_NOTE)
            if s.get('append'):
                text = text.rstrip() + '\n\n' + s['append'] + '\n'
            if not s.get('keep_weapons'):
                text = strip_missing_weapons(text, notes)
            used = {}
            text = apply_names(text, used)
            if used:
                notes.append('Stock names gsc-tool does not know, written as their numbers: ' + ', '.join(
                    '%s = %s' % (k, v) for k, v in sorted(used.items(), key=lambda kv: kv[0].lower())) + '.')
            if not re.search(r'(?im)^main[ \t]*\(', text):
                notes.append('CodXe calls main() and then init(); this script only has init(), as on Plutonium.')
            uses = [n for n in ('replacefunc', 'cmdexec') if re.search(r'(?i)(?<![.\w])' + n + r'[ \t]*[(]', text)]
            for n in uses:
                text = text.rstrip() + '\n\n' + WRAP[n] + '\n'
            if uses:
                notes.insert(0, 'Uses ' + ' and '.join(uses) + ', which CodXe has from IW5 v1.0.0 on, through '
                             'the wrapper' + ('s' if len(uses) > 1 else '') + ' at the end of the file.')
            head = ['// Port for CodXe (Modern Warfare 3, Xbox 360, TU24) of ' + s['src'].replace(os.sep, '/'),
                    '// from Plutonium-IW5-Scripts by Resxt: https://github.com/Resxt/Plutonium-IW5-Scripts (commit '
                    + mods.COMMIT[:7] + ')',
                    '// The original repository has no license file.',
                    '// All credit for the script goes to Resxt. Script file scripts/%s of the mod %s.' % (
                        s['name'], mod['mod']),
                    '// Lines marked "port:" are additions of the port, not the code of the author.',
                    '//', '// Changes in the port:']
            for n in notes:
                head.append('// - ' + n)
            if not notes:
                head.append('// - none')
            d = os.path.join(out_root, mod['mod'], 'source', 'scripts')
            os.makedirs(d, exist_ok=True)
            with open(os.path.join(d, s['name'] + '.gsc'), 'w', encoding='utf-8', newline='\n') as o:
                o.write('\n'.join(head) + '\n\n' + text.rstrip() + '\n')


if __name__ == '__main__':
    port(sys.argv[1], sys.argv[2])
