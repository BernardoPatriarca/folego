"""Poses dos exercícios. Cada função devolve um `Pic`.

A chave é o nome do exercício sem acentos (igual a `exerciseImageKey` no app).
"""
from core import (EQ, EQD, EQF, FL, FT, LIME, Pic, angle, lerp, polar, pt)

REGISTRY = {}


def ex(*keys):
    def wrap(fn):
        for k in keys:
            REGISTRY[k] = fn
        return fn
    return wrap


def variant(fn, **kw):
    return lambda: fn(**kw)


def register(key, fn, **kw):
    REGISTRY[key] = (lambda: fn(**kw))


# =====================================================================
# PEITO
# =====================================================================

def _lying_press(tool='barbell', incline=0, skull=False):
    """Deitado no banco (reto ou inclinado), empurrando para cima."""
    p = Pic()
    if incline == 0:
        p.bench(36, 150, 130)
        hip, sh = pt(112, 123), pt(64, 123)
        ank = pt(150, 177)
    else:
        # encosto inclinado + assento
        seat_hip = pt(118, 128)
        sh = polar(seat_hip, 180 + incline, 48)
        hip = seat_hip
        back_a = polar(polar(seat_hip, 180 + incline, -4), 90 + incline, 9)
        back_b = polar(back_a, 180 + incline, 62)
        p.bar_rect(back_a, back_b, 9)
        p.line([lerp(back_a, back_b, 0.5), (lerp(back_a, back_b, 0.5)[0], FL)], EQ, 4)
        p.rect(100, 136, 42, 8, fill=EQD)
        p.line([(128, 144), (128, FL)], EQ, 4)
        ank = pt(156, 177)
    if skull:
        wr = pt(sh[0] - 8, sh[1] - 34)
        j = p.side(hip, sh, wrist=wr, wrist2=wr, ankle=ank, ankle2=pt(ank[0] - 6, ank[1]), eb=1)
    else:
        wr = pt(sh[0] + 2, sh[1] - 50)
        j = p.side(hip, sh, wrist=wr, wrist2=pt(wr[0] - 2, wr[1] + 1),
                   ankle=ank, ankle2=pt(ank[0] - 6, ank[1]), eb=-1)
    w = j['wrist']
    if tool == 'barbell':
        p.plate(w)
    elif tool == 'dumbbell':
        p.dumbbell_end(w)
    elif tool == 'ez':
        p.plate(w, r=12)
    p.arrow([pt(w[0] + 24, w[1] + 26), pt(w[0] + 24, w[1] + 2)])
    return p


register('supino_reto', _lying_press, tool='barbell')
register('supino_com_halteres', _lying_press, tool='dumbbell')
register('supino_inclinado_com_halteres', _lying_press, tool='dumbbell', incline=35)
register('supino_inclinado_com_barra', _lying_press, tool='barbell', incline=35)
register('triceps_testa', _lying_press, tool='ez', skull=True)


def _seated_press_machine(up=0):
    """Máquina sentado: braços empurrando para a frente (up = inclinação)."""
    p = Pic()
    p.rect(54, 66, 12, 76, fill=EQD)            # encosto
    p.rect(54, 138, 52, 9, fill=EQD)            # assento
    p.line([(80, 147), (80, FL)], EQ, 4)
    hip, sh = pt(76, 132), pt(70, 84)
    wr = polar(sh, -up, 50)
    j = p.side(hip, sh, wrist=wr, wrist2=pt(wr[0] - 3, wr[1] + 2),
               ankle=pt(118, 177), ankle2=pt(112, 177), eb=1)
    w = j['wrist']
    p.handle(w, 90 - up)
    # braço da máquina
    pivot = pt(150, 40 if up else 60)
    p.line([w, pivot, (pivot[0], FL)], EQ, 4)
    p.circle(pivot, 5, fill=EQD, stroke=EQ, sw=2.5, layer='back')
    p.arrow([pt(w[0] - 4, w[1] + 20), polar(pt(w[0] - 4, w[1] + 20), -up, 22)])
    return p


register('supino_na_maquina', _seated_press_machine, up=0)
register('supino_inclinado_na_maquina', _seated_press_machine, up=35)


def _pushup(kind='normal', weighted=False):
    p = Pic()
    if kind == 'normal':
        sh, wr = pt(56, 128), pt(56, 179)
        ank = pt(170, 170)
    elif kind == 'incline':
        p.box(28, 72, 132)
        sh, wr = pt(52, 84), pt(52, 130)
        ank = pt(150, 174)
    elif kind == 'decline':
        p.box(150, 190, 140)
        sh, wr = pt(40, 128), pt(40, 179)
        ank = pt(160, 134)
    elif kind == 'diamond':
        sh, wr = pt(62, 128), pt(70, 179)
        ank = pt(172, 170)
    body = angle(ank, sh)
    hip = polar(ank, body, 74)
    sh = polar(hip, body, 48)
    j = p.side(hip, sh, wrist=wr, ankle=ank, foot=60 if kind != 'decline' else 30,
               eb=1)
    if weighted:
        mid = lerp(hip, sh, 0.5)
        c = polar(mid, body + 90, 11)
        p.bar_rect(polar(c, body, -16), polar(c, body, 16), 8, fill=EQF, layer='front')
    top = pt(sh[0] + 40, sh[1] - 46)
    p.arrow([top, pt(top[0], top[1] + 24)])
    return p


register('flexao', _pushup)
register('flexao_com_carga', _pushup, weighted=True)
register('flexao_inclinada_ou_de_joelhos', _pushup, kind='incline')
register('flexao_declinada', _pushup, kind='decline')
register('flexao_diamante', _pushup, kind='diamond')


@ex('crossover_de_baixo_para_cima')
def _crossover():
    p = Pic()
    p.stack(30)
    pul = pt(40, 168)
    p.pulley(pul)
    hip, sh = pt(104, 106), pt(108, 59)
    wr = pt(150, 50)
    j = p.side(hip, sh, wrist=wr, wrist2=pt(146, 54), ankle=pt(112, 178),
               ankle2=pt(90, 178), eb=1)
    p.cable(pul, j['wrist'])
    p.handle(j['wrist'], 90)
    p.arrow([pt(150, 106), pt(172, 84), pt(166, 58)])
    return p


