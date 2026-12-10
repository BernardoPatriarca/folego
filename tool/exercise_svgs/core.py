"""Primitivas dos pictogramas do Fôlego.

Todos os desenhos usam o mesmo boneco (proporções fixas, traço redondo),
a mesma paleta e o mesmo chão. Coordenadas num quadro de 200 x 200, com y
para baixo. Ângulos em graus: 0 = direita, 90 = para baixo, -90 = para cima.
"""
import math

# Paleta (tema escuro do app).
LIME = '#C6F432'      # corpo (lado de perto)
DIM = '#7E9628'       # membros do lado de longe
EQ = '#A9B3BF'        # contorno de equipamento
EQF = '#3E4A59'       # preenchimento de equipamento
EQD = '#56657A'       # estofado / partes médias
ACC = '#FF8A3D'       # seta de movimento
FLOOR = '#323C49'

# Proporções do boneco.
T = 48     # quadril -> ombro
NECK = 6
HR = 10.5  # raio da cabeça
UA = 27    # braço
FA = 25    # antebraço
TH = 38    # coxa
SH = 37    # canela
FT = 12    # pé
LIMB_W = 9
TORSO_W = 13

FL = 182   # linha do chão


def pt(x, y):
    return (float(x), float(y))


def polar(p, ang, length):
    a = math.radians(ang)
    return (p[0] + length * math.cos(a), p[1] + length * math.sin(a))


def dist(a, b):
    return math.hypot(b[0] - a[0], b[1] - a[1])


def angle(a, b):
    return math.degrees(math.atan2(b[1] - a[1], b[0] - a[0]))


def lerp(a, b, t):
    return (a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t)


def limb(a, c, l1, l2, bend):
    """Junta do meio (joelho/cotovelo) por cinemática inversa.

    bend = +1 ou -1 escolhe para que lado a junta dobra.
    """
    d = dist(a, c)
    base = angle(a, c)
    if d >= l1 + l2 - 0.01:
        return polar(a, base, l1)
    d = max(d, abs(l1 - l2) + 0.01)
    cos_a = (l1 * l1 + d * d - l2 * l2) / (2 * l1 * d)
    cos_a = max(-1.0, min(1.0, cos_a))
    return polar(a, base + bend * math.degrees(math.acos(cos_a)), l1)


def reach(a, c, l1, l2):
    """Ponto final real (se o alvo estiver longe demais, para no alcance)."""
    d = dist(a, c)
    if d <= l1 + l2:
        return c
    return polar(a, angle(a, c), l1 + l2)


def fmt(p):
    return f'{p[0]:.1f},{p[1]:.1f}'


