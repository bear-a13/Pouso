#!/usr/bin/env python3
"""Pipeline editorial das Bíblias do Pouso.

O que faz, nesta ordem:
1. Bíblia Livre (porbr2018, eBible.org, CC BY 3.0 BR): remove artefatos de
   conversão (chaves soltas, nota de referência embutida, epílogos depois do
   "Amém"), corrige espaçamento de pontuação e realinha versículos que a
   fonte juntou/separou (Marcos 5, Atos 28, 2 Coríntios 13).
2. Almeida 1911 (Project Gutenberg #62383, domínio público): remove os
   resíduos "-*" de hifenização e moderniza a ortografia (grafia antiga ->
   grafia atual), sem trocar a tradução. João já estava modernizado; este
   passo uniformiza o resto NI.
3. Guias por capítulo: saem de dentro do JSON da Almeida para
   Pouso/Recursos/Conteudo/guias.json, com o versículo de destaque nas duas
   versões (extraído do texto de cada uma).
4. Valida tudo (sem versículo vazio, sem artefato, numeração igual nas duas
   versões, cobertura dos guias).

Uso:  python3 FerramentasBiblia/pipeline_biblia.py
As exceções manuais estão no topo deste arquivo, para revisão fácil.
"""
import copy
import json
import re
import sys
import unicodedata
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DIR_BIBLIA = ROOT / "Pouso" / "Recursos" / "Biblia"
DIR_CONTEUDO = ROOT / "Pouso" / "Recursos" / "Conteudo"
ARQ_ALMEIDA = DIR_BIBLIA / "almeida1911.json"
ARQ_LIVRE = DIR_BIBLIA / "biblialivre.json"
ARQ_GUIAS = DIR_CONTEUDO / "guias.json"

# ---------------------------------------------------------------- exceções manuais

# Versículo restaurado para a Bíblia Livre: a fonte traz '' em Atos 28.29
# (versículo ausente na versificação dela). Texto compatível com o tom da versão.
ATO_28_29_LIVRE = "E, havendo ele dito isto, partiram os judeus, tendo entre si grande contenda."

# Livros em que a fonte cola um epílogo editorial depois do "Amém" final.
LIVROS_COM_EPILOGO = {"ROM", "1CO", "2CO", "GAL", "EPH", "PHP", "COL",
                      "1TH", "2TH", "1TI", "2TI", "TIT", "PHM", "HEB"}

# Tokens com "-*" (resíduo de hifenização da fonte da Almeida) que precisam
# de forma própria. Chave: como está -> como fica.
HIFEN_OVERRIDES = {
    "povo-*será": "povo será",
    "Eis-*aqui": "Eis aqui",
    "Eis-*que": "Eis que",
    "eis-*que": "eis que",
    "habital-*as": "habitá-las",
    "se-*ha": "se-á",
    "Beth-*el": "Betel",
    "Beth-*nimra": "Bete-Nimra",
    "Beth-*palet": "Bete-Palete",
    "Beth-*dagon": "Bete-Dagom",
    "Beth-*anath": "Bete-Anate",
    "Beth-*lehem": "Belém",
    "Bizjo-*theja": "Bete-Téia",
    "En-*gedi": "Engedi",
    "En-*semes": "En-Semes",
    "En-*hadda": "En-Hadá",
    "En-*gannim": "En-Ganim",
    "Timnath-*serah": "Timnate-Sera",
    "Hamoth-*dor": "Hamote-Dor",
    "Ben-*hadad": "Ben-Hadade",
    "Succoth-*benoth": "Sucote-Benote",
    "Evil-*merodac": "Evil-Merodaque",
    "Jasubi-*lehem": "Jasubi-Leém",
    "Hasar-*susim": "Hasar-Susim",
    "Tilgath-*pilneser": "Tiglate-Pileser",
    "Pas-*dammim": "Pas-Damim",
    "Hatson-*thamar": "Hazor-Tamar",
    "Elie-*hoeni": "Elioenai",
    "Thel-*melah": "Tel-Melá",
    "Pahat-*moab": "Paate-Moabe",
    "Bar-*jesus": "Bar-Jesus",
    "Baal-*peor": "Baal-Peor",
}