# =====================================================================
# OMBROS
# =====================================================================

def _front_seated(p, cx=100):
    """Base sentada vista de frente (banco atrás do quadril)."""
    p.rect(cx - 34, 126, 68, 10, fill=EQD)
    p.line([(cx - 24, 136), (cx - 24, FL)], EQ, 4)
    p.line([(cx + 24, 136), (cx + 24, FL)], EQ, 4)


def _press_front(tool='barbell', machine=False, arnold=False):
    p = Pic()
    cx = 100
    if machine:
        for x in (52, 148):
            p.line([(x, 24), (x, FL)], EQ, 5)
    _front_seated(p, cx)
    if arnold:
        j = p.front_fig(cx, 122, 76, wr_r=pt(140, 30), wr_l=pt(96, 68),
                        an_r=pt(132, 178), eb=-1)
        p.dumbbell(j['wrist_r'], 0, size=0.8)
        p.dumbbell(j['wrist_l'], 90, size=0.8)
        p.arrow([pt(58, 92), pt(46, 64), pt(64, 42)])
        return p
    j = p.front_fig(cx, 122, 76, wr_r=pt(136, 30), an_r=pt(132, 178), eb=-1)
    wr, wl = j['wrist_r'], j['wrist_l']
    if tool == 'barbell':
        p.barbell_front(wr[1], 34, 166)
    elif tool == 'dumbbell':
        p.dumbbell(wr, 0, size=0.8)
        p.dumbbell(wl, 0, size=0.8)
    elif tool == 'machine':
        p.handle(wr, 90)
        p.handle(wl, 90)
        p.line([wl, (52, wl[1])], EQ, 4)
        p.line([wr, (148, wr[1])], EQ, 4)
    p.arrow([pt(cx + 56, 70), pt(cx + 56, 44)])
    return p


register('desenvolvimento', _press_front, tool='barbell')
register('desenvolvimento_com_halteres', _press_front, tool='dumbbell')
register('desenvolvimento_na_maquina', _press_front, tool='machine', machine=True)
register('arnold_press', _press_front, arnold=True)


def _lateral_raise(tool='dumbbell'):
    p = Pic()
    cx = 100
    if tool == 'machine':
        _front_seated(p, cx)
        j = p.front_fig(cx, 122, 76, wr_r=pt(150, 70), an_r=pt(132, 178), eb=1)
        for s in ('r', 'l'):
            e = j['elbow_' + s]
            p.rect(e[0] - 7, e[1] - 12, 14, 18, fill=EQD, layer='front')
        p.line([(30, 72), (30, FL)], EQ, 5)
        p.line([(170, 72), (170, FL)], EQ, 5)
        p.arrow([pt(160, 112), pt(178, 96), pt(176, 74)])
        return p
    if tool == 'cable':
        p.stack(22, top=60, w=18)
        pul = pt(30, 172)
        p.pulley(pul)
        j = p.front_fig(cx, 106, 58, wr_r=pt(150, 52), wr_l=pt(80, 104),
                        an_r=pt(114, 178), eb=1)
        p.cable(pul, j['wrist_r'])
        p.handle(j['wrist_r'], 90)
        p.arrow([pt(160, 96), pt(178, 80), pt(172, 54)])
        return p
    j = p.front_fig(cx, 106, 58, wr_r=pt(152, 54), an_r=pt(114, 178), eb=1)
    p.dumbbell(j['wrist_r'], 90, size=0.8)
    p.dumbbell(j['wrist_l'], 90, size=0.8)
    p.arrow([pt(164, 98), pt(184, 82), pt(178, 56)])
    p.arrow([pt(36, 98), pt(16, 82), pt(22, 56)])
    return p


register('elevacao_lateral', _lateral_raise)
register('elevacao_lateral_na_polia', _lateral_raise, tool='cable')
register('elevacao_lateral_na_maquina', _lateral_raise, tool='machine')


@ex('face_pull')
def _face_pull():
    p = Pic()
    p.stack(176)
    pul = pt(168, 56)
    p.pulley(pul)
    hip, sh = pt(92, 106), pt(88, 59)
    j = p.side(hip, sh, wrist=pt(110, 48), wrist2=pt(108, 50), ankle=pt(104, 178),
               ankle2=pt(80, 178), eb=1)
    p.cable(pul, j['wrist'])
    p.rope(j['wrist'], 0)
    p.arrow([pt(150, 72), pt(122, 72)])
    return p


@ex('crucifixo_invertido_com_halteres')
def _reverse_fly():
    p = Pic()
    cx = 100
    # inclinado à frente, visto de frente: tronco curto, cabeça baixa
    j = p.front_fig(cx, 112, 92, wr_r=pt(152, 84), an_r=pt(118, 178), eb=1,
                    head_dy=26, kb=-1)
    p.dumbbell(j['wrist_r'], 90, size=0.8)
    p.dumbbell(j['wrist_l'], 90, size=0.8)
    p.arrow([pt(160, 124), pt(180, 108), pt(176, 84)])
    p.arrow([pt(40, 124), pt(20, 108), pt(24, 84)])
    return p


@ex('voador_invertido')
def _reverse_pec_deck():
    p = Pic()
    cx = 100
    p.rect(cx - 8, 40, 16, 142, fill=EQF)      # coluna da máquina
    p.rect(cx - 16, 66, 32, 44, fill=EQD)      # apoio do peito
    _front_seated(p, cx)
    j = p.front_fig(cx, 122, 76, wr_r=pt(158, 72), an_r=pt(132, 178), eb=1)
    for s in ('r', 'l'):
        w = j['wrist_' + s]
        p.handle(w, 90)
        p.line([w, (cx, 52)], EQ, 3.5)
    p.arrow([pt(166, 104), pt(184, 92), pt(180, 70)])
    return p


# =====================================================================
# BRAÇOS
# =====================================================================

