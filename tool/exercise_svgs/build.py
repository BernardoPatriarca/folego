"""Gera assets/exercises/*.svg e uma folha de contato para conferência.

Uso: python3 tool/exercise_svgs/build.py [pasta_da_folha_de_contato]
"""
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))

import poses_extra  # noqa: E402,F401  (registra os extras)
from poses import REGISTRY  # noqa: E402

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
OUT = os.path.join(ROOT, 'assets', 'exercises')


def main():
    os.makedirs(OUT, exist_ok=True)
    for f in os.listdir(OUT):
        if f.endswith('.svg'):
            os.remove(os.path.join(OUT, f))
    for key, fn in REGISTRY.items():
        with open(os.path.join(OUT, key + '.svg'), 'w') as fh:
            fh.write(fn().svg())
    print(f'{len(REGISTRY)} pictogramas em {OUT}')

    if len(sys.argv) > 1:
        sheet = sys.argv[1]
        cells = ''.join(
            f'<figure><div class="pic"><img src="file://{OUT}/{k}.svg"></div>'
            f'<figcaption>{k}</figcaption></figure>' for k in REGISTRY)
        html = f'''<html><head><style>
body {{ background:#12161C; color:#A9B3BF; font:11px sans-serif; margin:12px;
  display:grid; grid-template-columns:repeat(8, 150px); gap:10px; }}
figure {{ margin:0; }}
.pic {{ width:150px; height:150px; background:#2A333F; border-radius:30px;
  overflow:hidden; }}
img {{ width:150px; height:150px; }}
figcaption {{ margin-top:3px; text-align:center; }}
</style></head><body>{cells}</body></html>'''
        with open(sheet, 'w') as fh:
            fh.write(html)
        print('folha:', sheet)


if __name__ == '__main__':
    main()