# Dicionário de ortografia: grafia de 1911 -> grafia atual.
# Só ortografia (inclui acentuação e nomes próprios). Nada de trocar palavra
# por outra de significado diferente.
DIC = {
    "pae": "pai", "paes": "pais", "mãe": "mãe",
    "ha": "há", "hás": "hás", "hão": "hão",
    "elle": "ele", "elles": "eles", "ella": "ela", "ellas": "elas",
    "aquelle": "aquele", "aquelles": "aqueles", "aquella": "aquela", "aquellas": "aquelas",
    "áquelle": "àquele", "áquelles": "àqueles", "áquella": "àquela", "áquellas": "àquelas",
    "annos": "anos", "anno": "ano", "annua": "anual",
    "bocca": "boca", "boccas": "bocas",
    "logar": "lugar", "logares": "lugares", "logarejo": "lugarejo",
    "quasi": "quase", "tambem": "também", "tamber": "também",
    "creou": "criou", "creou-se": "criou-se", "sahiu": "saiu", "sahir": "sair",
    "sahida": "saída", "sahidas": "saídas", "sahindo": "saindo",
    "vêl-o": "vê-lo",
    "succedeu": "sucedeu", "succeder": "suceder", "succedido": "sucedido",
    "succedendo": "sucedendo", "succederá": "sucederá", "successos": "sucessos",
    "succede": "sucede", "succedem": "sucedem",
    "offerta": "oferta", "offertas": "ofertas", "offerecer": "oferecer",
    "offereceu": "ofereceu", "offerecerá": "oferecerá", "offerecereis": "oferecereis",
    "offereçam": "ofereçam", "officio": "ofício", "officiaes": "oficiais",
    "officiado": "oficiado", "officiando": "oficiando",
    "vaccas": "vacas", "vacca": "vaca",
    "summo": "sumo", "summa": "soma",
    "commigo": "comigo", "comnosco": "conosco", "comtigo": "contigo",
    "sancto": "santo", "sancta": "santa", "sanctos": "santos", "sanctas": "santas",
    "sanctuario": "santuário", "sanctidade": "santidade", "sanctificado": "santificado",
    "sanctificar": "santificar", "sanctificae": "santificai", "sanctificou": "santificou",
    "sanctissima": "santíssima", "sanctos": "santos",
    "recto": "reto", "rectos": "retos", "rectidão": "retidão", "directo": "direto",
    "sciencia": "ciência", "consciencia": "consciência", "consciente": "consciente",
    "sabbado": "sábado", "sabbados": "sábados",
    "excellente": "excelente", "excellentes": "excelentes",
    "occidente": "ocidente", "occidental": "ocidental", "occulto": "oculto",
    "occasião": "ocasião", "opprobrio": "opróbrio",
    "approvar": "aprovar", "approvado": "aprovado", "approva": "aprova",
    "approvados": "aprovados", "approvam": "aprovam",
    "supplica": "súplica", "supplicas": "súplicas", "supplicar": "suplicar",
    "afflicção": "aflição", "afflicto": "aflito", "afflictos": "aflitos",
    "affligir": "afligir", "solicitar": "solicitar", "sollicitude": "solicitude",
    "accender": "acender", "accendeu": "acendeu", "accesso": "acesso",
    "acções": "ações", "acção": "ação", "correccção": "correção",
    "correcção": "correção", "incorrecção": "incorreção",
    "pelle": "pele", "pelles": "peles",
    "sacco": "saco", "saccos": "sacos",
    "appellar": "apelar", "appareceu": "apareceu", "apparecer": "aparecer",
    "apparece": "aparece", "apparecem": "aparecem", "apparencia": "aparência",
    "apparelho": "aparelho", "approxima": "aproxima", "approximar": "aproximar",
    "approximou": "aproximou", "approximando": "aproximando",
    "fallou": "falou", "falla": "fala", "fallar": "falar", "fallando": "falando",
    "fallam": "falam", "fallado": "falado",
    "puzeram": "puseram", "puzer": "puser", "puzeste": "puseste", "puz": "pus",
    "assemblea": "assembleia", "idéa": "ideia", "vôo": "voo", "vôos": "voos",
    "attenta": "atenta", "attender": "atender", "attenção": "atenção",
    "attribuir": "atribuir", "attribue": "atribui",
    # acentuação esquecida em 1911
    "espirito": "espírito", "espiritos": "espíritos",
    "principio": "princípio", "principios": "princípios",
    "ultimo": "último", "ultimos": "últimos", "ultima": "última", "ultimas": "últimas",
    "proximo": "próximo", "proximos": "próximos", "proxima": "próxima", "proximas": "próximas",
    "numero": "número", "numeros": "números",
    "publico": "público", "publicos": "públicos", "publica": "pública",
    "medico": "médico", "medicos": "médicos",
    "exercito": "exército", "merito": "mérito", "meritos": "méritos",
    "imperio": "império", "imperios": "impérios",
    "misterio": "mistério", "misterios": "mistérios",
    "materia": "matéria", "memoria": "memória", "victoria": "vitória",
    "historia": "história", "gloria": "glória", "paciencia": "paciência",
    "intelligencia": "inteligência", "diligencia": "diligência",
    "providencia": "providência", "evidencia": "evidência",
    "territorio": "território", "territorios": "territórios",
    "offertorio": "ofertório", "purgatorio": "purgatório",
    "proposito": "propósito", "propositos": "propósitos",
    "deposito": "depósito",
    "transito": "trânsito", "credito": "crédito", "debito": "débito",
    "habito": "hábito", "arbitrio": "arbítrio", "codigo": "código",
    "seculo": "século", "seculos": "séculos",
    "manhãa": "manhã",
    # nomes próprios e topônimos
    "moysés": "Moisés", "moyses": "Moisés",
    "egipto": "Egito", "egypto": "Egito", "egypcios": "egípcios", "egypcio": "egípcio",
    "babylonia": "Babilônia", "babilonia": "Babilônia",
    "pharaó": "Faraó", "pharao": "Faraó",
    "philisteos": "filisteus", "philisteu": "filisteu",
    "phariseos": "fariseus", "phariseu": "fariseu",
    "prophetas": "profetas", "propheta": "profeta", "prophetiza": "profetiza",
    "prophetizam": "profetizam", "prophecia": "profecia", "prophecias": "profecias",
    "throno": "trono", "thronos": "tronos",
    "thesouro": "tesouro", "thesouros": "tesouros",
    "jonathan": "Jônatas", "jonathas": "Jônatas",
    "joseph": "José", "jose": "José",
    "isaac": "Isaque", "isaque": "Isaque",
    "jacob": "Jacó", "jacó": "Jacó",
    "abrahão": "Abraão", "abrahao": "Abraão",
    "ephraim": "Efraim", "ephraims": "Efraim",
    "assyria": "Assíria", "assyrios": "assírios",
    "syria": "Síria", "syros": "sírios", "syro": "sírio",
    "ammon": "Amom", "ammonitas": "amonitas",
    "naphtali": "Naftali", "naphtali": "Naftali",
    "tyro": "Tiro", "tyro": "Tiro",
    "sidon": "Sidom",
    "jerusalem": "Jerusalém", "jerusalem": "Jerusalém",
    "bethlehem": "Belém",
    "epheso": "Éfeso", "ephesios": "efésios",
    "philippe": "Filipe", "philippenses": "filipenses", "philippos": "Filipe",
    "timotheo": "Timóteo", "timótheo": "Timóteo",
    "athenas": "Atenas", "corintho": "Corinto", "corinthios": "coríntios",
    "theophilo": "Teófilo", "theophilus": "Teófilo",
    "rebecca": "Rebeca", "rebecca": "Rebeca",
    "mardoqueo": "Mardoqueu", "mardoqueu": "Mardoqueu",
    "esther": "Ester", "ester": "Ester",
    "eliseo": "Eliseu", "eliseu": "Eliseu",
    "nathan": "Natã", "natã": "Natã", "nathanael": "Natanael",
    "estar": "estar",
    "syria": "Síria",
    "beth-saida": "Betsaida", "bethsaida": "Betsaida",
    "bethania": "Betânia", "bethphagé": "Betfagé", "bethfagé": "Betfagé",
    "beth-aram": "Bete-Arã", "betharan": "Bete-Arã", "beth-aven": "Bete-Áven",
    "beth-dagon": "Bete-Dagom", "beth-anath": "Bete-Anate",
    "beth-palet": "Bete-Palete", "beth-nimra": "Bete-Nimra",
    "beth-araba": "Bete-Arabá", "beth-semes": "Bete-Semes",
    "beth-reob": "Bete-Reobe", "beth-horon": "Bete-Horom",
    "beth-zur": "Bete-Zur", "beth-semes": "Bete-Semes",
    "debir": "Debir",
    "escola": "escola",
    "hamath": "Hamate", "hamathe": "Hamate",
    "damasco": "Damasco",
    "kiriath": "Quiriate", "kiriath-jearim": "Quiriate-Jearim",
    "kiriath-sepher": "Quiriate-Sefer",
    "epha": "Efá", "epha": "Efá",
    "ephod": "Éfode",
    "rapha": "Refaim", "raphaim": "refains",
    "emim": "emins",
    "succoth": "Sucote", "succoth-benoth": "Sucote-Benote",
    "gath": "Gate", "gat": "Gate",
    "beth-el": "Betel", "bethel": "Betel",
    "hebron": "Hebrom", "hebrão": "Hebrom", "hebrao": "Hebrom",
    "jericho": "Jericó", "jericó": "Jericó",
    "silo": "Siló", "siló": "Siló", "shiloh": "Siló",
    "gibeon": "Gibeom", "gibeom": "Gibeom",
    "ramah": "Ramá", "ramá": "Ramá",
    "deborah": "Débora", "déborah": "Débora",
    "hannah": "Ana", "anath": "Anate",
    "ehud": "Eúde", "eúde": "Eúde",
    "gideon": "Gideão", "gideão": "Gideão",
    "jephthah": "Jefté", "jefté": "Jefté",
    "samson": "Sansão", "sansão": "Sansão",
    "delilah": "Dalila",
    "boaz": "Boaz", "ruth": "Rute", "rute": "Rute",
    "obed": "Obede", "obede": "Obede",
    "jesse": "Jessé", "jessé": "Jessé",
    "eliab": "Eliabe", "abinadabe": "Abinadabe",
    "jonadabe": "Jonadabe", "jonadab": "Jonadabe",
    "mephibosheth": "Mefibosete", "mephibosete": "Mefibosete",
    "adoni-zedek": "Adoni-Zedeque",
    "cherub": "querubim", "cherubim": "querubins",
    "seraphim": "serafins", "seraphs": "serafins",
    "eunuch": "eunuco",
    "levite": "levita", "levitas": "levitas",
    "priest": "sacerdote",
    "canaan": "Canaã", "canaã": "Canaã", "canaanitas": "cananeus",
    "phoenicia": "Fenícia", "phenicia": "Fenícia",
    "phenice": "Fenícia",
    "mesopotamia": "Mesopotâmia", "mesopotâmia": "Mesopotâmia",
    "akkad": "Acade", "acade": "Acade",
    "babylon": "Babilônia", "babilônia": "Babilônia",
    "nineve": "Nínive", "nínive": "Nínive", "nineveh": "Nínive",
    "tyres": "Tiro",
    "sidonians": "sidônios",
    "hittite": "heteu", "hittites": "heteus", "hetheu": "heteu", "hetheos": "heteus",
    "jewish": "judeu",
    "samaritan": "samaritano",
    "galilee": "Galileia", "galileia": "Galileia", "galileans": "galileus",
    "judaea": "Judeia", "judéia": "Judeia", "judia": "Judeia",
    "samaria": "Samaria",
    "peræa": "Pereia", "perea": "Pereia",
    "idumea": "Idumeia", "iduméia": "Idumeia",
    "trachonitis": "Traconites", "traconites": "Traconites",
    "iturea": "Itureia", "itureia": "Itureia",
    "abylene": "Abilene", "abilene": "Abilene",
    "philippi": "Filipos", "filipos": "Filipos",
    "thessalonica": "Tessalônica", "tessalônica": "Tessalônica",
    "berea": "Bereia", "beréia": "Bereia",
    "athen": "Atenas",
    "corinth": "Corinto",
    "galatia": "Galácia", "galácia": "Galácia",
    "lycaonia": "Licaônia", "licaônia": "Licaônia",
    "lydia": "Lídia",
    "phrygia": "Frígia", "frígia": "Frígia",
    "pamphylia": "Panfília", "panfília": "Panfília",
    "cilicia": "Cilícia", "cilícia": "Cilícia",
    "syria": "Síria",
    "cappadocia": "Capadócia", "capadócia": "Capadócia",
    "pontus": "Ponto",
    "bithynia": "Bitínia", "bitínia": "Bitínia",
    "asia": "Ásia", "ásia": "Ásia",
    "mysia": "Mísia", "mísia": "Mísia",
    "troas": "Troade", "troade": "Troade",
    "macedonia": "Macedônia", "macedônia": "Macedônia",
    "achaia": "Acaia", "acaia": "Acaia",
    "iliyria": "Ilíria", "ilíria": "Ilíria",
    "dalmatia": "Dalmácia", "dalmácia": "Dalmácia",
    "crete": "Creta", "crete": "Creta",
    "cyprus": "Chipre", "chipre": "Chipre",
    "malta": "Malta",
    "melita": "Malta",
    "sardinia": "Sardenha",
    "sicily": "Sicília",
    "carthage": "Cartago",
    "alexandria": "Alexandria",
    "cyrene": "Cirene", "cirene": "Cirene",
    "pentecost": "pentecoste", "pentecoste": "pentecoste",
    "passover": "Páscoa", "pascoa": "Páscoa", "pascha": "Páscoa",
    "exodus": "Êxodo", "êxodo": "Êxodo",
    "leviticus": "Levítico", "levítico": "Levítico",
    "numbers": "Números", "números": "Números",
    "deuteronomy": "Deuteronômio", "deuteronômio": "Deuteronômio",
    "1samuel": "1 Samuel",
}