def _pushdown(tool='bar', overhead=False):
    p = Pic()
    if overhead:
        p.stack(22)
        pul = pt(30, 50)
        p.pulley(pul)
        hip, sh = pt(98, 108), pt(110, 62)
        wr = pt(152, 18)
        j = p.side(hip, sh, wrist=wr, wrist2=pt(150, 20), ankle=pt(128, 178),
                   ankle2=pt(76, 178), eb=-1)
        p.cable(pul, pt(sh[0] - 4, sh[1] - 18))
        p.cable(pt(sh[0] - 4, sh[1] - 18), j['wrist'])
        p.rope(j['wrist'], 160)
        p.arrow([pt(120, 32), pt(140, 12)])
        return p
    p.stack(170)
    pul = pt(162, 30)
    p.pulley(pul)
    hip, sh = pt(98, 106), pt(100, 59)
    j = p.side(hip, sh, wrist=pt(124, 112), wrist2=pt(122, 114), ankle=pt(104, 178),
               ankle2=pt(90, 178), eb=1)
    p.cable(pul, j['wrist'])
    if tool == 'bar':
        p.line([pt(j['wrist'][0] - 9, j['wrist'][1] + 2), pt(j['wrist'][0] + 9, j['wrist'][1] - 2)],
               EQ, 5, layer='front')
    else:
        p.rope(j['wrist'], 90)
    p.arrow([pt(142, 92), pt(142, 120)])
    return p


register('triceps_na_polia', _pushdown, tool='bar')
register('triceps_corda', _pushdown, tool='rope')
register('triceps_na_polia_acima_da_cabeca', _pushdown, overhead=True)


@ex('triceps_banco')
def _bench_dip():
    p = Pic()
    p.bench(20, 76, 126)
    hip, sh = pt(86, 140), pt(84, 92)
    j = p.side(hip, sh, wrist=pt(70, 127), ankle=pt(160, 177), ankle2=pt(154, 177),
               eb=1, kb=-1)
    p.arrow([pt(108, 92), pt(108, 118)])
    return p


@ex('paralelas', 'mergulho')
def _dips():
    p = Pic()
    for x in (88,):
        p.line([(x, 112), (x, FL)], EQ, 5)
    p.line([(60, 110), (122, 110)], EQ, 6)
    hip, sh = pt(96, 132), pt(94, 84)
    j = p.side(hip, sh, wrist=pt(92, 108), wrist2=pt(90, 108), ankle=pt(70, 160),
               ankle2=pt(66, 162), eb=1, kb=-1, foot=30)
    p.arrow([pt(124, 72), pt(124, 98)])
    return p


@ex('triceps_frances')
def _french_press():
    p = Pic()
    p.rect(58, 136, 50, 9, fill=EQD)
    p.line([(82, 145), (82, FL)], EQ, 4)
    hip, sh = pt(82, 130), pt(84, 82)
    j = p.side(hip, sh, wrist=pt(68, 62), wrist2=pt(70, 64), ankle=pt(124, 177),
               ankle2=pt(118, 177), eb=1)
    p.dumbbell(j['wrist'], 90, size=0.85)
    p.arrow([pt(112, 66), pt(112, 34)])
    return p


@ex('coice_com_halter')
def _kickback():
    p = Pic()
    p.bench(118, 182, 132)
    hip, sh = pt(82, 102), pt(128, 88)
    j = p.side(hip, sh, wrist=pt(72, 98), wrist2=pt(136, 131), ankle=pt(86, 178),
               ankle2=pt(104, 178), eb=-1, eb2=1)
    p.dumbbell(j['wrist'], 90, size=0.8)
    p.arrow([pt(84, 124), pt(62, 110)])
    return p


def _curl(tool='barbell', preacher=False, cable=False):
    p = Pic()
    if cable:
        p.stack(176, top=110, w=18)
        pul = pt(168, 170)
        p.pulley(pul)
    if preacher:
        p.rect(52, 132, 46, 9, fill=EQD)
        p.line([(74, 141), (74, FL)], EQ, 4)
        p.bar_rect(pt(102, 86), pt(128, 116), 10)
        p.line([(118, 108), (118, FL)], EQ, 4)
        hip, sh = pt(74, 126), pt(88, 80)
        j = p.side(hip, sh, wrist=pt(132, 70), wrist2=pt(130, 72),
                   ankle=pt(118, 177), ankle2=pt(112, 177), eb=1)
    else:
        hip, sh = pt(98, 106), pt(98, 59)
        j = p.side(hip, sh, wrist=pt(128, 76), wrist2=pt(126, 78), ankle=pt(102, 178),
                   ankle2=pt(92, 178), eb=1)
    w = j['wrist']
    if cable:
        p.cable(pul, w)
    if tool == 'barbell':
        p.plate(w, r=13)
    elif tool == 'dumbbell':
        p.dumbbell_end(w)
    elif tool == 'hammer':
        p.dumbbell(w, 90, size=0.8)
    elif tool == 'bar':
        p.handle(w, 0)
    elif tool == 'rope':
        p.rope(w, -90)
    elif tool == 'reverse':
        p.plate(w, r=13)
        p.line([pt(w[0] - 6, w[1] - 9), pt(w[0] + 6, w[1] - 9)], LIME, 5, layer='front')
    if preacher:
        p.arrow([pt(150, 110), pt(160, 86), pt(146, 62)])
    else:
        p.arrow([pt(146, 118), pt(158, 96), pt(146, 72)])
    return p


register('rosca_direta', _curl, tool='barbell')
register('rosca_com_halteres', _curl, tool='dumbbell')
register('rosca_na_polia', _curl, tool='bar', cable=True)
register('rosca_scott', _curl, tool='barbell', preacher=True)
register('rosca_martelo', _curl, tool='hammer')
register('rosca_martelo_na_corda', _curl, tool='rope', cable=True)
register('rosca_inversa', _curl, tool='reverse')


# =====================================================================
# COSTAS
# =====================================================================

def _pulldown(handle='bar'):
    p = Pic()
    p.rect(150, 20, 16, 162, fill=EQF)          # coluna
    p.line([(98, 22), (158, 22)], EQ, 5)        # braço superior
    p.pulley(pt(100, 24))
    p.rect(66, 140, 52, 9, fill=EQD)            # assento
    p.line([(90, 149), (90, FL)], EQ, 4)
    p.rect(110, 114, 24, 9, fill=EQD)           # apoio do joelho
    p.line([(122, 123), (122, 140), (150, 140)], EQ, 4)
    hip, sh = pt(86, 134), pt(80, 87)
    j = p.side(hip, sh, wrist=pt(100, 72), wrist2=pt(98, 74), ankle=pt(124, 177),
               ankle2=pt(118, 177), eb=1)
    w = j['wrist']
    p.cable(pt(100, 24), w)
    if handle == 'bar':
        p.line([pt(w[0] - 12, w[1] - 5), pt(w[0] + 12, w[1] - 5)], EQ, 5, layer='front')
    else:
        p.line([pt(w[0] - 8, w[1] + 4), pt(w[0], w[1] - 8), pt(w[0] + 8, w[1] + 4)],
               EQ, 4.5, layer='front')
    p.arrow([pt(56, 40), pt(56, 66)])
    return p


