"""Troca as cores dos pictogramas de assets/exercises/ para a paleta nova.

Uso (na raiz do projeto):  python3 design/tools/recolorir_pictogramas.py
Rodar uma vez só; é idempotente (cores já trocadas não casam com o mapa).
"""
import pathlib, re, sys

MAPA = {
    '#C6F432': '#A9D2F5',  # músculo trabalhado: limão -> ar
    '#7E9628': '#5F8FBF',  # sombra do músculo: limão escuro -> ar escuro
    '#FF8A3D': '#F27C4A',  # destaque/equipamento: laranja -> brasa
    '#A9B3BF': '#98A2AE',  # corpo
    '#56657A': '#5F6873',  # corpo (lado de trás)
    '#3E4A59': '#353B45',  # aparelho
    '#323C49': '#272C34',  # chão
}

pasta = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else 'assets/exercises')
total = 0
for f in sorted(pasta.glob('*.svg')):
    txt = f.read_text(encoding='utf-8')
    novo = re.sub('|'.join(MAPA), lambda m: MAPA[m.group(0).upper()], txt, flags=re.I)
    if novo != txt:
        f.write_text(novo, encoding='utf-8')
        total += 1
print(f'{total} pictogramas atualizados em {pasta}')