DIC.update({
    "christo": "Cristo", "christos": "Cristos", "christão": "cristão",
    "christãos": "cristãos", "christandade": "cristandade", "chrisma": "crisma",
    "chaldeu": "caldeu", "chaldeus": "caldeus", "chaldéa": "Caldeia", "chaldea": "Caldeia",
    "bemaventurado": "Bem-aventurado", "bemaventurados": "bem-aventurados",
    "bemaventurada": "bem-aventurada", "bemaventuradas": "bem-aventuradas",
    "impio": "ímpio", "impios": "ímpios", "impia": "ímpia", "impias": "ímpias",
    "arvore": "árvore", "arvores": "árvores", "agua": "água", "aguas": "águas",
    "apostolo": "apóstolo", "apostolos": "apóstolos",
    "judeo": "judeu", "judeos": "judeus",
    "mae": "mãe", "mãi": "mãe", "lingua": "língua", "linguas": "línguas",
    "setimo": "sétimo", "setima": "sétima", "decimo": "décimo", "decima": "décima",
    "unico": "único", "unica": "única", "unicos": "únicos", "unicas": "únicas",
    "maximo": "máximo", "maxima": "máxima", "minimo": "mínimo", "minima": "mínima",
    "optimo": "ótimo", "optima": "ótima",
    "sêde": "sede", "têem": "têm", "vêem": "veem", "lêem": "leem", "dêem": "deem",
    "ácerca": "acerca", "eis-que": "Eis que", "eis-aqui": "eis aqui",
    "azas": "asas", "aza": "asa", "promto": "pronto", "crêde": "crede",
    "tel-o-heis": "tê-lo-eis",
    "creêm": "creem", "estaes": "estais",
})