register('puxada_na_frente', _pulldown)
register('puxada_pegada_neutra', _pulldown, handle='neutral')


def _pullup(assisted=False):
    p = Pic()
    p.line([(40, 20), (160, 20)], EQ, 6)
    p.line([(40, 20), (40, FL)], EQ, 5)
    p.line([(160, 20), (160, FL)], EQ, 5)
    hip, sh = pt(98, 104), pt(98, 56)
    j = p.side(hip, sh, wrist=pt(102, 21), wrist2=pt(100, 21), ankle=pt(86, 156),
               ankle2=pt(82, 158), eb=-1, kb=1, foot=30)
    if assisted:
        k = j['ankle']
        p.line([pt(96, 20), pt(k[0] - 2, k[1] + 6), pt(k[0] + 8, k[1] + 6), pt(106, 20)],
               '#FF8A3D', 3)
    p.arrow([pt(132, 84), pt(132, 58)])
    return p


register('barra_fixa', _pullup)
register('barra_fixa_assistida', _pullup, assisted=True)


def _bent_row(tool='barbell'):
    p = Pic()
    hip, sh = pt(84, 108), pt(126, 84)
    if tool == 'tbar':
        p.line([pt(24, FL - 2), pt(132, 130)], EQ, 5)
        p.plate(pt(146, 124), r=15, layer='back')
    j = p.side(hip, sh, wrist=pt(116, 124), wrist2=pt(114, 126), ankle=pt(92, 178),
               ankle2=pt(78, 178), eb=1, kb=-1)
    w = j['wrist']
    if tool == 'barbell':
        p.plate(w)
    elif tool == 'tbar':
        p.handle(w, 0)
    p.arrow([pt(152, 154), pt(152, 128)])
    return p


register('remada_curvada', _bent_row)
register('remada_cavalinho', _bent_row, tool='tbar')


@ex('remada_unilateral_com_halter')
def _one_arm_row():
    p = Pic()
    p.bench(54, 170, 148)
    hip, sh = pt(124, 110), pt(77, 100)
    j = p.side(hip, sh, wrist=pt(98, 136), wrist2=pt(76, 147), ankle=pt(136, 178),
               ankle2=pt(160, 144), eb=-1, eb2=1, kb=1, kb2=1, foot=0, foot2=0)
    p.dumbbell_end(j['wrist'])
    p.arrow([pt(36, 132), pt(36, 106)])
    return p


@ex('remada_serrote')
def _saw_row():
    p = Pic()
    p.bench(24, 82, 136)
    hip, sh = pt(116, 104), pt(72, 86)
    j = p.side(hip, sh, wrist=pt(98, 128), wrist2=pt(64, 135), ankle=pt(146, 178),
               ankle2=pt(92, 178), eb=-1, eb2=1, kb=1, kb2=1, foot=180, foot2=180)
    p.dumbbell_end(j['wrist'])
    p.arrow([pt(120, 148), pt(120, 122)])
    return p


@ex('remada_na_maquina')
def _machine_row():
    p = Pic()
    p.rect(60, 136, 46, 9, fill=EQD)
    p.line([(82, 145), (82, FL)], EQ, 4)
    p.rect(110, 70, 10, 52, fill=EQD)            # apoio do peito
    p.line([(115, 122), (115, FL)], EQ, 4)
    hip, sh = pt(82, 130), pt(90, 83)
    j = p.side(hip, sh, wrist=pt(110, 96), wrist2=pt(108, 98), ankle=pt(130, 177),
               ankle2=pt(124, 177), eb=1)
    w = j['wrist']
    p.handle(w, 90)
    p.line([w, pt(156, 96), pt(156, FL)], EQ, 4)
    p.arrow([pt(160, 68), pt(132, 68)])
    return p


@ex('remada_baixa_no_triangulo')
def _seated_cable_row():
    p = Pic()
    p.stack(182, top=110, w=16)
    pul = pt(176, 152)
    p.pulley(pul)
    p.rect(30, 166, 62, 9, fill=EQD)             # banco baixo
    p.line([(150, 128), (150, 178)], EQ, 6)      # apoio dos pés
    hip, sh = pt(64, 160), pt(66, 112)
    j = p.side(hip, sh, wrist=pt(90, 138), wrist2=pt(88, 140), ankle=pt(142, 156),
               ankle2=pt(138, 158), eb=1, kb=-1, foot=-80)
    w = j['wrist']
    p.cable(pul, w)
    p.line([pt(w[0] + 8, w[1] - 7), w, pt(w[0] + 8, w[1] + 7)], EQ, 4.5, layer='front')
    p.arrow([pt(128, 110), pt(102, 110)])
    return p


# =====================================================================
# PERNAS
# =====================================================================

def _squat(tool='barbell'):
    p = Pic()
    if tool == 'smith':
        p.line([(118, 16), (118, FL)], EQ, 5)
        p.line([(84, 16), (84, FL)], EQ, 5)
    hip, sh = pt(86, 130), pt(110, 88) if tool != 'goblet' else pt(100, 84)
    if tool == 'goblet':
        hip = pt(86, 132)
        sh = pt(98, 86)
        j = p.side(hip, sh, wrist=pt(118, 98), wrist2=pt(116, 100), ankle=pt(106, 178),
                   ankle2=pt(98, 178), eb=1, kb=-1)
        p.dumbbell(pt(122, 92), 90, size=0.85)
    else:
        j = p.side(hip, sh, wrist=pt(108, 82), wrist2=pt(106, 84), ankle=pt(106, 178),
                   ankle2=pt(98, 178), eb=1, kb=-1)
        p.plate(pt(sh[0] - 3, sh[1] - 4))
    p.arrow([pt(152, 100), pt(152, 72)])
    return p


