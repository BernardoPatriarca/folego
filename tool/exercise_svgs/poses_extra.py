"""Pictogramas dos exercícios extras do catálogo (schema 5).

Mesmo boneco, paleta e chão de `poses.py`.
"""
from core import EQ, EQD, EQF, FL, LIME, Pic, angle, lerp, polar, pt
from poses import (REGISTRY, _front_seated, _lying_press, _mat, ex,
                   register)

BAND = '#F27C4A'


# =====================================================================
# MÁQUINAS
# =====================================================================

@ex('voador_peck_deck')
def _pec_deck():
    p = Pic()
    cx = 100
    p.rect(cx - 8, 30, 16, 152, fill=EQF)        # coluna
    p.rect(cx - 16, 60, 32, 64, fill=EQD)        # encosto
    _front_seated(p, cx)
    j = p.front_fig(cx, 122, 76, wr_r=pt(132, 50), an_r=pt(132, 178), eb=1)
    for s in ('r', 'l'):
        e, w = j['elbow_' + s], j['wrist_' + s]
        p.bar_rect(lerp(e, w, 0.1), lerp(e, w, 1.05), 9, layer='front')
    p.arrow([pt(176, 60), pt(160, 46)])
    p.arrow([pt(24, 60), pt(40, 46)])
    return p


@ex('cadeira_adutora')
def _adductor():
    p = Pic()
    cx = 100
    p.rect(cx - 30, 54, 60, 72, fill=EQD)
    _front_seated(p, cx)
    j = p.front_fig(cx, 122, 76, wr_r=pt(132, 126), an_r=pt(170, 176), eb=1, kb=-1)
    for s in ('r', 'l'):
        k = j['knee_' + s]
        off = -10 if s == 'r' else 10
        p.rect(k[0] + off - 5, k[1] - 14, 10, 26, fill=EQD, layer='front')
    p.arrow([pt(190, 104), pt(170, 104)])
    p.arrow([pt(10, 104), pt(30, 104)])
    return p


@ex('leg_press_horizontal')
def _leg_press_horizontal():
    p = Pic()
    p.line([(20, 150), (180, 150)], EQ, 4)                  # trilho
    p.bar_rect(pt(34, 150), pt(46, 86), 10)                 # encosto
    p.rect(40, 142, 40, 9, fill=EQD)                        # assento
    p.line([(60, 151), (60, FL)], EQ, 4)
    p.rect(150, 70, 10, 76, fill=EQD)                       # plataforma
    p.line([(155, 146), (155, FL)], EQ, 4)
    hip, sh = pt(58, 136), pt(46, 90)
    p.side(hip, sh, wrist=pt(66, 142), ankle=pt(144, 112), ankle2=pt(142, 118),
           eb=1, kb=-1, foot=-80)
    p.arrow([pt(112, 62), pt(140, 62)])
    return p


@ex('gluteo_na_maquina')
def _glute_machine():
    p = Pic()
    p.rect(64, 122, 44, 10, fill=EQD)                       # apoio do joelho
    p.line([(86, 132), (86, FL)], EQ, 4)
    p.rect(132, 96, 34, 10, fill=EQD)                       # apoio do peito
    p.line([(150, 106), (150, FL)], EQ, 4)
    hip, sh = pt(98, 106), pt(144, 92)
    j = p.side(hip, sh, wrist=pt(160, 128), ankle=pt(54, 56), ankle2=pt(72, 120),
               eb=1, kb=-1, kb2=1, foot=-90, foot2=180)
    a = j['ankle']
    p.rect(a[0] - 8, a[1] + 2, 16, 8, fill=EQD, layer='front')
    p.arrow([pt(36, 112), pt(28, 84), pt(40, 56)])
    return p


@ex('triceps_na_maquina')
def _triceps_machine():
    p = Pic()
    p.rect(50, 66, 12, 76, fill=EQD)
    p.rect(50, 138, 52, 9, fill=EQD)
    p.line([(76, 147), (76, FL)], EQ, 4)
    p.bar_rect(pt(76, 98), pt(112, 108), 9)                 # apoio do cotovelo
    p.line([(100, 108), (100, FL)], EQ, 4)
    hip, sh = pt(72, 132), pt(70, 84)
    j = p.side(hip, sh, wrist=pt(116, 132), wrist2=pt(114, 134),
               ankle=pt(118, 177), ankle2=pt(112, 177), eb=-1)
    w = j['wrist']
    p.handle(w, 0)
    p.line([w, pt(140, 100)], EQ, 4)
    p.circle(pt(140, 100), 5, fill=EQD, stroke=EQ, sw=2.5, layer='back')
    p.arrow([pt(146, 120), pt(140, 148)])
    return p