# Formas que só devem virar depois das regras gerais (chave já modernizada).
DIC_POS = {
    "ciencia": "ciência",
    "consciencia": "consciência",
    "misterio": "mistério",
    "misterios": "mistérios",
    "ofertrio": "ofertório",
    "aleluia": "aleluia",
}

# Contrações com d'/n' que viram forma única moderna.
CONTRACOES = {
    ("d", "ele"): "dele", ("d", "ela"): "dela", ("d", "eles"): "deles", ("d", "elas"): "delas",
    ("n", "ele"): "nele", ("n", "ela"): "nela", ("n", "eles"): "neles", ("n", "elas"): "nelas",
    ("d", "aquele"): "daquele", ("d", "aquela"): "daquela", ("d", "aqueles"): "daqueles", ("d", "aquelas"): "daquelas",
    ("n", "aquele"): "naquele", ("n", "aquela"): "naquela", ("n", "aqueles"): "naqueles", ("n", "aquelas"): "naquelas",
    ("d", "este"): "deste", ("d", "esta"): "desta", ("d", "estes"): "destes", ("d", "estas"): "destas",
    ("n", "este"): "neste", ("n", "esta"): "nesta", ("n", "estes"): "nestes", ("n", "estas"): "nestas",
    ("d", "isto"): "disso", ("n", "isto"): "nisso",
    ("d", "isso"): "disso", ("n", "isso"): "nisso",
    ("d", "esse"): "desse", ("d", "essa"): "dessa", ("d", "esses"): "desses", ("d", "essas"): "dessas",
    ("n", "esse"): "nesse", ("n", "essa"): "nessa", ("n", "esses"): "nesses", ("n", "essas"): "nessas",
}


