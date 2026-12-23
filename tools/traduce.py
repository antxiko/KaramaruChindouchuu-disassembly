#!/usr/bin/env python3
"""Las lecturas y las traducciones de lo que escribe el juego. Los textos originales salen de la ROM (tools/formatos.py)."""

# por orden de ficha: provincia, capital, lo famoso leido, en castellano, en ingles
PROVINCIAS = [
    ("Hokkaidō", "Sapporo", "yuki matsuri", "el festival de la nieve", "the Snow Festival"),
    ("Aomori", "Aomori", "ringo", "las manzanas", "apples"),
    ("Iwate", "Morioka", "nanbu tetsubin", "las teteras de hierro de Nanbu", "Nanbu iron kettles"),
    ("Miyagi", "Sendai", "tanabata matsuri", "el festival de Tanabata", "the Tanabata festival"),
    ("Akita", "Akita", "namahage", "los namahage, unos ogros que van por las casas", "the namahage, ogres that visit the houses"),
    ("Yamagata", "Yamagata", "sakuranbo", "las cerezas", "cherries"),
    ("Fukushima", "Fukushima", "bandai san", "el monte Bandai", "Mount Bandai"),
    ("Ibaraki", "Mito", "nattō", "el nattō, soja fermentada", "nattō, fermented soybeans"),
    ("Tochigi", "Utsunomiya", "tōshōgū", "el santuario Tōshō-gū", "the Tōshō-gū shrine"),
    ("Gunma", "Maebashi", "daruma", "los daruma, muñecos de la suerte", "daruma dolls"),
    ("Saitama", "Urawa", "sōka senbei", "las galletas de arroz de Sōka", "Sōka rice crackers"),
    ("Chiba", "Chiba", "rakkasei", "los cacahuetes", "peanuts"),
    ("Tōkyō", "Tōkyō", "kōkyo", "el Palacio Imperial", "the Imperial Palace"),
    ("Kanagawa", "Yokohama", "daibutsu", "el Gran Buda", "the Great Buddha"),
    ("Niigata", "Niigata", "sado kinzan", "la mina de oro de Sado", "the Sado gold mine"),
    ("Toyama", "Toyama", "kusuri", "las medicinas", "medicines"),
    ("Ishikawa", "Kanazawa", "kenrokuen", "el jardín Kenroku-en", "the Kenroku-en garden"),
    ("Fukui", "Fukui", "tōjinbō", "los acantilados de Tōjinbō", "the Tōjinbō cliffs"),
    ("Yamanashi", "Kōfu", "budō", "las uvas", "grapes"),
    ("Nagano", "Nagano", "zenkōji", "el templo Zenkō-ji", "the Zenkō-ji temple"),
    ("Gifu", "Gifu", "gasshō tsukuri", "las casas de tejado gasshō", "gasshō-style houses"),
    ("Shizuoka", "Shizuoka", "unagi", "las anguilas", "eels"),
    ("Aichi", "Nagoya", "nagoya jō", "el castillo de Nagoya", "Nagoya Castle"),
    ("Mie", "Tsu", "shinju", "las perlas", "pearls"),
    ("Shiga", "Ōtsu", "biwako", "el lago Biwa", "Lake Biwa"),
    ("Kyōto", "Kyōto", "kiyomizudera", "el templo Kiyomizu-dera", "the Kiyomizu-dera temple"),
    ("Ōsaka", "Ōsaka", "ōsaka jō", "el castillo de Osaka", "Osaka Castle"),
    ("Hyōgo", "Kōbe", "himeji jō", "el castillo de Himeji", "Himeji Castle"),
    ("Nara", "Nara", "nara daibutsu", "el Gran Buda de Nara", "the Great Buddha of Nara"),
    ("Wakayama", "Wakayama", "kōya san", "el monte Kōya", "Mount Kōya"),
    ("Tottori", "Tottori", "sakyū", "las dunas", "the sand dunes"),
    ("Hiroshima", "Hiroshima", "miyajima", "la isla de Miyajima", "Miyajima island"),
    ("Shimane", "Matsue", "izumo taisha", "el santuario de Izumo", "the Izumo shrine"),
    ("Okayama", "Okayama", "kōrakuen", "el jardín Kōraku-en", "the Kōraku-en garden"),
    ("Yamaguchi", "Yamaguchi", "akiyoshidō", "la cueva Akiyoshi", "the Akiyoshi cave"),
    ("Tokushima", "Tokushima", "awa odori", "el baile Awa Odori", "the Awa Odori dance"),
    ("Kagawa", "Takamatsu", "konpiragū", "el santuario de Konpira", "the Konpira shrine"),
    ("Ehime", "Matsuyama", "dōgo onsen", "las termas de Dōgo", "the Dōgo hot springs"),
    ("Kōchi", "Kōchi", "harimayabashi", "el puente Harimaya", "the Harimaya bridge"),
    ("Fukuoka", "Fukuoka", "hakata dontaku", "el festival Hakata Dontaku", "the Hakata Dontaku festival"),
    ("Saga", "Saga", "karatsu yaki", "la cerámica de Karatsu", "Karatsu pottery"),
    ("Nagasaki", "Nagasaki", "dejima", "la isla de Dejima", "Dejima island"),
    ("Kumamoto", "Kumamoto", "asozan", "el monte Aso", "Mount Aso"),
    ("Ōita", "Ōita", "sekibutsu", "los budas de piedra", "stone Buddhas"),
    ("Miyazaki", "Miyazaki", "nichinan kaigan", "la costa de Nichinan", "the Nichinan coast"),
    ("Kagoshima", "Kagoshima", "sakurajima", "el volcán Sakurajima", "the Sakurajima volcano"),
    ("Okinawa", "Naha", "shureimon", "la puerta Shurei", "the Shurei gate"),
]

