"""Draws the stand-in art (SVG) used until the painted images arrive. Run: python3 tools/art/placeholders.py"""
import os, random
R=os.path.join(os.path.dirname(__file__),'..','..','assets')
def w(p,s,box=256):
    open(os.path.join(R,p+'.svg'),'w').write(f'<svg xmlns="http://www.w3.org/2000/svg" width="{box}" height="{box}" viewBox="0 0 256 256">{s}</svg>')
def lg(i,a,b,c,x2=1,y2=1): return f'<linearGradient id="{i}" x1="0" y1="0" x2="{x2}" y2="{y2}"><stop offset="0" stop-color="{a}"/><stop offset=".5" stop-color="{b}"/><stop offset="1" stop-color="{c}"/></linearGradient>'
# metal light/mid/dark, grip, trim
T=[('#b08a68','#7d5a41','#4a3326','#5b4636','#6e4a35'),('#d99b6c','#a8683f','#61371f','#5a3a26','#8a6a4a'),('#f3d08a','#c08a3e','#6d461a','#6b2a1d','#e0b45c'),('#f2f5f7','#9fb0bb','#4c5a66','#7a1f1a','#d9a441'),('#fffbe8','#b9c4dc','#4b4d7a','#5a1240','#ffcf4d')]
O='stroke="#1a100b" stroke-width="5" stroke-linejoin="round" stroke-linecap="round"'
def blade(p): return f'<path d="{p}" fill="url(#m)" {O}/>'
def rot(s,a=45): return f'<g transform="rotate({a} 128 128)">{s}</g>'
def hilt(y,t,wide=34): return f'<rect x="{128-wide}" y="{y}" width="{2*wide}" height="14" rx="6" fill="{t[4]}" {O}/><rect x="119" y="{y+14}" width="18" height="40" rx="6" fill="{t[3]}" {O}/><circle cx="128" cy="{y+62}" r="12" fill="{t[4]}" {O}/>'
def items(t):
    pole=f'<rect x="122" y="62" width="12" height="184" rx="5" fill="{t[3]}" {O}/>'
    gem=f'<circle cx="128" cy="150" r="7" fill="#d8324a" {O}/>' if t is T[4] else ''
    d={}
    d['gladius']=rot(blade('M112 168V60L128 18L144 60V168Z')+'<path d="M128 40V160" stroke="#fff" stroke-opacity=".5" stroke-width="4"/>'+hilt(168,t)+gem.replace('150','175'))
    d['spatha']=rot(blade('M116 178V40L128 4L140 40V178Z')+'<path d="M128 26V170" stroke="#fff" stroke-opacity=".5" stroke-width="3"/>'+hilt(178,t,28))
    d['sica']=rot(blade('M114 170C112 128 120 108 150 84C164 70 168 48 160 24C196 62 186 104 158 126C144 140 142 152 142 170Z')+hilt(168,t,26))
    d['pugio']=rot(blade('M108 150C100 116 112 96 128 48C144 96 156 116 148 150Z')+'<path d="M128 70V146" stroke="#fff" stroke-opacity=".5" stroke-width="4"/>'+hilt(150,t,26))
    d['hasta']=rot(pole+blade('M128 6C146 34 146 56 134 84H122C110 56 110 34 128 6Z')+f'<rect x="116" y="82" width="24" height="12" rx="4" fill="{t[4]}" {O}/>')
    d['trident']=rot(pole+f'<path d="M128 14V84M92 30V60Q92 86 128 86Q164 86 164 60V30" fill="none" stroke="#1a100b" stroke-width="22" stroke-linecap="round"/><path d="M128 14V84M92 30V60Q92 86 128 86Q164 86 164 60V30" fill="none" stroke="url(#m)" stroke-width="12" stroke-linecap="round"/>')
    d['axe']=rot(f'<rect x="121" y="30" width="14" height="210" rx="6" fill="{t[3]}" {O}/>'+blade('M134 44C170 30 194 40 204 26C214 70 206 106 192 124C180 104 160 98 134 100Z')+blade('M122 50L98 60V84L122 92Z'))
    d['mace']=rot(f'<rect x="120" y="100" width="16" height="142" rx="6" fill="{t[3]}" {O}/>'+''.join(f'<path d="M116 {60} L128 {4} L140 60Z" transform="rotate({a} 128 72)" fill="url(#m)" {O}/>' for a in range(0,360,45))+f'<circle cx="128" cy="72" r="34" fill="url(#m)" {O}/>')
    net=''.join(f'<path d="M{40+i*22} 50Q{60+i*17} 130 {78+i*12} 206M40 {60+i*22}Q128 {90+i*22} 216 {60+i*22}" fill="none" stroke="{t[0]}" stroke-width="5"/>' for i in range(8))
    d['net']=f'<defs><clipPath id="c"><path d="M32 60Q128 20 224 60Q214 160 128 226Q42 160 32 60Z"/></clipPath></defs><g clip-path="url(#c)"><rect width="256" height="256" fill="{t[2]}" fill-opacity=".55"/>{net}</g><path d="M32 60Q128 20 224 60Q214 160 128 226Q42 160 32 60Z" fill="none" stroke="{t[0]}" stroke-width="8"/>'+''.join(f'<circle cx="{x}" cy="{y}" r="10" fill="url(#m)" {O}/>' for x,y in((32,60),(224,60),(128,226),(58,140),(198,140),(128,34)))
    d['scutum']=f'<path d="M62 26Q128 6 194 26V230Q128 250 62 230Z" fill="{["#6b4a34","#7c4a2c","#8f2318","#8f1d1d","#6d1030"][T.index(t)]}" {O}/><path d="M62 26Q128 6 194 26V230Q128 250 62 230Z" fill="none" stroke="url(#m)" stroke-width="12"/><path d="M128 40V216M84 128H172M92 60L164 196M164 60L92 196" stroke="{t[4]}" stroke-width="7"/><circle cx="128" cy="128" r="30" fill="url(#m)" {O}/>'+(gem.replace('150','128').replace('r="7"','r="12"'))
    d['parma']=f'<circle cx="128" cy="128" r="104" fill="url(#m)" {O}/><circle cx="128" cy="128" r="80" fill="{["#6b4a34","#7c4a2c","#1f4f57","#1c4a63","#2c1c5a"][T.index(t)]}" {O}/>'+''.join(f'<path d="M128 56L138 100L128 116L118 100Z" transform="rotate({a} 128 128)" fill="{t[4]}"/>' for a in range(0,360,45))+f'<circle cx="128" cy="128" r="26" fill="url(#m)" {O}/>'+(gem.replace('150','128').replace('r="7"','r="11"'))
    crest='#8d3a2a' if t in T[:2] else '#c4271c'
    d['helmet_murmillo']=f'<path d="M50 96C60 10 190 0 214 92L196 84C180 40 84 44 72 100Z" fill="{crest}" {O}/><path d="M60 128C58 60 100 42 128 42C160 42 198 60 196 128V196Q164 236 128 238Q92 236 60 196Z" fill="url(#m)" {O}/><path d="M24 128Q128 88 232 128Q226 150 196 146Q128 122 60 146Q30 150 24 128Z" fill="{t[4]}" {O}/>'+''.join(f'<circle cx="{x}" cy="{y}" r="7" fill="#150c08"/>' for x in(84,102,154,172) for y in(162,180))+f'<path d="M128 132V236" stroke="#1a100b" stroke-width="6"/>'
    d['helmet_thraex']=f'<path d="M66 120C44 60 80 16 150 10C180 12 176 34 156 34C190 40 214 70 206 112C180 66 110 56 66 120Z" fill="{crest}" {O}/><path d="M62 134C62 74 96 56 128 56C164 56 196 78 194 134L188 214Q170 232 150 236L144 176H112L106 236Q84 232 68 214Z" fill="url(#m)" {O}/><path d="M44 134Q128 104 212 134L206 150Q128 126 50 150Z" fill="{t[4]}" {O}/><path d="M80 158H112V172H84ZM176 158H144V172H172Z" fill="#150c08"/>'
    d['cuirass']=f'<path d="M70 30L104 46Q128 62 152 46L186 30L222 74L196 104V214Q128 246 60 214V104L34 74Z" fill="url(#m)" {O}/><path d="M128 62V226M72 112Q100 142 128 118Q156 142 184 112M88 160Q108 168 128 160Q148 168 168 160M92 190Q110 198 128 190Q146 198 164 190" fill="none" stroke="#1a100b" stroke-opacity=".6" stroke-width="6"/><path d="M70 30L104 46Q128 62 152 46L186 30" fill="none" stroke="{t[4]}" stroke-width="8"/>'+gem.replace('150','82').replace('r="7"','r="11"')
    d['manica']=rot(''.join(f'<path d="M{84+i*2} {24+i*30}Q128 {6+i*30} {172-i*2} {24+i*30}V{58+i*30}Q128 {40+i*30} {84+i*2} {58+i*30}Z" fill="url(#m)" {O}/>' for i in range(7)[::-1])+f'<path d="M96 60V214M160 60V214" stroke="{t[4]}" stroke-width="6"/>',30)
    d['greaves']=''.join(f'<g transform="translate({x} 0)"><path d="M40 34Q70 14 100 34Q112 110 92 226H50Q28 110 40 34Z" fill="url(#m)" {O}/><path d="M70 30V220M44 70Q70 54 98 70" fill="none" stroke="{t[4]}" stroke-width="7"/></g>' for x in(-8,116))
    return d