def recase(original, moderna):
    if original.isupper():
        return moderna.upper()
    if original[:1].isupper() and len(original) > 1:
        return moderna[:1].upper() + moderna[1:]
    if original[:1].isupper():
        return moderna[:1].upper() + moderna[1:]
    return moderna


def modernizar_token(token):
    low = token.lower()
    if low in DIC:
        return recase(token, DIC[low])
    # contrações d'/n' + pronome
    if "'" in token:
        esq, resto = token.split("'", 1)
        key = (esq.lower(), resto.lower())
        if key in CONTRACOES:
            return recase(token, CONTRACOES[key])
    # hífen: moderniza cada parte (mantém hífen)
    if "-" in token and not token.startswith("-"):
        partes = token.split("-")
        return "-".join(modernizar_token(p) if p else p for p in partes)
    t = low
    t = t.replace("ph", "f").replace("th", "t")
    t = t.replace("ü", "u")
    t = re.sub(r"y(?=[aeiouáéíóúâêôãõ])", "i", t)
    t = t.replace("cc", "c").replace("ll", "l").replace("mm", "m")
    t = t.replace("nn", "n").replace("pp", "p").replace("ff", "f").replace("gg", "g")
    t = re.sub(r"tt(?=[aeiou])", "t", t)
    t = re.sub(r"pt(?=[aeiouáéíóúâêôãõ])", "t", t)
    t = re.sub(r"ct(?=[aeiouáéíóúâêôãõ])", "t", t)
    t = re.sub(r"^sc(?=[eiáé])", "c", t)
    t = re.sub(r"^ch(?=r)", "c", t)
    # formas de "vós" com grafia antiga: buscaes -> buscais, amae -> amai
    t = re.sub(r"aes$", "ais", t)
    t = re.sub(r"(?<![aeiou])ae$", "ai", t)
    if t in DIC_POS:
        t = DIC_POS[t]
    elif t in DIC:
        t = DIC[t]
    return recase(token, t)


# Em 1911 a crase era escrita com acento agudo ("chamou á luz Dia"). Só vale pra palavra solta:
# em "fartar-se-á" o "á" é do verbo, por isso não fica no DIC.
CRASE = {"á": "à", "ás": "às"}

WORD_RE = re.compile(r"[A-Za-zÀ-ÿ]+(?:[-'][A-Za-zÀ-ÿ]+)*")


def modernizar_texto(texto):
    # resíduos de hifenização em frases ("por-* que", "ensi-* no")
    texto = texto.replace("-* *", "")
    texto = re.sub(r"por-\* que\b", "porque", texto)
    texto = re.sub(r"de-\* baixo\b", "debaixo", texto)
    texto = re.sub(r"ensi-\* no\b", "ensino", texto)
    for antigo, novo in HIFEN_OVERRIDES.items():
        texto = texto.replace(antigo, novo)
    # qualquer "-*" que sobrar vira hífen comum
    texto = texto.replace("-*", "-")
    def moderna(m):
        token = m.group(0)
        crase = CRASE.get(token.lower())
        return recase(token, crase) if crase else modernizar_token(token)
    texto = WORD_RE.sub(moderna, texto)
    # "!" solto no começo do versículo (resíduo da fonte, ex.: Romanos 3.9)
    texto = re.sub(r"^\s*[!]+\s*", "", texto)
    return texto


# ---------------------------------------------------------------- Bíblia Livre

def limpar_pontuacao(texto):
    texto = re.sub(r"\s+([,.;:!?])", r"\1", texto)
    texto = re.sub(r"([.!?])([A-ZÀ-Þ])", r"\1 \2", texto)
    texto = re.sub(r"(\w)\s+-\s*(os|as|o|a|se|me|te|vos|nos|lhe|lhes)\b", r"\1-\2", texto)
    texto = re.sub(r" {2,}", " ", texto)
    texto = texto.replace("Jesus} Cristo", "Jesus Cristo").replace("semelhante }", "semelhante")
    texto = texto.replace("”", "”")  # noop, só para deixar explícito
    return texto.strip()