@ex('abdominal_na_maquina')
def _ab_machine():
    p = Pic()
    p.rect(54, 138, 52, 9, fill=EQD)
    p.line([(80, 147), (80, FL)], EQ, 4)
    p.line([(40, 40), (40, FL)], EQ, 5)
    hip, sh = pt(76, 132), pt(104, 94)
    j = p.side(hip, sh, wrist=pt(102, 80), wrist2=pt(100, 82),
               ankle=pt(122, 177), ankle2=pt(116, 177), eb=-1)
    w = j['wrist']
    p.handle(w, 90)
    p.line([w, pt(40, 56)], EQ, 4)
    p.circle(pt(40, 56), 5, fill=EQD, stroke=EQ, sw=2.5, layer='back')
    p.arrow([pt(126, 56), pt(146, 74), pt(146, 98)])
    return p


@ex('puxada_articulada')
def _lever_pulldown():
    p = Pic()
    p.rect(150, 20, 16, 162, fill=EQF)
    p.rect(66, 140, 52, 9, fill=EQD)
    p.line([(90, 149), (90, FL)], EQ, 4)
    p.rect(110, 114, 24, 9, fill=EQD)
    p.line([(122, 123), (122, 140), (150, 140)], EQ, 4)
    hip, sh = pt(86, 134), pt(80, 87)
    j = p.side(hip, sh, wrist=pt(100, 72), wrist2=pt(98, 74), ankle=pt(124, 177),
               ankle2=pt(118, 177), eb=1)
    w = j['wrist']
    p.handle(w, 90)
    p.line([w, pt(110, 28), pt(150, 28)], EQ, 5)
    p.circle(pt(150, 28), 5, fill=EQD, stroke=EQ, sw=2.5)
    p.arrow([pt(56, 40), pt(56, 66)])
    return p


@ex('remada_articulada')
def _lever_row():
    p = Pic()
    p.rect(56, 136, 46, 9, fill=EQD)
    p.line([(78, 145), (78, FL)], EQ, 4)
    p.rect(110, 74, 10, 50, fill=EQD)
    p.line([(115, 124), (115, FL)], EQ, 4)
    hip, sh = pt(78, 130), pt(88, 84)
    j = p.side(hip, sh, wrist=pt(108, 110), wrist2=pt(106, 112), ankle=pt(128, 177),
               ankle2=pt(122, 177), eb=1)
    w = j['wrist']
    p.handle(w, 90)
    p.line([w, pt(150, 150)], EQ, 5)
    p.circle(pt(150, 150), 5, fill=EQD, stroke=EQ, sw=2.5)
    p.line([(150, 150), (150, FL)], EQ, 4)
    p.arrow([pt(162, 64), pt(134, 64)])
    return p


# =====================================================================
# POLIA
# =====================================================================

@ex('crossover_de_cima_para_baixo')
def _crossover_high():
    p = Pic()
    p.stack(30)
    pul = pt(40, 30)
    p.pulley(pul)
    hip, sh = pt(104, 106), pt(110, 60)
    j = p.side(hip, sh, wrist=pt(146, 112), wrist2=pt(142, 114), ankle=pt(114, 178),
               ankle2=pt(90, 178), eb=1)
    p.cable(pul, j['wrist'])
    p.handle(j['wrist'], 90)
    p.arrow([pt(152, 50), pt(174, 72), pt(168, 104)])
    return p


@ex('pulldown_com_bracos_estendidos')
def _straight_arm_pulldown():
    p = Pic()
    p.stack(176)
    pul = pt(168, 30)
    p.pulley(pul)
    hip, sh = pt(84, 108), pt(108, 66)
    j = p.side(hip, sh, wrist=pt(132, 112), wrist2=pt(130, 114), ankle=pt(94, 178),
               ankle2=pt(78, 178), eb=1, kb=-1)
    w = j['wrist']
    p.cable(pul, w)
    p.line([pt(w[0] - 2, w[1] - 10), pt(w[0] + 2, w[1] + 10)], EQ, 5, layer='front')
    p.arrow([pt(150, 64), pt(160, 92), pt(146, 118)])
    return p