QUE = {1: ("un sitio", "a place"), 2: ("una fiesta o costumbre", "a festival or custom"), 3: ("un producto", "a product")}
PAISAJE = {0: ("montes", "hills"), 1: ("un puerto", "a harbour"), 2: ("una ciudad", "a town"), 3: ("la gran ciudad", "the big city")}

# direccion, como sale, lectura, castellano, ingles
TEXTOS = [
    (0x94EA, "KARA丸", "Karamaru", "Karamaru, el nombre del cuervo", "Karamaru, the crow's name"),
    (0x9517, "珍道中", "chindōchū", "un viaje lleno de percances", "a trip full of mishaps"),
    (0x9532, "© HAL  1984", "", "© HAL 1984", "© HAL 1984"),
    (0x953D, "BY KATSUHIKO.K / NORICO.Y / ISAO.D", "", "por Katsuhiko K., Norico Y. e Isao D.", "by Katsuhiko K., Norico Y. and Isao D."),
    (0x9559, "1 PLAYER ONLY", "", "solo un jugador", "one player only"),
    (0x95C8, "TARGET", "", "destino", "target"),
    (0x95CE, "1 PLAY ONLY", "", "no sale nunca en pantalla: ninguna instrucción lo escribe", "never shown: no instruction writes it"),
    (0x95D9, "START POINT / SELECT", "", "elige dónde empezar", "choose where to start"),
    (0x95EA, "USE JOY STICK / OR CURSOL", "", "con el mando o los cursores (CURSOL, por CURSOR)", "with the joystick or the cursor keys (CURSOL, for CURSOR)"),
    (0x95FF, "GAME START / ATTACK OR SPACE", "", "para empezar, el botón de disparo o la barra", "to start, the fire button or the space bar"),
    (0x9618, "PLAYER READY", "", "jugador, preparado", "player, get ready"),
    (0x9624, "GAME  OVER", "", "fin de la partida", "game over"),
    (0xAB6E, "次は", "tsugi wa", "la siguiente es...", "next is..."),
    (0x9D12, "ようこそ", "yōkoso", "bienvenido a...", "welcome to..."),
    (0xABAE, "祝", "shuku", "enhorabuena", "congratulations"),
    (0xAC0E, "日本一周", "nihon isshū", "la vuelta a Japón", "all the way around Japan"),
    (0x9D15, "市 都 道 府 県", "shi, to, dō, fu, ken", "ciudad, y las cuatro clases de provincia", "city, and the four kinds of prefecture"),
]


def marca(n):
    """El kanji que cierra el nombre: 都 道 府 県."""
    import formatos as F
    p = F.provincias()[n - 1]
    return F.nombre(p["nombre"]) + ("" if p["nombre"][0] < 4 else "県")


def capital(n):
    import formatos as F
    p = F.provincias()[n - 1]
    return F.nombre(p["capital"]) + ("" if p["capital"][0] < 4 else "市")