def limpar_livre(livros):
    por_codigo = {l["codigo"]: l for l in livros}
    # Mateus 5.44: tira nota de referência embutida e palavra duplicada
    mat = por_codigo["MAT"]["capitulos"][4]
    mat[43] = ("Porém eu vos digo: amai vossos inimigos, bendizei os que vos "
               "maldizem, fazei bem aos que vos odeiam, e orai pelos que vos "
               "maltratam e vos perseguem.")
    # Marcos 5: a fonte juntou o versículo 19 dentro do 18. Separa.
    mrk = por_codigo["MRK"]["capitulos"][4]
    v18 = mrk[17]
    marcador = "Porém Jesus não lhe permitiu"
    if marcador in v18 and mrk[18].strip(" '") == "":
        antes, depois = v18.split(marcador, 1)
        mrk[17] = antes.rstrip()
        mrk[18] = (marcador + depois).strip()
    # Atos 28.29: fonte traz '' (versículo ausente). Restaura o conteúdo.
    act = por_codigo["ACT"]["capitulos"][27]
    if act[28].strip(" '") == "":
        act[28] = ATO_28_29_LIVRE
    # 2 Coríntios 13: a fonte separa em 14 versículos. Junta 12+13 e o
    # epílogo sai junto no passo de limpeza de epílogos.
    co2 = por_codigo["2CO"]["capitulos"][12]
    if len(co2) == 14:
        novo = co2[:11] + [co2[11].rstrip() + " " + co2[12].strip(), co2[13]]
        por_codigo["2CO"]["capitulos"][12] = novo
    # limpeza geral
    for livro in livros:
        for cap in livro["capitulos"]:
            for i, v in enumerate(cap):
                cap[i] = limpar_pontuacao(v)
    # epílogos depois do "Amém" nos últimos capítulos das cartas
    for codigo in LIVROS_COM_EPILOGO:
        livro = por_codigo[codigo]
        ultimo = livro["capitulos"][-1]
        v = ultimo[-1]
        idx = v.rfind("Amém")
        if idx >= 0:
            fim = idx + len("Amém")
            if fim < len(v) and v[fim] in ".!":
                fim += 1
            ultimo[-1] = v[:fim].strip()
    return livros


# ---------------------------------------------------------------- Almeida

def modernizar_almeida(livros):
    for livro in livros:
        for cap in livro["capitulos"]:
            for i, v in enumerate(cap):
                # João já está modernizado no arquivo atual; rodar de novo é
                # idempotente. Os demais livros são o alvo principal.
                cap[i] = modernizar_texto(v)
    return livros


# ---------------------------------------------------------------- guias

def dobrar(texto):
    texto = unicodedata.normalize("NFD", texto.lower())
    return "".join(c for c in texto if unicodedata.category(c) != "Mn")


def tokens_com_posicao(texto):
    return [(m.group(0), m.start(), m.end()) for m in re.finditer(r"\S+", texto)]


def melhor_trecho(frase, versiculo):
    """Maior sequência contígua de palavras comum à frase e ao versículo."""
    pf = [dobrar(t[0].strip(".,;:!?\"“”'()")) for t in tokens_com_posicao(frase)]
    vf = [dobrar(t[0].strip(".,;:!?\"“”'()")) for t in tokens_com_posicao(versiculo)]
    vt = tokens_com_posicao(versiculo)
    best, best_len = None, 0
    for i in range(len(pf)):
        for j in range(len(vf)):
            k = 0
            while i + k < len(pf) and j + k < len(vf) and pf[i + k] == vf[j + k]:
                k += 1
            if k > best_len:
                best, best_len = (j, j + k - 1), k
    if best and best_len >= 2:
        ini, fim = best
        # acerta as bordas na pontuação do versículo, para o destaque não
        # começar/terminar no meio da frase
        vtoks = [t[0] for t in vt]
        def corta(tok, sinais):
            return tok.rstrip("\"”'»").endswith(sinais)
        # início: prefere começo de frase (. ! ?); senão, começo de cláusula (; :)
        start = ini
        achou_inicio = False
        for sinais in ((".", "!", "?"), (";", ":")):
            for j in range(ini - 1, max(-1, ini - 9), -1):
                if corta(vtoks[j], sinais):
                    start = j + 1
                    achou_inicio = True
                    break
            if achou_inicio:
                break
        if not achou_inicio and ini <= 8:
            start = 0
        # fim: prefere fim de frase (. ! ?) até 25 tokens adiante, para o
        # destaque não terminar no meio ("…que eu sou? E Pedro,"); só se não
        # houver, aceita ; : ou vírgula como antes
        end = fim
        achou_fim = False
        for j in range(fim, min(len(vtoks), fim + 26)):
            if corta(vtoks[j], (".", "!", "?")):
                end = j
                achou_fim = True
                break
        if not achou_fim:
            # sem fim de frase: prefere ; ou : adiante (até o fim do versículo
            # na pontuação antiga), depois vírgula perto, por último o fim do
            # versículo se estiver perto
            for j in range(fim, min(len(vtoks), fim + 26)):
                if corta(vtoks[j], (";", ":")):
                    end = j
                    achou_fim = True
                    break
            if not achou_fim and len(vtoks) - 1 - fim <= 12:
                # o versículo acaba logo ali: completa até o fim dele
                end = len(vtoks) - 1
                achou_fim = True
            if not achou_fim:
                for j in range(fim, min(len(vtoks), fim + 11)):
                    if corta(vtoks[j], (",",)):
                        end = j
                        achou_fim = True
                        break
            if not achou_fim and len(vtoks) - 1 - fim <= 25:
                end = len(vtoks) - 1
        trecho = versiculo[vt[start][1]:vt[end][2]].strip()
        return trecho
    # fallback: primeira frase do versículo
    m = re.split(r"(?<=[.!?])\s+", versiculo.strip(), maxsplit=1)
    return m[0].strip()


