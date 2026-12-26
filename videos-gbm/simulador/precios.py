"""Trae precios de Yahoo Finance para el simulador.
python3 precios.py base   -> escribe precios.json (2 años de cierres diarios, en pesos)
python3 precios.py ahora  -> escribe ahora.json (último precio y los días que falten después de precios.json)
Las empresas de EE. UU. se convierten a pesos con el tipo de cambio de cada día."""
import json,sys,os,urllib.request,urllib.parse,datetime as dt
from concurrent.futures import ThreadPoolExecutor
A=os.path.dirname(os.path.abspath(__file__))
# clave, símbolo en Yahoo, nombre, grupo (mx, us, fondo), descripción
E=[l.split('|') for l in '''WALMEX|WALMEX.MX|Walmart de México|mx|Bodega Aurrera, Walmart y Sam's Club.
BIMBO|BIMBOA.MX|Bimbo|mx|Pan de caja, Marinela, Barcel y más.
AGUA|AGUA.MX|Rotoplas|mx|Tinacos y productos para el agua.
ALSEA|ALSEA.MX|Alsea|mx|Opera Domino's, Starbucks y Vips en México.
FEMSA|FEMSAUBD.MX|FEMSA|mx|Dueña de Oxxo y socia de Coca-Cola.
GFNORTE|GFNORTEO.MX|Banorte|mx|Uno de los bancos más grandes de México.
CEMEX|CEMEXCPO.MX|Cemex|mx|Cemento y concreto en muchos países.
AMX|AMXB.MX|América Móvil|mx|Dueña de Telcel y Claro.
VOLAR|VOLARA.MX|Volaris|mx|Aerolínea de vuelos baratos.
GMEXICO|GMEXICOB.MX|Grupo México|mx|Minas de cobre y trenes.
LIVEPOL|LIVEPOLC-1.MX|Liverpool|mx|Tiendas Liverpool y Suburbia.
KIMBER|KIMBERA.MX|Kimberly-Clark México|mx|Papel Pétalo, Kleenex y pañales Huggies.
GRUMA|GRUMAB.MX|Gruma|mx|Harina Maseca y tortillas Mission.
AC|AC.MX|Arca Continental|mx|Embotella Coca-Cola y hace Bokados.
TLEVISA|TLEVISACPO.MX|Televisa|mx|Izzi, Sky y parte de TelevisaUnivision.
NVDA|NVDA|Nvidia|us|Chips para inteligencia artificial y videojuegos.
AAPL|AAPL|Apple|us|iPhone, Mac y servicios.
MSFT|MSFT|Microsoft|us|Windows, Office, Xbox y la nube.
AMZN|AMZN|Amazon|us|Tienda en línea y servicios en la nube.
GOOGL|GOOGL|Alphabet (Google)|us|Google, YouTube y Android.
TSLA|TSLA|Tesla|us|Autos eléctricos. Su precio se mueve mucho.
NFLX|NFLX|Netflix|us|Series y películas por suscripción.
KO|KO|Coca-Cola|us|Refrescos y bebidas en todo el mundo.
MCD|MCD|McDonald's|us|Hamburguesas en más de 100 países.
DIS|DIS|Disney|us|Películas, parques y Disney+.
NKE|NKE|Nike|us|Tenis y ropa deportiva.
NAFTRAC|NAFTRACISHRS.MX|Naftrac|fondo|Un pedacito de las 35 empresas grandes de México.
VOO|VOO|Vanguard S&P 500|fondo|Un pedacito de 500 empresas grandes de EE. UU.
VT|VT|Vanguard Mundo|fondo|Un pedacito de miles de empresas de todo el mundo.
FDD|FDD|First Trust Dividendos Europa|fondo|Unas 30 empresas de Europa que pagan dividendos.'''.split('\n')]
def baja(s,rango):
    u='https://query1.finance.yahoo.com/v8/finance/chart/'+urllib.parse.quote(s)+f'?range={rango}&interval=1d'
    for i in range(3):
        try:
            r=json.load(urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'Mozilla/5.0'}),timeout=20))['chart']['result'][0];break
        except Exception as e: err=e
    else: print('FALTA',s,err,file=sys.stderr); return None
    m=r['meta'];z=m.get('gmtoffset',0)
    d=lambda t:dt.datetime.fromtimestamp(t+z,dt.timezone.utc).strftime('%Y-%m-%d')
    c={d(t):x for t,x in zip(r['timestamp'],r['indicators']['quote'][0]['close']) if x}
    c[d(m['regularMarketTime'])]=m['regularMarketPrice']
    return {'c':c,'t':m['regularMarketTime'],'mon':m['currency']}
def pega(c,fechas):
    o=[];k=sorted(c);j=0;v=None
    for f in fechas:
        while j<len(k) and k[j]<=f: v=c[k[j]];j+=1
        o.append(v)
    p=next((x for x in o if x),None)
    return [x or p for x in o]
def todo(rango):
    with ThreadPoolExecutor(5) as ex: r=dict(zip([e[0] for e in E]+['FX'],ex.map(lambda s:baja(s,rango),[e[1] for e in E]+['MXN=X'])))
    if not r['FX']: sys.exit('Sin tipo de cambio')
    f=sorted(set().union(*[r[e[0]]['c'] for e in E if r[e[0]]]));fx=pega(r['FX']['c'],f);o={}
    for e in E:
        q=r[e[0]]
        if not q: continue
        o[e[0]]=[float(f'{a*(b if q["mon"]=="USD" else 1):.6g}') for a,b in zip(pega(q['c'],f),fx)]
    return f,o,max(r[k]['t'] for k in o)
if sys.argv[1]=='base':
    f,o,t=todo('2y')
    with open(A+'/precios.json','w') as h:
        h.write('[\n'+',\n'.join(json.dumps(x,ensure_ascii=False) for x in [{'s':'_fechas','c':f}]+[{'s':e[0],'n':e[2],'g':e[3],'d':e[4],'c':o[e[0]]} for e in E if e[0] in o])+'\n]\n')
    print(len(o),'empresas',f[0],f[-1])
else:
    fin=json.load(open(A+'/precios.json'))[0]['c'][-1]
    f,o,t=todo('3mo')
    if len(o)<len(E)*.8: sys.exit('Faltan demasiados precios; no uses este archivo')
    i=[k for k,x in enumerate(f) if x>fin]
    json.dump({'t':t,'visto':int(dt.datetime.now().timestamp()),'p':{k:[v[-1],v[-2]] for k,v in o.items()},'f':[f[k] for k in i],'x':{s:[v[k] for k in i] for s,v in o.items()}},open(A+'/ahora.json','w'))
    print(len(o),'precios; último movimiento',dt.datetime.fromtimestamp(t,dt.timezone.utc))