register('agachamento_livre', _squat)
register('agachamento_no_smith', _squat, tool='smith')
register('agachamento_goblet', _squat, tool='goblet')


@ex('agachamento')
def _air_squat():
    p = Pic()
    hip, sh = pt(86, 132), pt(102, 87)
    p.side(hip, sh, wrist=pt(150, 88), wrist2=pt(148, 90), ankle=pt(106, 178),
           ankle2=pt(98, 178), eb=1, kb=-1)
    p.arrow([pt(160, 128), pt(160, 102)])
    return p


@ex('hack_squat')
def _hack_squat():
    p = Pic()
    # trilho inclinado e encosto
    p.line([pt(58, FL), pt(112, 80)], EQ, 5)
    p.bar_rect(pt(62, 150), pt(98, 86), 10)
    p.rect(118, 168, 50, 10, fill=EQD, rot=(-20, 143, 173))   # plataforma
    hip, sh = pt(80, 138), pt(102, 96)
    j = p.side(hip, sh, wrist=pt(110, 86), wrist2=pt(108, 88), ankle=pt(136, 166),
               ankle2=pt(130, 168), eb=1, kb=-1, foot=-20)
    p.rect(sh[0] - 4, sh[1] - 12, 18, 10, fill=EQD, layer='front')
    p.arrow([pt(150, 110), pt(136, 86)])
    return p


def _leg_press(calf=False, single=False):
    p = Pic()
    p.line([pt(20, 160), pt(180, 30)], EQ, 5)               # trilho
    p.bar_rect(pt(30, 142), pt(70, 156), 10)                # encosto
    p.rect(66, 152, 40, 9, fill=EQD)                        # assento
    p.line([(86, 161), (86, FL)], EQ, 4)
    hip, sh = pt(80, 146), pt(36, 128)
    if calf:
        ank = pt(150, 74)
        foot = -10
    else:
        ank = pt(126, 82)
        foot = -40
    kw = {}
    if not single:
        kw = dict(ankle2=pt(ank[0] - 4, ank[1] + 2))
    j = p.side(hip, sh, wrist=pt(80, 156), ankle=ank, eb=1, kb=-1, foot=foot, **kw)
    a = j['ankle']
    plat_c = polar(a, 40 if not calf else 50, 8)
    p.bar_rect(polar(plat_c, -50, 22), polar(plat_c, 130, 22), 8, layer='front')
    if calf:
        p.arrow([pt(168, 92), pt(180, 76), pt(170, 58)])
    else:
        p.arrow([pt(152, 108), pt(172, 88)])
    return p


register('leg_press', _leg_press)
register('leg_press_unilateral', _leg_press, single=True)
register('panturrilha_no_leg_press', _leg_press, calf=True)


@ex('agachamento_sumo_com_halter')
def _sumo():
    p = Pic()
    cx = 100
    j = p.front_fig(cx, 122, 76, wr_r=pt(104, 136), an_r=pt(150, 178), kb=-1, eb=1)
    p.dumbbell(pt(cx, 140), 90, size=0.9)
    p.arrow([pt(176, 120), pt(176, 94)])
    return p


@ex('cadeira_extensora')
def _leg_extension():
    p = Pic()
    p.rect(54, 66, 12, 76, fill=EQD)
    p.rect(54, 138, 64, 9, fill=EQD)
    p.line([(84, 147), (84, FL)], EQ, 4)
    hip, sh = pt(76, 132), pt(70, 84)
    j = p.side(hip, sh, wrist=pt(84, 140), ankle=pt(150, 116), ankle2=pt(118, 170),
               eb=1, kb=-1, kb2=-1, foot=-80, foot2=0)
    a = j['ankle']
    p.circle(pt(a[0] - 2, a[1] + 8), 6, fill=EQD, stroke=EQ, sw=2.5)
    p.line([pt(a[0] - 2, a[1] + 8), pt(118, 140)], EQ, 4)
    p.arrow([pt(166, 166), pt(176, 140), pt(166, 114)])
    return p


@ex('agachamento_sissy')
def _sissy():
    p = Pic()
    p.line([(160, 60), (160, FL)], EQ, 5)
    hip, sh = pt(100, 118), pt(68, 82)
    j = p.side(hip, sh, wrist=pt(156, 86), ankle=pt(100, 172), ankle2=pt(94, 172),
               eb=1, kb=-1, foot=30)
    p.arrow([pt(40, 104), pt(40, 132)])
    return p


@ex('step_up')
def _step_up():
    p = Pic()
    p.box(108, 168, 136)
    hip, sh = pt(102, 100), pt(104, 53)
    p.side(hip, sh, wrist=pt(108, 120), wrist2=pt(96, 120), ankle=pt(126, 132),
           ankle2=pt(82, 178), eb=1, kb=-1, kb2=-1, foot2=0)
    p.arrow([pt(56, 110), pt(56, 84)])
    return p


@ex('afundo_bulgaro')
def _bulgarian():
    p = Pic()
    p.bench(22, 72, 128)
    hip, sh = pt(100, 128), pt(104, 80)
    p.side(hip, sh, wrist=pt(108, 150), wrist2=pt(96, 150), ankle=pt(130, 178),
           ankle2=pt(64, 124), eb=1, kb=-1, kb2=-1, foot2=180)
    p.dumbbell_end(pt(108, 150))
    p.arrow([pt(158, 100), pt(158, 126)])
    return p


@ex('afundo_andando', 'afundo')
def _lunge():
    p = Pic()
    hip, sh = pt(98, 128), pt(100, 80)
    p.side(hip, sh, wrist=pt(102, 150), wrist2=pt(96, 150), ankle=pt(136, 178),
           ankle2=pt(58, 170), eb=1, kb=-1, kb2=-1, foot2=60)
    p.arrow([pt(116, 40), pt(156, 40)])
    return p