@ex('remada_alta_na_polia')
def _upright_row():
    p = Pic()
    cx = 100
    p.pulley(pt(cx, 178))
    j = p.front_fig(cx, 106, 58, wr_r=pt(108, 66), an_r=pt(116, 178), eb=-1)
    p.cable(pt(cx, 178), pt(cx, 66))
    p.line([pt(84, 66), pt(116, 66)], EQ, 5, layer='front')
    p.arrow([pt(160, 104), pt(160, 72)])
    p.arrow([pt(40, 104), pt(40, 72)])
    return p


def _front_raise(tool='dumbbell'):
    p = Pic()
    hip, sh = pt(96, 106), pt(96, 59)
    if tool == 'cable':
        p.stack(30, top=110, w=18)
        pul = pt(38, 172)
        p.pulley(pul)
    j = p.side(hip, sh, wrist=pt(148, 56), wrist2=pt(100, 112), ankle=pt(102, 178),
               ankle2=pt(90, 178), eb=1)
    w = j['wrist']
    if tool == 'cable':
        p.cable(pul, w)
        p.handle(w, 90)
    else:
        p.dumbbell(w, 90, size=0.8)
    p.arrow([pt(146, 120), pt(170, 102), pt(170, 70)])
    return p


register('elevacao_frontal_na_polia', _front_raise, tool='cable')
register('elevacao_frontal_com_halteres', _front_raise)


@ex('triceps_unilateral_na_polia')
def _single_pushdown():
    p = Pic()
    p.stack(170)
    pul = pt(162, 30)
    p.pulley(pul)
    hip, sh = pt(98, 106), pt(100, 59)
    j = p.side(hip, sh, wrist=pt(124, 112), wrist2=pt(92, 100), ankle=pt(104, 178),
               ankle2=pt(90, 178), eb=1, eb2=-1)
    p.cable(pul, j['wrist'])
    p.handle(j['wrist'], 90)
    p.arrow([pt(142, 92), pt(142, 120)])
    return p


@ex('rosca_na_polia_alta')
def _high_cable_curl():
    p = Pic()
    cx = 100
    for x in (16, 184):
        p.line([(x, 30), (x, FL)], EQ, 5)
    j = p.front_fig(cx, 112, 66, wr_r=pt(134, 38), an_r=pt(116, 178), eb=1)
    for s, px in (('r', 20), ('l', 180)):
        pass
    p.pulley(pt(22, 54))
    p.pulley(pt(178, 54))
    p.cable(pt(178, 54), j['wrist_r'])
    p.cable(pt(22, 54), j['wrist_l'])
    p.handle(j['wrist_r'], 90)
    p.handle(j['wrist_l'], 90)
    p.arrow([pt(166, 86), pt(148, 76), pt(140, 52)])
    return p


@ex('lenhador_na_polia')
def _woodchop():
    p = Pic()
    p.stack(176)
    pul = pt(168, 30)
    p.pulley(pul)
    j = p.front_fig(96, 106, 58, wr_r=pt(66, 122), wr_l=pt(60, 118),
                    an_r=pt(122, 178), eb=1, kb=-1)
    w = j['wrist_l']
    p.cable(pul, w)
    p.handle(w, 45)
    p.arrow([pt(150, 70), pt(96, 120), pt(52, 150)])
    return p


@ex('pull_through_na_polia')
def _pull_through():
    p = Pic()
    p.stack(22, top=110, w=18)
    pul = pt(30, 170)
    p.pulley(pul)
    hip = pt(90, 104)
    sh = polar(hip, -12, 48)
    j = p.side(hip, sh, wrist=pt(98, 146), wrist2=pt(96, 147), ankle=pt(104, 178),
               ankle2=pt(76, 178), eb=1, kb=-1)
    p.cable(pul, j['wrist'])
    p.rope(j['wrist'], 90)
    p.arrow([pt(168, 112), pt(150, 72)])
    return p


@ex('remada_baixa_unilateral')
def _single_cable_row():
    p = Pic()
    p.stack(182, top=110, w=16)
    pul = pt(176, 152)
    p.pulley(pul)
    p.rect(30, 166, 62, 9, fill=EQD)
    p.line([(150, 128), (150, 178)], EQ, 6)
    hip, sh = pt(64, 160), pt(68, 112)
    j = p.side(hip, sh, wrist=pt(92, 138), wrist2=pt(84, 156), ankle=pt(142, 156),
               ankle2=pt(138, 158), eb=1, eb2=1, kb=-1, foot=-80)
    w = j['wrist']
    p.cable(pul, w)
    p.handle(w, 90)
    p.arrow([pt(128, 110), pt(102, 110)])
    return p


# =====================================================================
# HALTERES / PESO LIVRE
# =====================================================================

