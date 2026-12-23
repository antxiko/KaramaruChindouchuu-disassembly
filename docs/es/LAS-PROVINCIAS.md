# Las provincias

Cada provincia es una ficha de 21 bytes (`provincias`, 0x9934): dónde está en el mapa, cuánto puede apartarse el punto, el nombre, la capital, lo que la hace famosa y qué paisaje tiene.

Todos los dibujos salen de la ROM (`tools/pantallas.py`). Los colores del cielo son los del primer nivel; en el juego dependen de cuándo se llegue. El número de arriba es aquí el de la ficha. En la partida entera de 47 provincias se han comparado con 44 pantallas del cartucho: solo cambian los brazos de la gente, que saluda al azar.

Las lecturas y las traducciones son nuestras. Lo famoso va escrito solo en hiragana, sin kanji, y en diez letras no siempre cabe entero: donde pone *asozan* se entiende el monte Aso. La número 21, `がっしょう つくり`, es la forma de tejado que suele escribirse *gasshō-zukuri*.

| | Provincia | Capital | Lo famoso |
|---|---|---|---|
| ![Hokkaidō](../imagenes/tierra_01.png) | **Hokkaidō**<br>北海道<br>0x9934 | Sapporo<br>札幌市 | ゆき まつり<br>*yuki matsuri*<br>el festival de la nieve |
| ![Aomori](../imagenes/tierra_02.png) | **Aomori**<br>青森県<br>0x9949 | Aomori<br>青森市 | りんご<br>*ringo*<br>las manzanas |
| ![Iwate](../imagenes/tierra_03.png) | **Iwate**<br>岩手県<br>0x995E | Morioka<br>盛岡市 | なんぶ てつびん<br>*nanbu tetsubin*<br>las teteras de hierro de Nanbu |
| ![Miyagi](../imagenes/tierra_04.png) | **Miyagi**<br>宮城県<br>0x9973 | Sendai<br>仙台市 | たなばた まつり<br>*tanabata matsuri*<br>el festival de Tanabata |
| ![Akita](../imagenes/tierra_05.png) | **Akita**<br>秋田県<br>0x9988 | Akita<br>秋田市 | なまはげ<br>*namahage*<br>los namahage, unos ogros que van por las casas |
| ![Yamagata](../imagenes/tierra_06.png) | **Yamagata**<br>山形県<br>0x999D | Yamagata<br>山形市 | さくらんぼ<br>*sakuranbo*<br>las cerezas |
| ![Fukushima](../imagenes/tierra_07.png) | **Fukushima**<br>福島県<br>0x99B2 | Fukushima<br>福島市 | ばんだい さん<br>*bandai san*<br>el monte Bandai |
| ![Ibaraki](../imagenes/tierra_08.png) | **Ibaraki**<br>茨城県<br>0x99C7 | Mito<br>水戸市 | なっとう<br>*nattō*<br>el nattō, soja fermentada |
| ![Tochigi](../imagenes/tierra_09.png) | **Tochigi**<br>栃木県<br>0x99DC | Utsunomiya<br>宇都宮市 | とうしょうぐう<br>*tōshōgū*<br>el santuario Tōshō-gū |
| ![Gunma](../imagenes/tierra_10.png) | **Gunma**<br>群馬県<br>0x99F1 | Maebashi<br>前橋市 | だるま<br>*daruma*<br>los daruma, muñecos de la suerte |
| ![Saitama](../imagenes/tierra_11.png) | **Saitama**<br>埼玉県<br>0x9A06 | Urawa<br>浦和市 | そうか せんべい<br>*sōka senbei*<br>las galletas de arroz de Sōka |
| ![Chiba](../imagenes/tierra_12.png) | **Chiba**<br>千葉県<br>0x9A1B | Chiba<br>千葉市 | らっかせい<br>*rakkasei*<br>los cacahuetes |
| ![Tōkyō](../imagenes/tierra_13.png) | **Tōkyō**<br>東京都<br>0x9A30 | Tōkyō<br>東京都 | こうきょ<br>*kōkyo*<br>el Palacio Imperial |
| ![Kanagawa](../imagenes/tierra_14.png) | **Kanagawa**<br>神奈川県<br>0x9A45 | Yokohama<br>横浜市 | だいぶつ<br>*daibutsu*<br>el Gran Buda |
| ![Niigata](../imagenes/tierra_15.png) | **Niigata**<br>新潟県<br>0x9A5A | Niigata<br>新潟市 | さど きんざん<br>*sado kinzan*<br>la mina de oro de Sado |
| ![Toyama](../imagenes/tierra_16.png) | **Toyama**<br>富山県<br>0x9A6F | Toyama<br>富山市 | くすり<br>*kusuri*<br>las medicinas |
| ![Ishikawa](../imagenes/tierra_17.png) | **Ishikawa**<br>石川県<br>0x9A84 | Kanazawa<br>金沢市 | けんろく えん<br>*kenrokuen*<br>el jardín Kenroku-en |
| ![Fukui](../imagenes/tierra_18.png) | **Fukui**<br>福井県<br>0x9A99 | Fukui<br>福井市 | とうじんぼう<br>*tōjinbō*<br>los acantilados de Tōjinbō |
| ![Yamanashi](../imagenes/tierra_19.png) | **Yamanashi**<br>山梨県<br>0x9AAE | Kōfu<br>甲府市 | ぶどう<br>*budō*<br>las uvas |
| ![Nagano](../imagenes/tierra_20.png) | **Nagano**<br>長野県<br>0x9AC3 | Nagano<br>長野市 | ぜんこう じ<br>*zenkōji*<br>el templo Zenkō-ji |
| ![Gifu](../imagenes/tierra_21.png) | **Gifu**<br>岐阜県<br>0x9AD8 | Gifu<br>岐阜市 | がっしょう つくり<br>*gasshō tsukuri*<br>las casas de tejado gasshō |
| ![Shizuoka](../imagenes/tierra_22.png) | **Shizuoka**<br>静岡県<br>0x9AED | Shizuoka<br>静岡市 | うなぎ<br>*unagi*<br>las anguilas |
| ![Aichi](../imagenes/tierra_23.png) | **Aichi**<br>愛知県<br>0x9B02 | Nagoya<br>名古屋市 | なごや じょう<br>*nagoya jō*<br>el castillo de Nagoya |
| ![Mie](../imagenes/tierra_24.png) | **Mie**<br>三重県<br>0x9B17 | Tsu<br>津市 | しんじゅ<br>*shinju*<br>las perlas |
| ![Shiga](../imagenes/tierra_25.png) | **Shiga**<br>滋賀県<br>0x9B2C | Ōtsu<br>大津市 | びわこ<br>*biwako*<br>el lago Biwa |
| ![Kyōto](../imagenes/tierra_26.png) | **Kyōto**<br>京都府<br>0x9B41 | Kyōto<br>京都市 | きよみず でら<br>*kiyomizudera*<br>el templo Kiyomizu-dera |
| ![Ōsaka](../imagenes/tierra_27.png) | **Ōsaka**<br>大阪府<br>0x9B56 | Ōsaka<br>大阪市 | おおさか じょう<br>*ōsaka jō*<br>el castillo de Osaka |
| ![Hyōgo](../imagenes/tierra_28.png) | **Hyōgo**<br>兵庫県<br>0x9B6B | Kōbe<br>神戸市 | ひめじ じょう<br>*himeji jō*<br>el castillo de Himeji |
| ![Nara](../imagenes/tierra_29.png) | **Nara**<br>奈良県<br>0x9B80 | Nara<br>奈良市 | なら だいぶつ<br>*nara daibutsu*<br>el Gran Buda de Nara |
| ![Wakayama](../imagenes/tierra_30.png) | **Wakayama**<br>和歌山県<br>0x9B95 | Wakayama<br>和歌山市 | こうや さん<br>*kōya san*<br>el monte Kōya |
| ![Tottori](../imagenes/tierra_31.png) | **Tottori**<br>鳥取県<br>0x9BAA | Tottori<br>鳥取市 | さきゅう<br>*sakyū*<br>las dunas |
| ![Hiroshima](../imagenes/tierra_32.png) | **Hiroshima**<br>広島県<br>0x9BBF | Hiroshima<br>広島市 | みやじま<br>*miyajima*<br>la isla de Miyajima |
| ![Shimane](../imagenes/tierra_33.png) | **Shimane**<br>島根県<br>0x9BD4 | Matsue<br>松江市 | いずも たいしゃ<br>*izumo taisha*<br>el santuario de Izumo |
| ![Okayama](../imagenes/tierra_34.png) | **Okayama**<br>岡山県<br>0x9BE9 | Okayama<br>岡山市 | こうらくえん<br>*kōrakuen*<br>el jardín Kōraku-en |
| ![Yamaguchi](../imagenes/tierra_35.png) | **Yamaguchi**<br>山口県<br>0x9BFE | Yamaguchi<br>山口市 | あきよしどう<br>*akiyoshidō*<br>la cueva Akiyoshi |
| ![Tokushima](../imagenes/tierra_36.png) | **Tokushima**<br>徳島県<br>0x9C13 | Tokushima<br>徳島市 | あわ おどり<br>*awa odori*<br>el baile Awa Odori |
| ![Kagawa](../imagenes/tierra_37.png) | **Kagawa**<br>香川県<br>0x9C28 | Takamatsu<br>高松市 | こんぴら ぐう<br>*konpiragū*<br>el santuario de Konpira |
| ![Ehime](../imagenes/tierra_38.png) | **Ehime**<br>愛媛県<br>0x9C3D | Matsuyama<br>松山市 | どうご おんせん<br>*dōgo onsen*<br>las termas de Dōgo |
| ![Kōchi](../imagenes/tierra_39.png) | **Kōchi**<br>高知県<br>0x9C52 | Kōchi<br>高知市 | はりまや ばし<br>*harimayabashi*<br>el puente Harimaya |
| ![Fukuoka](../imagenes/tierra_40.png) | **Fukuoka**<br>福岡県<br>0x9C67 | Fukuoka<br>福岡市 | はかた どんたく<br>*hakata dontaku*<br>el festival Hakata Dontaku |
| ![Saga](../imagenes/tierra_41.png) | **Saga**<br>佐賀県<br>0x9C7C | Saga<br>佐賀市 | からつ やき<br>*karatsu yaki*<br>la cerámica de Karatsu |
| ![Nagasaki](../imagenes/tierra_42.png) | **Nagasaki**<br>長崎県<br>0x9C91 | Nagasaki<br>長崎市 | でじま<br>*dejima*<br>la isla de Dejima |
| ![Kumamoto](../imagenes/tierra_43.png) | **Kumamoto**<br>熊本県<br>0x9CA6 | Kumamoto<br>熊本市 | あそ ざん<br>*asozan*<br>el monte Aso |
| ![Ōita](../imagenes/tierra_44.png) | **Ōita**<br>大分県<br>0x9CBB | Ōita<br>大分市 | せき ぶつ<br>*sekibutsu*<br>los budas de piedra |
| ![Miyazaki](../imagenes/tierra_45.png) | **Miyazaki**<br>宮崎県<br>0x9CD0 | Miyazaki<br>宮崎市 | にちなん かいがん<br>*nichinan kaigan*<br>la costa de Nichinan |
| ![Kagoshima](../imagenes/tierra_46.png) | **Kagoshima**<br>鹿児島県<br>0x9CE5 | Kagoshima<br>鹿児島市 | さくら じま<br>*sakurajima*<br>el volcán Sakurajima |
| ![Okinawa](../imagenes/tierra_47.png) | **Okinawa**<br>沖縄県<br>0x9CFA | Naha<br>那覇市 | しゅれい もん<br>*shureimon*<br>la puerta Shurei |

## Tres clases de cosas famosas

| | |
|---|---|
| ![sitio](../imagenes/icono_sitio.png) | un sitio |
| ![fiesta](../imagenes/icono_fiesta.png) | una fiesta o una costumbre |
| ![producto](../imagenes/icono_producto.png) | un producto |

## Cómo sabe dónde está

No mira el dibujo del mapa. Cada provincia es un rectángulo alrededor de su centro, y el juego recorre las 47 fichas y se queda con la primera que contiene el punto (`busca_provincia`, 0x90A1). Donde dos se pisan gana la de número más bajo. Por eso el nombre de abajo no siempre coincide con las líneas del mapa. En el mar salen tres nubes.