def _hinge(tool='barbell', depth=1.0):
    p = Pic()
    hip = pt(82, 104)
    sh = polar(hip, -10 - 30 * (1 - depth), 48)
    if tool == 'goodmorning':
        j = p.side(hip, sh, wrist=pt(sh[0] - 6, sh[1] + 4), wrist2=pt(sh[0] - 8, sh[1] + 6),
                   ankle=pt(90, 178), ankle2=pt(84, 178), eb=1, kb=-1)
        p.plate(pt(sh[0] - 2, sh[1] - 10))
    else:
        j = p.side(hip, sh, wrist=pt(sh[0] - 2, 150), wrist2=pt(sh[0] - 4, 151),
                   ankle=pt(90, 178), ankle2=pt(84, 178), eb=1, kb=-1)
        if tool == 'barbell':
            p.plate(j['wrist'])
        else:
            p.dumbbell(j['wrist'], 0, size=0.8)
    p.arrow([pt(160, 112), pt(150, 74)])
    return p


register('levantamento_terra_romeno', _hinge)
register('stiff_com_halteres', _hinge, tool='dumbbell')
register('good_morning', _hinge, tool='goodmorning')


@ex('hiperextensao_com_carga')
def _back_extension():
    p = Pic()
    p.bar_rect(pt(70, 128), pt(104, 104), 10)                # apoio do quadril
    p.line([pt(60, FL), pt(130, 112)], EQ, 5)
    p.rect(140, 158, 14, 10, fill=EQD)                       # trava dos pés
    hip, sh = pt(92, 104), pt(54, 132)
    j = p.side(hip, sh, wrist=pt(50, 124), wrist2=pt(48, 126), ankle=pt(146, 152),
               ankle2=pt(142, 154), eb=1, kb=1, foot=-60)
    p.plate(pt(48, 120), r=12)
    p.arrow([pt(26, 150), pt(22, 120), pt(38, 96)])
    return p


@ex('mesa_flexora')
def _lying_leg_curl():
    p = Pic()
    p.bench(30, 150, 118)
    hip, sh = pt(100, 110), pt(52, 110)
    j = p.side(hip, sh, wrist=pt(40, 118), ankle=pt(146, 72), eb=-1, kb=-1, foot=-90,
               head=pt(36, 100))
    a = j['ankle']
    p.circle(pt(a[0] + 8, a[1] + 2), 6, fill=EQD, stroke=EQ, sw=2.5)
    p.line([pt(a[0] + 8, a[1] + 2), pt(150, 118)], EQ, 4)
    p.arrow([pt(176, 110), pt(178, 82), pt(160, 60)])
    return p


@ex('cadeira_flexora')
def _seated_leg_curl():
    p = Pic()
    p.rect(54, 66, 12, 76, fill=EQD)
    p.rect(54, 138, 64, 9, fill=EQD)
    p.line([(84, 147), (84, FL)], EQ, 4)
    p.rect(98, 122, 26, 9, fill=EQD)                         # trava da coxa
    hip, sh = pt(76, 132), pt(70, 84)
    j = p.side(hip, sh, wrist=pt(84, 140), ankle=pt(124, 172), eb=1, kb=-1, foot=-60)
    a = j['ankle']
    p.circle(pt(a[0] + 6, a[1] - 2), 6, fill=EQD, stroke=EQ, sw=2.5)
    p.line([pt(a[0] + 6, a[1] - 2), pt(118, 140)], EQ, 4)
    p.arrow([pt(168, 130), pt(158, 158), pt(136, 166)])
    return p


@ex('flexora_em_pe')
def _standing_leg_curl():
    p = Pic()
    p.rect(118, 60, 12, 60, fill=EQD)
    p.line([(124, 120), (124, FL)], EQ, 4)
    hip, sh = pt(104, 104), pt(110, 57)
    j = p.side(hip, sh, wrist=pt(120, 82), wrist2=pt(118, 84), ankle=pt(106, 178),
               ankle2=pt(66, 104), eb=1, kb=-1, kb2=1, foot2=180)
    a = j['ankle2']
    p.circle(pt(a[0] - 2, a[1] - 6), 6, fill=EQD, stroke=EQ, sw=2.5)
    p.arrow([pt(48, 150), pt(36, 124), pt(48, 100)])
    return p


@ex('nordic_curl')
def _nordic():
    p = Pic()
    p.rect(22, 172, 150, 8, fill=EQD)                        # colchonete
    p.rect(36, 160, 14, 10, fill=EQD)                        # trava
    hip, sh = pt(88, 128), pt(122, 94)
    j = p.side(hip, sh, wrist=pt(140, 124), wrist2=pt(138, 126), ankle=pt(44, 168),
               ankle2=pt(42, 168), eb=1, kb=1, foot=180)
    p.arrow([pt(160, 70), pt(182, 96), pt(178, 124)])
    return p


# =====================================================================
# GLÚTEOS
# =====================================================================

def _hip_thrust(kind='bench'):
    p = Pic()
    if kind == 'bench':
        p.bench(18, 60, 120)
        hip, sh = pt(100, 118), pt(56, 112)
        p.side(hip, sh, wrist=pt(98, 104), ankle=pt(132, 178), ankle2=pt(126, 178),
               eb=1, kb=-1)
        p.plate(pt(100, 106))
    elif kind == 'machine':
        p.rect(18, 112, 42, 10, fill=EQD)
        p.line([(30, 122), (30, FL)], EQ, 4)
        p.line([(100, 96), (100, 60), (172, 60), (172, FL)], EQ, 4)
        hip, sh = pt(100, 118), pt(56, 112)
        p.side(hip, sh, wrist=pt(94, 104), ankle=pt(132, 178), ankle2=pt(126, 178),
               eb=1, kb=-1)
        p.rect(88, 96, 26, 10, fill=EQD, layer='front')
    else:
        p.rect(14, 172, 170, 8, fill=EQD)
        hip, sh = pt(106, 140), pt(60, 158)
        p.side(hip, sh, wrist=pt(96, 168), ankle=pt(146, 172), ankle2=pt(140, 172),
               eb=1, kb=-1, head=pt(42, 160))
    p.arrow([pt(hip[0] + 4, hip[1] + 28), pt(hip[0] + 4, hip[1] + 4)] if kind != 'floor'
            else [pt(106, 120), pt(106, 96)])
    return p


register('hip_thrust', _hip_thrust)
register('hip_thrust_na_maquina', _hip_thrust, kind='machine')
register('glute_bridge', _hip_thrust, kind='floor')