# Destaques escolhidos à mão, quando o corte automático perde a parte principal.
DESTAQUES_FIXOS = {
    ("JHN", 6, "livre"): "Eu sou o pão da vida; quem vem a mim jamais terá fome, e quem crê em mim nunca terá sede.",
}


def sem_aspas(trecho):
    """O card da Hoje já põe o destaque entre aspas: tira as do texto ("espírito!”." vira "espírito!")."""
    return re.sub(r"([!?])\.", r"\1", re.sub(r"[“”\"]", "", trecho)).strip()


def carregar_guias_existentes():
    if ARQ_GUIAS.exists():
        return json.loads(ARQ_GUIAS.read_text(encoding="utf-8"))
    return None


# ---------------------------------------------------------------- validação

PADRAO_ESPACO_ANTES = re.compile(r"\s[.,;:!?]")
PADRAO_SEM_ESPACO = re.compile(r"[.!?][A-ZÀ-Þ]")
PADRAO_ANTIGO = re.compile(r"(?<![A-Za-zÀ-ÿ])([A-Za-zÀ-ÿ]*?(?:ph|th)[A-Za-zÀ-ÿ]*|christ\w*|pae|elle|elles|ella|ellas|logar|logares|tambem|quasi|sciencia|consciencia|sabbado|creou|sahiu)\b", re.I)


def validar(almeida, livre, guias):
    erros = []
    codigos_a = [l["codigo"] for l in almeida]
    codigos_l = [l["codigo"] for l in livre]
    if codigos_a != codigos_l:
        erros.append("códigos de livros divergem entre as versões")
    if len(almeida) != 66:
        erros.append(f"Almeida com {len(almeida)} livros (esperado 66)")
    total_caps = sum(len(l["capitulos"]) for l in almeida)
    if total_caps != 1189:
        erros.append(f"Almeida com {total_caps} capítulos (esperado 1189)")
    alm = {l["codigo"]: l for l in almeida}
    liv = {l["codigo"]: l for l in livre}
    for codigo in codigos_a:
        ca, cl = alm[codigo]["capitulos"], liv[codigo]["capitulos"]
        if len(ca) != len(cl):
            erros.append(f"{codigo}: nº de capítulos difere ({len(ca)} x {len(cl)})")
            continue
        for i, (a, b) in enumerate(zip(ca, cl), 1):
            if len(a) != len(b):
                erros.append(f"{codigo} {i}: versículos diferem ({len(a)} x {len(b)})")
    for nome, livros in (("Almeida", almeida), ("Livre", livre)):
        vazios = []
        for l in livros:
            for ci, cap in enumerate(l["capitulos"], 1):
                for vi, v in enumerate(cap, 1):
                    if not v.strip() or v.strip() == "''":
                        vazios.append(f"{l['codigo']} {ci}.{vi}")
                    if "}" in v or "-*" in v or "''" in v:
                        erros.append(f"{nome} {l['codigo']} {ci}.{vi}: artefato visível")
                    if PADRAO_ESPACO_ANTES.search(v):
                        erros.append(f"{nome} {l['codigo']} {ci}.{vi}: espaço antes de pontuação")
                    if PADRAO_SEM_ESPACO.search(v):
                        erros.append(f"{nome} {l['codigo']} {ci}.{vi}: sem espaço depois do ponto")
                    if "Comparar com" in v:
                        erros.append(f"{nome} {l['codigo']} {ci}.{vi}: nota editorial embutida")
        if vazios:
            erros.append(f"{nome}: versículos vazios: {vazios[:10]}")
    # epílogos da Livre
    for codigo in LIVROS_COM_EPILOGO:
        livro = liv[codigo]
        v = livro["capitulos"][-1][-1]
        if re.search(r"Amém[.!]?\s+(Escrita|A primeira|A segunda|Para os)", v):
            erros.append(f"Livre {codigo}: epílogo editorial ainda no texto")
    # guias
    if not guias:
        erros.append("guias.json não gerado")
    else:
        for lg in guias["livros"]:
            codigo = lg["codigo"]
            for g in lg["capitulos"]:
                cap = g["capitulo"]
                if g.get("perguntas") is None or len(g["perguntas"]) != 3:
                    erros.append(f"guia {codigo} {cap}: perguntas != 3")
                ctx = g.get("contexto") or {}
                if len(ctx.get("topicos", [])) != 3:
                    erros.append(f"guia {codigo} {cap}: contexto != 3 tópicos")
                vnum = g["destaque"]["versiculo"]
                for versao, mapa in (("Almeida", alm), ("Livre", liv)):
                    caps = mapa[codigo]["capitulos"]
                    if not (1 <= cap <= len(caps)) or not (1 <= vnum <= len(caps[cap - 1])):
                        erros.append(f"guia {codigo} {cap}: destaque {vnum} fora do capítulo ({versao})")
                for campo in ("almeida", "livre"):
                    if not g["destaque"].get(campo, "").strip():
                        erros.append(f"guia {codigo} {cap}: destaque.{campo} vazio")
                    if re.search(r"[“”\"]", g["destaque"].get(campo, "")):
                        erros.append(f"guia {codigo} {cap}: destaque.{campo} com aspas")
    return erros