class Pic:
    def __init__(self):
        self.back = []    # equipamento atrás do boneco
        self.body = []
        self.front = []   # equipamento na frente do boneco
        self.floor = True
        self.body_transform = None

    # ---------- primitivas ----------
    @staticmethod
    def _line(pts, color, w, dash=None, opacity=None):
        d = 'M' + ' L'.join(fmt(p) for p in pts)
        extra = f' stroke-dasharray="{dash}"' if dash else ''
        if opacity is not None:
            extra += f' opacity="{opacity}"'
        return (f'<path d="{d}" fill="none" stroke="{color}" stroke-width="{w}" '
                f'stroke-linecap="round" stroke-linejoin="round"{extra}/>')

    def line(self, pts, color=EQ, w=5, layer='back', dash=None):
        getattr(self, layer).append(self._line(pts, color, w, dash))

    def rect(self, x, y, w, h, fill=EQF, stroke=EQ, sw=3, r=3, layer='back',
             rot=None):
        tr = ''
        if rot is not None:
            tr = f' transform="rotate({rot[0]:.1f} {rot[1]:.1f} {rot[2]:.1f})"'
        getattr(self, layer).append(
            f'<rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{h:.1f}" '
            f'rx="{r}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}"{tr}/>')

    def bar_rect(self, a, b, thick, fill=EQD, stroke=EQ, sw=3, layer='back'):
        """Retângulo de espessura `thick` ao longo do segmento a-b (estofado)."""
        ang = angle(a, b)
        n = (math.cos(math.radians(ang + 90)), math.sin(math.radians(ang + 90)))
        h = thick / 2
        pts = [(a[0] + n[0] * h, a[1] + n[1] * h), (b[0] + n[0] * h, b[1] + n[1] * h),
               (b[0] - n[0] * h, b[1] - n[1] * h), (a[0] - n[0] * h, a[1] - n[1] * h)]
        d = 'M' + ' L'.join(fmt(p) for p in pts) + ' Z'
        getattr(self, layer).append(
            f'<path d="{d}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}" '
            f'stroke-linejoin="round"/>')

    def circle(self, c, r, fill=EQF, stroke=EQ, sw=3, layer='front'):
        getattr(self, layer).append(
            f'<circle cx="{c[0]:.1f}" cy="{c[1]:.1f}" r="{r}" fill="{fill}" '
            f'stroke="{stroke}" stroke-width="{sw}"/>')

    # ---------- equipamento ----------
    def plate(self, c, r=15, layer='front'):
        """Barra vista de lado: anilha."""
        self.circle(c, r, layer=layer)
        self.circle(c, 3.5, fill=EQ, stroke=EQ, sw=1, layer=layer)

    def dumbbell_end(self, c, layer='front'):
        """Halter visto de ponta."""
        self.circle(c, 7.5, layer=layer)
        self.circle(c, 2.5, fill=EQ, stroke=EQ, sw=1, layer=layer)

    def dumbbell(self, c, ang=0, layer='front', size=1.0):
        """Halter de perfil (pegador + duas anilhas) ao longo de `ang`."""
        L = 13 * size
        a = polar(c, ang + 180, L)
        b = polar(c, ang, L)
        self.line([a, b], EQ, 3.5, layer=layer)
        for p in (a, b):
            self.bar_rect(polar(p, ang + 90, 7 * size), polar(p, ang - 90, 7 * size),
                          6 * size, fill=EQF, layer=layer)

    def barbell_front(self, y, x1, x2, layer='front'):
        """Barra vista de frente (horizontal) com anilhas nas pontas."""
        self.line([(x1, y), (x2, y)], EQ, 4, layer=layer)
        for x in (x1 + 5, x2 - 5):
            self.rect(x - 4, y - 15, 8, 30, r=2, layer=layer)

    def bench(self, x1, x2, top, h=8, legs=True):
        if legs:
            for x in (x1 + 10, x2 - 10):
                self.line([(x, top + h), (x, FL)], EQ, 4)
        self.rect(x1, top, x2 - x1, h, fill=EQD)

    def box(self, x1, x2, top):
        self.rect(x1, top, x2 - x1, FL - top, fill=EQF, r=3)

    def stack(self, x, top=24, w=22):
        """Coluna de polia (estrutura + pilha de pesos)."""
        self.rect(x - w / 2, top, w, FL - top, fill=EQF, r=3)
        for i in range(5):
            yy = FL - 14 - i * 9
            self.line([(x - w / 2 + 5, yy), (x + w / 2 - 5, yy)], EQD, 3)

    def pulley(self, c):
        self.circle(c, 5.5, fill=EQD, stroke=EQ, sw=2.5, layer='back')

    def cable(self, a, b):
        self.line([a, b], EQ, 2.2, layer='back')

    def handle(self, c, ang=90, layer='front'):
        self.line([polar(c, ang, -7), polar(c, ang, 7)], EQ, 4.5, layer=layer)

    def rope(self, c, ang=90, layer='front'):
        a = polar(c, ang - 20, 12)
        b = polar(c, ang + 20, 12)
        self.line([a, c, b], EQ, 4, layer=layer)

    def arrow(self, pts, color=ACC, w=3.5):
        """Seta de movimento (polilinha suave) com ponta no último ponto."""
        if len(pts) == 3:
            d = f'M{fmt(pts[0])} Q{fmt(pts[1])} {fmt(pts[2])}'
            tail_dir = angle(pts[1], pts[2])
        else:
            d = 'M' + ' L'.join(fmt(p) for p in pts)
            tail_dir = angle(pts[-2], pts[-1])
        self.front.append(
            f'<path d="{d}" fill="none" stroke="{color}" stroke-width="{w}" '
            f'stroke-linecap="round" stroke-linejoin="round"/>')
        tip = pts[-1]
        l = polar(tip, tail_dir + 150, 8)
        r = polar(tip, tail_dir - 150, 8)
        self.front.append(
            f'<path d="M{fmt(l)} L{fmt(tip)} L{fmt(r)}" fill="none" stroke="{color}" '
            f'stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round"/>')

    # ---------- boneco de perfil ----------
    def side(self, hip, sh, wrist=None, wrist2=None, ankle=None, ankle2=None,
             kb=-1, kb2=None, eb=1, eb2=None, foot=0, foot2=None, head=None):
        """Boneco de perfil. `*2` = lado de longe (desenhado mais escuro)."""
        kb2 = kb if kb2 is None else kb2
        eb2 = eb if eb2 is None else eb2
        foot2 = foot if foot2 is None else foot2
        joints = {}

        def leg(ank, bend, ft, color):
            ank = reach(hip, ank, TH, SH)
            knee = limb(hip, ank, TH, SH, bend)
            toe = polar(ank, ft, FT)
            self.body.append(self._line([hip, knee, ank, toe], color, LIMB_W))
            return knee, ank

        def arm(wr, bend, color):
            wr = reach(sh, wr, UA, FA)
            elbow = limb(sh, wr, UA, FA, bend)
            self.body.append(self._line([sh, elbow, wr], color, LIMB_W))
            return elbow, wr

        if ankle2 is not None:
            joints['knee2'], joints['ankle2'] = leg(ankle2, kb2, foot2, DIM)
        if wrist2 is not None:
            joints['elbow2'], joints['wrist2'] = arm(wrist2, eb2, DIM)
        self.body.append(self._line([hip, sh], LIME, TORSO_W))
        if ankle is not None:
            joints['knee'], joints['ankle'] = leg(ankle, kb, foot, LIME)
        if head is None:
            head = polar(sh, angle(hip, sh), NECK + HR)
        self.body.append(self._line([sh, polar(sh, angle(sh, head), NECK + 2)], LIME, 8))
        self.body.append(f'<circle cx="{head[0]:.1f}" cy="{head[1]:.1f}" r="{HR}" fill="{LIME}"/>')
        if wrist is not None:
            joints['elbow'], joints['wrist'] = arm(wrist, eb, LIME)
        joints['head'] = head
        return joints

    # ---------- boneco de frente ----------
    def front_fig(self, cx, hip_y, sh_y, wr_r=None, wr_l=None, an_r=None,
                  an_l=None, eb=-1, kb=-1, head_dy=0, sh_w=17, hip_w=10):
        """Boneco de frente. Pulsos/tornozelos do lado direito do desenho;
        o esquerdo é espelhado se não for dado."""
        def mirror(p):
            return None if p is None else (2 * cx - p[0], p[1])
        wr_l = mirror(wr_r) if wr_l is None else wr_l
        an_l = mirror(an_r) if an_l is None else an_l
        shr, shl = (cx + sh_w, sh_y), (cx - sh_w, sh_y)
        hr, hl = (cx + hip_w, hip_y), (cx - hip_w, hip_y)
        joints = {}
        for side_, h, an, b in (('r', hr, an_r, kb), ('l', hl, an_l, -kb)):
            if an is None:
                continue
            an = reach(h, an, TH, SH)
            k = limb(h, an, TH, SH, b)
            foot_dir = 0 if side_ == 'r' else 180
            toe = polar(an, foot_dir, FT * 0.6)
            self.body.append(self._line([h, k, an, toe], LIME, LIMB_W))
            joints['knee_' + side_], joints['ankle_' + side_] = k, an
        torso = [shl, shr, hr, hl]
        d = 'M' + ' L'.join(fmt(p) for p in torso) + ' Z'
        self.body.append(f'<path d="{d}" fill="{LIME}" stroke="{LIME}" '
                         f'stroke-width="7" stroke-linejoin="round"/>')
        head = (cx, sh_y - NECK - HR - 2 + head_dy)
        self.body.append(self._line([(cx, sh_y), (cx, head[1])], LIME, 8))
        self.body.append(f'<circle cx="{head[0]:.1f}" cy="{head[1]:.1f}" r="{HR}" fill="{LIME}"/>')
        for side_, s, wr, b in (('r', shr, wr_r, eb), ('l', shl, wr_l, -eb)):
            if wr is None:
                continue
            wr = reach(s, wr, UA, FA)
            e = limb(s, wr, UA, FA, b)
            self.body.append(self._line([s, e, wr], LIME, LIMB_W))
            joints['elbow_' + side_], joints['wrist_' + side_] = e, wr
        joints['head'] = head
        joints['sh_r'], joints['sh_l'] = shr, shl
        return joints

    def svg(self):
        parts = ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 200">']
        if self.floor:
            parts.append(self._line([(16, FL + 4), (184, FL + 4)], FLOOR, 4))
        parts += self.back
        if self.body_transform:
            parts.append(f'<g transform="{self.body_transform}">')
            parts += self.body
            parts.append('</g>')
        else:
            parts += self.body
        parts += self.front
        parts.append('</svg>')
        return '\n'.join(parts) + '\n'