@ex('crucifixo_com_halteres')
def _dumbbell_fly():
    p = Pic()
    cx = 100
    p.rect(cx - 16, 40, 32, 120, fill=EQD)                  # banco visto de cima
    j = p.front_fig(cx, 140, 74, wr_r=pt(162, 80), an_r=pt(118, 182), eb=1)
    p.dumbbell_end(j['wrist_r'])
    p.dumbbell_end(j['wrist_l'])
    p.arrow([pt(176, 102), pt(170, 62), pt(140, 44)])
    p.arrow([pt(24, 102), pt(30, 62), pt(60, 44)])
    p.floor = False
    return p


@ex('supino_declinado')
def _decline_press():
    p = Pic()
    # banco declinado: cabeça mais baixa que o quadril
    p.bar_rect(pt(34, 132), pt(136, 110), 9)
    p.line([(84, 122), (84, FL)], EQ, 4)
    p.rect(146, 96, 14, 14, fill=EQD)                       # trava das pernas
    hip, sh = pt(118, 108), pt(72, 120)
    j = p.side(hip, sh, wrist=pt(74, 72), wrist2=pt(72, 73), ankle=pt(152, 126),
               ankle2=pt(148, 128), eb=-1, kb=-1, foot=-90)
    p.plate(j['wrist'])
    p.arrow([pt(100, 98), pt(100, 72)])
    return p


@ex('pullover_com_halter')
def _pullover():
    p = Pic()
    p.bench(36, 150, 130)
    hip, sh = pt(112, 123), pt(64, 123)
    j = p.side(hip, sh, wrist=pt(18, 106), wrist2=pt(20, 108), ankle=pt(150, 177),
               ankle2=pt(144, 177), eb=1)
    p.dumbbell(j['wrist'], 90, size=0.8)
    p.arrow([pt(28, 76), pt(46, 54), pt(72, 50)])
    return p


@ex('encolhimento_com_halteres')
def _shrug():
    p = Pic()
    j = p.front_fig(100, 106, 58, wr_r=pt(124, 112), an_r=pt(116, 178), eb=1)
    p.dumbbell(j['wrist_r'], 90, size=0.85)
    p.dumbbell(j['wrist_l'], 90, size=0.85)
    p.arrow([pt(140, 52), pt(140, 30)])
    p.arrow([pt(60, 52), pt(60, 30)])
    return p


@ex('rosca_concentrada')
def _concentration_curl():
    p = Pic()
    p.rect(40, 130, 60, 9, fill=EQD)
    p.line([(70, 139), (70, FL)], EQ, 4)
    hip, sh = pt(70, 124), pt(108, 96)
    j = p.side(hip, sh, wrist=pt(128, 94), wrist2=pt(116, 128), ankle=pt(126, 177),
               ankle2=pt(118, 177), eb=1, eb2=1, kb=-1)
    p.dumbbell_end(j['wrist'])
    p.arrow([pt(152, 140), pt(162, 116), pt(150, 92)])
    return p


# =====================================================================
# EM CASA
# =====================================================================

@ex('agachamento_com_salto')
def _jump_squat():
    p = Pic()
    hip, sh = pt(96, 102), pt(100, 55)
    p.side(hip, sh, wrist=pt(116, 10), wrist2=pt(112, 12), ankle=pt(96, 164),
           ankle2=pt(90, 166), eb=-1, kb=-1, foot=50)
    p.arrow([pt(152, 150), pt(152, 110)])
    p.line([pt(70, 176), pt(80, 176)], EQ, 3)
    p.line([pt(112, 176), pt(122, 176)], EQ, 3)
    return p


@ex('cadeirinha_na_parede')
def _wall_sit():
    p = Pic()
    p.rect(30, 20, 12, 162, fill=EQF)                       # parede
    hip, sh = pt(52, 134), pt(50, 86)
    p.side(hip, sh, wrist=pt(84, 132), ankle=pt(92, 178), ankle2=pt(88, 178),
           eb=1, kb=-1)
    p.arrow([pt(140, 84), pt(160, 98), pt(140, 112)])
    return p


@ex('ponte_unilateral')
def _single_leg_bridge():
    p = Pic()
    _mat(p)
    hip, sh = pt(106, 140), pt(60, 158)
    p.side(hip, sh, wrist=pt(96, 168), ankle=pt(146, 172), ankle2=pt(172, 102),
           eb=1, kb=-1, kb2=-1, foot2=-40, head=pt(42, 160))
    p.arrow([pt(106, 120), pt(106, 96)])
    return p