@ex('coice_na_polia')
def _cable_kickback():
    p = Pic()
    p.stack(178)
    pul = pt(170, 170)
    p.pulley(pul)
    hip, sh = pt(108, 104), pt(140, 70)
    j = p.side(hip, sh, wrist=pt(168, 92), wrist2=pt(166, 94), ankle=pt(118, 178),
               ankle2=pt(54, 132), eb=1, kb=-1, kb2=-1, foot2=100)
    p.cable(pul, j['ankle2'])
    p.arrow([pt(66, 104), pt(40, 92)])
    return p


@ex('cadeira_abdutora')
def _abductor_machine():
    p = Pic()
    cx = 100
    p.rect(cx - 30, 54, 60, 72, fill=EQD)                   # encosto
    _front_seated(p, cx)
    j = p.front_fig(cx, 122, 76, wr_r=pt(132, 126), an_r=pt(156, 178), eb=1, kb=-1)
    for s in ('r', 'l'):
        k = j['knee_' + s]
        off = 10 if s == 'r' else -10
        p.rect(k[0] + off - 5, k[1] - 14, 10, 26, fill=EQD, layer='front')
    p.arrow([pt(172, 126), pt(190, 126)])
    p.arrow([pt(28, 126), pt(10, 126)])
    return p


@ex('abducao_na_polia')
def _cable_abduction():
    p = Pic()
    p.stack(22, top=40, w=18)
    pul = pt(30, 172)
    p.pulley(pul)
    j = p.front_fig(96, 106, 58, wr_r=pt(140, 104), wr_l=pt(36, 70),
                    an_r=pt(148, 168), an_l=pt(84, 178), eb=1, kb=-1)
    p.cable(pul, j['ankle_r'])
    p.arrow([pt(160, 146), pt(184, 140)])
    return p


@ex('caminhada_lateral_com_elastico')
def _band_walk():
    p = Pic()
    j = p.front_fig(100, 118, 72, wr_r=pt(120, 108), an_r=pt(136, 178), eb=1, kb=-1)
    kr, kl = j['knee_r'], j['knee_l']
    p.line([kl, kr], '#FF8A3D', 4, layer='front')
    p.arrow([pt(150, 40), pt(184, 40)])
    return p


# =====================================================================
# PANTURRILHA
# =====================================================================

def _calf(kind='standing'):
    p = Pic()
    if kind == 'standing':
        p.rect(84, 52, 40, 9, fill=EQD)                     # ombreira
        p.line([(124, 56), (150, 56), (150, FL)], EQ, 5)
        p.rect(96, 166, 34, 14, fill=EQF)                   # degrau
        hip, sh = pt(104, 96), pt(106, 50)
        p.side(hip, sh, wrist=pt(126, 54), ankle=pt(108, 162), ankle2=pt(104, 162),
               eb=1, kb=-1, foot=30)
    elif kind == 'smith':
        p.line([(84, 16), (84, FL)], EQ, 5)
        p.line([(130, 16), (130, FL)], EQ, 5)
        p.rect(92, 166, 34, 14, fill=EQF)
        hip, sh = pt(104, 96), pt(106, 50)
        p.side(hip, sh, wrist=pt(110, 46), wrist2=pt(108, 47), ankle=pt(106, 162),
               ankle2=pt(102, 162), eb=1, kb=-1, foot=30)
        p.plate(pt(102, 44))
    elif kind == 'single':
        p.box(92, 150, 150)
        p.line([(160, 60), (160, FL)], EQ, 5)
        hip, sh = pt(108, 78), pt(110, 31)
        p.side(hip, sh, wrist=pt(156, 64), ankle=pt(112, 146), ankle2=pt(84, 130),
               eb=1, kb=-1, kb2=1, foot=30, foot2=180)
    elif kind == 'seated':
        p.rect(44, 130, 50, 9, fill=EQD)
        p.line([(68, 139), (68, FL)], EQ, 4)
        p.rect(96, 112, 42, 10, fill=EQD)                   # trava dos joelhos
        p.line([(138, 117), (156, 117), (156, FL)], EQ, 4)
        p.rect(100, 166, 30, 14, fill=EQF)
        hip, sh = pt(70, 124), pt(70, 76)
        p.side(hip, sh, wrist=pt(110, 112), ankle=pt(114, 162), eb=1, kb=-1, foot=30)
    p.arrow([pt(42, 168), pt(42, 140)] if kind != 'seated' else [pt(176, 168), pt(176, 140)])
    return p


register('panturrilha_em_pe', _calf)
register('panturrilha_no_smith', _calf, kind='smith')
register('panturrilha_unilateral_no_degrau', _calf, kind='single')
register('panturrilha_sentado', _calf, kind='seated')


# =====================================================================
# CORE
# =====================================================================

def _mat(p):
    p.rect(12, 174, 176, 8, fill=EQD)


@ex('prancha')
def _plank():
    p = Pic()
    _mat(p)
    ank = pt(176, 168)
    body = -174
    hip = polar(ank, body, 74)
    sh = polar(hip, body, 48)
    # apoio nos antebraços: cotovelo sob o ombro, antebraço no chão
    p.side(hip, sh, wrist=pt(sh[0] - 24, 170), ankle=ank, eb=-1, foot=60)
    return p


@ex('prancha_lateral')
def _side_plank():
    p = Pic()
    _mat(p)
    # boneco de frente, girado: apoio num antebraço, o outro braço para cima
    p.front_fig(100, 106, 58, wr_r=pt(164, 46), wr_l=pt(52, 66),
                an_r=pt(104, 178), an_l=pt(97, 178), eb=1, kb=-1)
    p.body_transform = 'translate(70 -12) rotate(-76 100 178)'
    return p


@ex('dead_bug')
def _dead_bug():
    p = Pic()
    _mat(p)
    hip, sh = pt(112, 166), pt(64, 166)
    p.side(hip, sh, wrist=pt(64, 116), wrist2=pt(30, 158), ankle=pt(150, 128),
           ankle2=pt(176, 160), eb=1, eb2=1, kb=-1, kb2=-1, foot=-90, foot2=-30)
    p.arrow([pt(26, 130), pt(16, 146)])
    return p