for i,t in enumerate(T):
    for k,s in items(t).items(): w(f'art/items/{k}_t{i+1}',f'<defs>{lg("m",*t[:3])}</defs>{s}')
N={'roman':('#d9a27a','#3a2419','#8f2318'),'thracian':('#cf9a72','#4b2c1a','#5b3a7a'),'gaul':('#e9b995','#a24a1c','#2f6b4f'),'german':('#eec6a4','#d8b061','#3b5a7a'),'nubian':('#6b4028','#160d0a','#c27a1e'),'greek':('#c98f63','#24170f','#2a5f8a'),'syrian':('#b57a50','#1c120d','#8a2c5e'),'briton':('#f0cdb2','#7a3b1d','#27566b')}
def shade(c,f): return '#'+''.join('%02x'%max(0,min(255,int(int(c[i:i+2],16)*f))) for i in(1,3,5))
for n,(sk,hr,bg) in N.items():
    for k in(1,2,3,4):
        h=hr if k!=3 else shade(hr,1.0) ; g='#8d8378'
        if k==3: h=g if n not in('nubian',) else '#6d6660'
        D=f'<defs><radialGradient id="b" cx=".5" cy=".35" r=".8"><stop offset="0" stop-color="{shade(bg,1.35)}"/><stop offset="1" stop-color="{shade(bg,.28)}"/></radialGradient>{lg("s",shade(sk,1.12),sk,shade(sk,.55),1,.3)}{lg("c",shade(bg,.9),shade(bg,.6),shade(bg,.3))}</defs>'
        body=f'<path d="M14 256Q22 196 92 184H164Q234 196 242 256Z" fill="url(#s)"/><path d="M14 256Q20 206 70 190L120 256ZM242 256Q236 206 186 190L176 256Z" fill="url(#c)"/><path d="M104 150H152V196Q128 214 104 196Z" fill="{shade(sk,.62)}"/>'
        jaw=30 if k in(2,3) else 24
        if k==4: jaw=20
        face=f'<path d="M80 92Q80 44 128 42Q176 44 176 92Q178 134 {128+jaw} 164Q128 178 {128-jaw} 164Q78 134 80 92Z" fill="url(#s)"/><path d="M76 96q-10 2-6 18q4 14 12 12ZM180 96q10 2 6 18q-4 14-12 12Z" fill="{shade(sk,.8)}"/>'
        eye=''.join(f'<path d="M{x-12} 104q12-9 24 0q-12 8-24 0Z" fill="#f3e8da"/><circle cx="{x+1}" cy="104" r="4.6" fill="#241711"/><path d="M{x-14} {92 if k!=3 else 94}q14-{9 if k!=1 else 7} 28 {2 if x<128 else -2}" stroke="{shade(h,.8)}" stroke-width="{7 if k!=4 else 4}" fill="none" stroke-linecap="round"/>' for x in(106,150))
        nose=f'<path d="M128 98Q124 120 119 128Q128 136 138 128" fill="none" stroke="{shade(sk,.55)}" stroke-width="4" stroke-linecap="round"/><path d="M112 148Q128 {152 if k!=1 else 156} 144 148" fill="none" stroke="{shade(sk,.42)}" stroke-width="5" stroke-linecap="round"/>'
        beard='' 
        if k in(2,3): beard=f'<path d="M80 112Q84 176 128 {186 if k==2 else 204}Q172 176 176 112Q170 138 150 138Q128 130 106 138Q86 138 80 112Z" fill="{h}"/><path d="M112 149Q128 154 144 149" stroke="{shade(sk,.45)}" stroke-width="5" fill="none"/>'
        if n=='gaul' and k==1: beard=f'<path d="M128 136Q104 136 96 164Q112 148 128 146Q144 148 160 164Q152 136 128 136Z" fill="{h}"/>'
        hair={1:'M76 96Q70 30 128 28Q186 30 180 96Q172 66 150 64Q128 74 104 62Q84 70 76 96Z',2:'M74 100Q62 22 128 22Q194 22 182 100Q176 62 128 60Q80 62 74 100Z',3:'M78 88Q74 36 128 34Q182 36 178 88Q172 62 128 58Q84 62 78 88Z',4:'M74 170Q52 24 128 22Q204 24 182 170Q176 100 160 70Q128 50 98 72Q80 100 74 170Z'}[k]
        if n=='german' and k<4: hair+='M168 40q40-14 34 16q-10 20-34 4Z'
        if n in('gaul','thracian') and k==2: hair+='M74 92Q58 150 78 190Q86 150 82 110ZM182 92Q198 150 178 190Q170 150 174 110Z'
        ex=''
        if k==3: ex+=f'<path d="M150 78L164 134" stroke="{shade(sk,1.25)}" stroke-width="5" stroke-linecap="round"/>'
        if n=='nubian': ex+='<circle cx="74" cy="128" r="7" fill="none" stroke="#f0c04a" stroke-width="4"/>'
        if n=='briton': ex+='<path d="M88 118q12 14 22 8M146 126q14 6 22-8M118 60q10-8 20 0" stroke="#2d7fb0" stroke-width="5" fill="none" opacity=".75"/>'
        if n=='gaul': ex+='<path d="M96 192Q128 222 160 192" stroke="#e2b04a" stroke-width="9" fill="none"/>'
        if n=='thracian': ex+='<path d="M92 130l10 6M92 138l10 6M164 130l-10 6" stroke="#2b1a33" stroke-width="4"/>'
        rim='<path d="M176 60Q186 120 156 162" stroke="#ffd89a" stroke-opacity=".55" stroke-width="5" fill="none" stroke-linecap="round"/>'
        w(f'art/portraits/{n}_{k}',D+'<rect width="256" height="256" fill="url(#b)"/>'+body+face+beard+f'<path d="{hair}" fill="{h}"/>'+eye+nose+ex+rim,384)