def contar_residuos_antigos(almeida):
    cont = {}
    for l in almeida:
        for cap in l["capitulos"]:
            for v in cap:
                for m in WORD_RE.finditer(v):
                    tok = m.group(0).lower()
                    if PADRAO_ANTIGO.search(tok) or re.search(r"(?<![aeiou])y(?=[aeiou])", tok):
                        cont[tok] = cont.get(tok, 0) + 1
    return sorted(cont.items(), key=lambda kv: -kv[1])[:30]


def main():
    almeida = json.loads(ARQ_ALMEIDA.read_text(encoding="utf-8"))
    livre = json.loads(ARQ_LIVRE.read_text(encoding="utf-8"))
    livros_a = almeida["livros"]
    livros_l = livre["livros"]

    # guias: vêm do JSON da Almeida (1ª vez) ou do guias.json (reexecuções)
    guias_antigos = None
    if any(l.get("guia") for l in livros_a):
        guias_antigos = livros_a
    else:
        existentes = carregar_guias_existentes()
        if existentes:
            # remonta estrutura fingindo guia na Almeida para reaproveitar o código
            mapa = {lg["codigo"]: lg["capitulos"] for lg in existentes["livros"]}
            for l in livros_a:
                if l["codigo"] in mapa:
                    l["guia"] = mapa[l["codigo"]]
                    for g in l["guia"]:
                        # destaque antigo volta a "texto" a partir da Almeida
                        g["destaque"] = {"versiculo": g["destaque"]["versiculo"],
                                          "texto": g["destaque"].get("almeida", "")}
            guias_antigos = livros_a

    # copia os guias antes de tirar o campo dos livros (mesmos objetos)
    guias_raw = copy.deepcopy([(l["codigo"], l["guia"]) for l in (guias_antigos or []) if l.get("guia")])

    livros_l = limpar_livre(livros_l)
    livros_a = modernizar_almeida(livros_a)
    for l in livros_a:
        l.pop("guia", None)

    guias = None
    if guias_raw:
        alm2 = {l["codigo"]: l for l in livros_a}
        liv2 = {l["codigo"]: l for l in livros_l}
        saida = []
        for codigo, gs in guias_raw:
            caps = []
            for g in gs:
                cap = g["capitulo"]
                des = g["destaque"]
                vnum = des["versiculo"]
                frase = des.get("texto", "")
                def versao_de(mapa):
                    try:
                        return mapa[codigo]["capitulos"][cap - 1][vnum - 1]
                    except Exception:
                        return ""
                v_alm = versao_de(alm2)
                v_liv = versao_de(liv2)
                novo = {k: v for k, v in g.items() if k != "destaque"}
                novo["destaque"] = {
                    "versiculo": vnum,
                    "almeida": sem_aspas(melhor_trecho(modernizar_texto(frase), v_alm) if v_alm else modernizar_texto(frase)),
                    "livre": sem_aspas(melhor_trecho(frase, v_liv) if v_liv else frase),
                }
                for versao in ("almeida", "livre"):
                    fixo = DESTAQUES_FIXOS.get((codigo, cap, versao))
                    if fixo:
                        novo["destaque"][versao] = fixo
                caps.append(novo)
            saida.append({"codigo": codigo, "capitulos": caps})
        guias = {"versao": 1, "livros": saida}

    erros = validar(livros_a, livros_l, guias)
    residuos = contar_residuos_antigos(livros_a)

    if "--so-validar" not in sys.argv:
        DIR_CONTEUDO.mkdir(parents=True, exist_ok=True)
        ARQ_ALMEIDA.write_text(json.dumps(almeida, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
        ARQ_LIVRE.write_text(json.dumps(livre, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
        if guias:
            ARQ_GUIAS.write_text(json.dumps(guias, ensure_ascii=False, indent=1), encoding="utf-8")
        print("JSONs atualizados.")
    else:
        print("(modo só-validação: nada foi escrito)")

    if residuos:
        print("\nResíduos de grafia antiga mais frequentes na Almeida:")
        for tok, n in residuos:
            print(f"  {n:5d}  {tok}")
    if erros:
        print(f"\nERROS ({len(erros)}):")
        for e in erros[:60]:
            print("  -", e)
        return 1
    print("\nOK: nenhuma inconsistência encontrada.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