@ex('abdominal_crunch', 'abdominal')
def _crunch():
    p = Pic()
    _mat(p)
    hip, sh = pt(108, 166), pt(70, 142)
    p.side(hip, sh, wrist=pt(66, 118), ankle=pt(150, 170), ankle2=pt(146, 170),
           eb=1, kb=-1, head=pt(58, 126))
    p.arrow([pt(52, 104), pt(76, 96)])
    return p


@ex('abdominal_bicicleta')
def _bicycle():
    p = Pic()
    _mat(p)
    hip, sh = pt(112, 166), pt(70, 144)
    p.side(hip, sh, wrist=pt(60, 124), wrist2=pt(64, 122), ankle=pt(120, 126),
           ankle2=pt(172, 152), eb=-1, kb=-1, kb2=-1, foot=-60, foot2=0,
           head=pt(60, 128))
    p.arrow([pt(150, 106), pt(170, 118), pt(166, 136)])
    return p


@ex('abdominal_na_polia')
def _cable_crunch():
    p = Pic()
    p.stack(30)
    pul = pt(40, 30)
    p.pulley(pul)
    p.rect(110, 172, 70, 8, fill=EQD)
    hip, sh = pt(130, 120), pt(98, 152)
    j = p.side(hip, sh, wrist=pt(84, 140), wrist2=pt(86, 142), ankle=pt(174, 168),
               ankle2=pt(170, 168), eb=1, kb=1, foot=0, head=pt(84, 150))
    p.cable(pul, j['wrist'])
    p.rope(j['wrist'], 120)
    p.arrow([pt(132, 70), pt(110, 98)])
    return p


@ex('elevacao_de_pernas')
def _leg_raise():
    p = Pic()
    _mat(p)
    hip, sh = pt(108, 166), pt(60, 166)
    p.side(hip, sh, wrist=pt(110, 170), ankle=pt(134, 96), ankle2=pt(136, 98),
           eb=1, kb=-1, foot=0, head=pt(42, 164))
    p.arrow([pt(168, 150), pt(170, 118), pt(150, 92)])
    return p


@ex('elevacao_de_pernas_pendurado')
def _hanging_leg_raise():
    p = Pic()
    p.line([(40, 20), (160, 20)], EQ, 6)
    p.line([(40, 20), (40, FL)], EQ, 5)
    p.line([(160, 20), (160, FL)], EQ, 5)
    hip, sh = pt(96, 112), pt(96, 64)
    p.side(hip, sh, wrist=pt(98, 21), wrist2=pt(96, 21), ankle=pt(150, 108),
           ankle2=pt(148, 110), eb=-1, kb=-1, foot=-60)
    p.arrow([pt(146, 160), pt(160, 140), pt(156, 118)])
    return p


@ex('abdominal_canivete')
def _v_up():
    p = Pic()
    _mat(p)
    hip, sh = pt(102, 160), pt(72, 122)
    p.side(hip, sh, wrist=pt(110, 86), ankle=pt(150, 98), ankle2=pt(148, 100),
           eb=1, kb=-1, foot=-60)
    p.arrow([pt(58, 92), pt(72, 72)])
    p.arrow([pt(176, 118), pt(170, 92)])
    return p


@ex('russian_twist')
def _russian_twist():
    p = Pic()
    _mat(p)
    # sentado em V, tronco inclinado para trás, girando com o peso
    hip, sh = pt(96, 164), pt(72, 122)
    j = p.side(hip, sh, wrist=pt(106, 128), wrist2=pt(104, 130),
               ankle=pt(162, 134), ankle2=pt(158, 136), eb=1, kb=-1, foot=-20)
    p.plate(pt(110, 126), r=11)
    p.arrow([pt(84, 92), pt(110, 84), pt(132, 100)])
    return p


@ex('escalador')
def _mountain_climber():
    p = Pic()
    _mat(p)
    sh, wr = pt(56, 124), pt(56, 170)
    ank = pt(164, 164)
    body = angle(ank, sh)
    hip = polar(ank, body, 74)
    sh = polar(hip, body, 48)
    p.side(hip, sh, wrist=wr, ankle=ank, ankle2=pt(84, 158), eb=1, kb=-1,
           kb2=1, foot=60, foot2=60)
    p.arrow([pt(150, 116), pt(112, 116)])
    return p


@ex('prancha_com_toque_no_ombro')
def _plank_tap():
    p = Pic()
    _mat(p)
    sh, wr = pt(56, 124), pt(56, 170)
    ank = pt(172, 164)
    body = angle(ank, sh)
    hip = polar(ank, body, 74)
    sh = polar(hip, body, 48)
    j = p.side(hip, sh, wrist=wr, wrist2=pt(sh[0] + 6, sh[1] - 4), ankle=ank,
               eb=1, eb2=-1, foot=60)
    p.arrow([pt(40, 96), pt(58, 84), pt(70, 100)])
    return p


# =====================================================================
# OUTROS (catálogo original)
# =====================================================================

@ex('burpee')
def _burpee():
    p = Pic()
    # salto com os braços para cima (pés fora do chão) + descida até o chão
    p.front_fig(110, 104, 58, wr_r=pt(150, 24), an_r=pt(124, 168), eb=-1)
    p.arrow([pt(52, 60), pt(52, 150)])
    p.arrow([pt(170, 150), pt(170, 60)])
    p.line([pt(36, 170), pt(68, 170)], LIME, 9)
    return p


@ex('polichinelo')
def _jumping_jack():
    p = Pic()
    p.front_fig(100, 106, 58, wr_r=pt(150, 14), an_r=pt(140, 176), eb=-1)
    p.arrow([pt(160, 70), pt(178, 52), pt(172, 26)])
    p.arrow([pt(40, 70), pt(22, 52), pt(28, 26)])
    return p


# =====================================================================
# ÍCONES DE GRUPO (exercícios sem desenho próprio)
# =====================================================================
register('_grupo_peito', _lying_press, tool='barbell')
register('_grupo_costas', _pulldown)
register('_grupo_pernas', _squat)
register('_grupo_core', _crunch)
register('_grupo_bracos', _curl, tool='dumbbell')
register('_grupo_ombros', _press_front, tool='dumbbell')
register('_grupo_gluteos', _hip_thrust)
register('_grupo_panturrilha', _calf)
REGISTRY['_grupo_corpo_todo'] = _jumping_jack