# interface icons: plain cream shapes, tinted in the game
I={
'coin':'<circle cx="128" cy="128" r="96" fill="#d99a2b"/><circle cx="128" cy="128" r="96" fill="none" stroke="#7a4d12" stroke-width="12"/><circle cx="128" cy="128" r="70" fill="#f4c95d"/><path d="M100 160q-6-70 32-72q34 6 24 40q-8 28-20 34" fill="#b97a1c"/>',
'gem':'<path d="M70 48H186L236 108L128 226L20 108Z" fill="#3fb6d6"/><path d="M70 48L92 108L128 226L20 108Z" fill="#1f86ad"/><path d="M186 48L164 108L128 226L236 108Z" fill="#7fe0f2"/><path d="M92 108H164L128 48Z" fill="#c9f6ff"/>',
'heart':'<path d="M128 222C-20 120 50 20 128 82C206 20 276 120 128 222Z" fill="#fff"/>',
'bolt':'<path d="M150 14L52 144H116L98 242L206 104H138Z" fill="#fff"/>',
'link':'<path d="M128 24L216 56V124Q212 200 128 236Q44 200 40 124V56Z" fill="#fff"/><path d="M128 176C62 130 92 84 128 112C164 84 194 130 128 176Z" fill="#2a1c16"/>',
'smile':'<circle cx="128" cy="128" r="100" fill="#fff"/><circle cx="94" cy="104" r="13" fill="#2a1c16"/><circle cx="162" cy="104" r="13" fill="#2a1c16"/><path d="M76 146Q128 210 180 146" stroke="#2a1c16" stroke-width="16" fill="none" stroke-linecap="round"/>',
'star':'<path d="M128 18L160 92L240 98L178 150L198 230L128 186L58 230L78 150L16 98L96 92Z" fill="#fff"/>',
'sword':'<path d="M216 20L224 40L112 164L92 144Z M66 128L128 190L114 204L94 192L52 236L20 204L64 162L52 142Z" fill="#fff"/>',
'shield':'<path d="M128 18L222 50V124Q218 204 128 240Q38 204 34 124V50Z" fill="#fff"/>',
'skull':'<path d="M128 22C60 22 30 70 34 120C36 152 60 164 66 180V214H190V180C196 164 220 152 222 120C226 70 196 22 128 22Z" fill="#fff"/><circle cx="90" cy="122" r="24" fill="#2a1c16"/><circle cx="166" cy="122" r="24" fill="#2a1c16"/><path d="M128 140L142 170H114Z" fill="#2a1c16"/>',
'trophy':'<path d="M72 28H184V56H224Q226 122 170 134Q156 158 140 162V194H180V226H76V194H116V162Q100 158 86 134Q30 122 32 56H72ZM72 78H54Q56 102 76 110ZM184 78V110Q200 102 202 78Z" fill="#fff"/>',
'home':'<path d="M128 20L236 84V106H20V84ZM40 120H68V204H40ZM94 120H122V204H94ZM134 120H162V204H134ZM188 120H216V204H188ZM20 214H236V238H20Z" fill="#fff"/>',
'team':'<circle cx="128" cy="84" r="42" fill="#fff"/><path d="M48 226Q50 140 128 140Q206 140 208 226Z" fill="#fff"/><circle cx="48" cy="104" r="28" fill="#fff" opacity=".7"/><circle cx="208" cy="104" r="28" fill="#fff" opacity=".7"/>',
'shop':'<path d="M40 40H216L240 104Q226 132 200 112Q176 138 152 112Q128 138 104 112Q80 138 56 112Q30 132 16 104ZM40 140H216V226H40Z" fill="#fff"/>',
'league':'<path d="M94 60H162V232H94ZM18 116H84V232H18ZM172 150H238V232H172ZM128 8L138 32L162 34L144 50L150 54H106L112 50L94 34L118 32Z" fill="#fff"/>',
'news':'<path d="M34 36H198V220H54Q34 220 34 200ZM208 80H232V198Q230 220 208 220Z" fill="#fff"/><path d="M58 66H174V104H58ZM58 126H174M58 152H174M58 178H140" stroke="#2a1c16" stroke-width="12" fill="#2a1c16"/>',
'food':'<path d="M128 40Q224 40 224 110Q224 132 204 138V214H52V138Q32 132 32 110Q32 40 128 40Z" fill="#fff"/><path d="M84 84L104 118M124 78L144 112M164 84L184 118" stroke="#2a1c16" stroke-width="12"/>',
'anvil':'<path d="M20 72H236V100Q196 104 176 136V164H204V204H72V164H100V136Q40 130 20 72Z" fill="#fff"/>',
'clock':'<circle cx="128" cy="128" r="104" fill="#fff"/><path d="M128 64V132L172 156" stroke="#2a1c16" stroke-width="18" fill="none" stroke-linecap="round"/>',
'eye':'<path d="M12 128Q128 14 244 128Q128 242 12 128Z" fill="#fff"/><circle cx="128" cy="128" r="42" fill="#2a1c16"/>',
'lock':'<path d="M72 112V80Q74 24 128 24Q182 24 184 80V112H208V232H48V112ZM100 112H156V80Q154 52 128 52Q102 52 100 80Z" fill="#fff"/>',
'play':'<path d="M64 28L220 128L64 228Z" fill="#fff"/>','fast':'<path d="M24 40L128 128L24 216ZM128 40L232 128L128 216Z" fill="#fff"/>',
'back':'<path d="M96 28L212 128L96 228L70 200L150 128L70 56Z" fill="#fff"/>',
'up':'<path d="M24 118H76V232H24ZM92 116L128 20Q160 24 154 60L146 100H214Q236 104 230 130L210 216Q204 232 186 232H92Z" fill="#fff"/>',
'down':'<g transform="rotate(180 128 128)"><path d="M24 118H76V232H24ZM92 116L128 20Q160 24 154 60L146 100H214Q236 104 230 130L210 216Q204 232 186 232H92Z" fill="#fff"/></g>',
'shout':'<path d="M20 96H80L180 30V226L80 160H20ZM200 84Q232 128 200 172" fill="#fff" stroke="#fff" stroke-width="10"/>',
'target':'<circle cx="128" cy="128" r="92" fill="none" stroke="#fff" stroke-width="22"/><circle cx="128" cy="128" r="34" fill="#fff"/>',
'flag':'<path d="M48 16H72V240H48ZM80 28H224L184 84L224 140H80Z" fill="#fff"/>',
'hammer':'<path d="M36 44H176L220 88L188 108L164 92V112H36ZM88 124H128V240H88Z" fill="#fff"/>',
'hall':'<path d="M128 14Q148 40 128 66Q108 40 128 14ZM112 76H144V214H112ZM60 224H196V244H60ZM40 110Q50 190 100 204M216 110Q206 190 156 204" fill="#fff" stroke="#fff" stroke-width="10"/>',
'plus':'<path d="M104 32H152V104H224V152H152V224H104V152H32V104H104Z" fill="#fff"/>',
'refresh':'<path d="M196 76A84 84 0 1 0 210 148" fill="none" stroke="#fff" stroke-width="26"/><path d="M224 24V104H144Z" fill="#fff"/>'}
for k,s in I.items(): w('icons/'+k,s,96)
E=['<path d="M128 56Q60 50 40 120Q70 110 84 130Q80 180 128 214Q176 180 172 130Q186 110 216 120Q196 50 128 56Z"/>','<path d="M20 90Q80 70 116 110L128 84L140 110Q176 70 236 90Q210 160 150 160L128 220L106 160Q46 160 20 90Z"/>','<path d="M118 20H138V170H170V190H138V236H118V190H86V170H118Z"/>','<path d="M128 24L152 104H232L168 152L192 232L128 184L64 232L88 152L24 104H104Z"/>','<path d="M128 20Q200 90 172 140Q200 130 204 110Q224 200 128 238Q32 200 60 100Q80 130 96 120Q88 70 128 20Z"/>','<path d="M56 40H200V60H184V200H200V220H56V200H72V60H56ZM96 60V200H112V60ZM144 60V200H160V60Z"/>']
for i,s in enumerate(E): w(f'art/brand/emblem_{i}',s.replace('/>',' fill="#fff"/>'),128)