@ex('afundo_reverso')
def _reverse_lunge():
    p = Pic()
    hip, sh = pt(98, 128), pt(100, 80)
    p.side(hip, sh, wrist=pt(102, 150), wrist2=pt(96, 150), ankle=pt(136, 178),
           ankle2=pt(58, 170), eb=1, kb=-1, kb2=-1, foot2=60)
    p.arrow([pt(80, 40), pt(40, 40)])
    return p


@ex('superman')
def _superman():
    p = Pic()
    _mat(p)
    hip, sh = pt(108, 164), pt(62, 152)
    p.side(hip, sh, wrist=pt(16, 128), wrist2=pt(18, 132), ankle=pt(178, 144),
           ankle2=pt(176, 148), eb=-1, kb=1, foot=10, head=pt(46, 142))
    p.arrow([pt(36, 108), pt(36, 92)])
    p.arrow([pt(170, 124), pt(170, 108)])
    return p


@ex('remada_invertida_na_mesa')
def _table_row():
    p = Pic()
    p.rect(20, 90, 82, 9, fill=EQD)                         # tampo
    p.line([(28, 99), (28, FL)], EQ, 4)
    p.line([(94, 99), (94, FL)], EQ, 4)
    ank = pt(172, 172)
    hip = pt(120, 146)
    sh = polar(hip, angle(ank, hip), 48)
    p.side(hip, sh, wrist=pt(78, 96), wrist2=pt(76, 96), ankle=ank, eb=1, foot=-70)
    p.arrow([pt(136, 110), pt(122, 92)])
    return p


@ex('flexao_pike')
def _pike_pushup():
    p = Pic()
    _mat(p)
    hip = pt(104, 88)
    p.side(hip, pt(72, 128), wrist=pt(60, 172), ankle=pt(150, 172), ankle2=pt(146, 172),
           eb=1, kb=-1, foot=0)
    p.arrow([pt(36, 112), pt(36, 140)])
    return p


@ex('flexao_arqueiro')
def _archer_pushup():
    p = Pic()
    _mat(p)
    # visto de frente (pela cabeça): mãos bem abertas no chão, o peso desce
    # para o braço dobrado e o outro fica estendido
    p.front_fig(110, 162, 144, wr_r=pt(140, 174), wr_l=pt(52, 174), eb=1)
    p.arrow([pt(96, 70), pt(140, 70)])
    return p


@ex('canoinha_hollow_hold')
def _hollow_hold():
    p = Pic()
    _mat(p)
    hip, sh = pt(104, 166), pt(60, 150)
    p.side(hip, sh, wrist=pt(12, 128), wrist2=pt(14, 130), ankle=pt(178, 140),
           ankle2=pt(176, 142), eb=-1, kb=1, foot=-10, head=pt(44, 140))
    p.arrow([pt(80, 110), pt(104, 104), pt(128, 110)])
    return p


@ex('rosca_com_elastico')
def _band_curl():
    p = Pic()
    hip, sh = pt(98, 106), pt(98, 59)
    j = p.side(hip, sh, wrist=pt(128, 76), wrist2=pt(126, 78), ankle=pt(102, 178),
               ankle2=pt(92, 178), eb=1)
    p.line([pt(108, 180), j['wrist']], BAND, 3.5, layer='front')
    p.handle(j['wrist'], 0)
    p.arrow([pt(146, 118), pt(158, 96), pt(146, 72)])
    return p


@ex('remada_com_elastico')
def _band_row():
    p = Pic()
    _mat(p)
    hip, sh = pt(64, 166), pt(64, 118)
    j = p.side(hip, sh, wrist=pt(86, 140), wrist2=pt(84, 142), ankle=pt(160, 168),
               ankle2=pt(156, 168), eb=1, kb=-1, foot=-80)
    a = j['ankle']
    p.line([j['wrist'], pt(a[0] + 4, a[1] - 8), pt(j['wrist'][0] - 2, j['wrist'][1] + 4)],
           BAND, 3.5, layer='front')
    p.arrow([pt(132, 114), pt(104, 114)])
    return p


@ex('desenvolvimento_com_elastico')
def _band_press():
    p = Pic()
    cx = 100
    j = p.front_fig(cx, 106, 58, wr_r=pt(132, 14), an_r=pt(116, 178), eb=-1)
    for s in ('r', 'l'):
        w = j['wrist_' + s]
        an = j['ankle_' + s]
        p.line([pt(an[0], an[1] + 2), w], BAND, 3.5, layer='front')
        p.handle(w, 0)
    p.arrow([pt(170, 60), pt(170, 30)])
    return p
