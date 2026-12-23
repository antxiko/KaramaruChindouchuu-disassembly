# The prefectures

Each prefecture is a 21-byte record (`provincias`, 0x9934): where it is on the map, how far the dot may stray, the name, the capital, what it is famous for and which landscape it has.

All the pictures come from the ROM (`tools/pantallas.py`). The sky colour is that of the first level; in the game it depends on when you get there. The number at the top is the record's here. In the full 47-prefecture game they were compared with 44 of the cartridge's screens: only the arms of the people, who wave at random, differ.

The readings and translations are ours. What each is famous for is written in hiragana only, with no kanji, and ten letters do not always hold it whole: *asozan* is Mount Aso. Number 21, `がっしょう つくり`, is the roof style usually written *gasshō-zukuri*.

| | Prefecture | Capital | Famous for |
|---|---|---|---|
| ![Hokkaidō](imagenes/tierra_01.png) | **Hokkaidō**<br>北海道<br>0x9934 | Sapporo<br>札幌市 | ゆき まつり<br>*yuki matsuri*<br>the Snow Festival |
| ![Aomori](imagenes/tierra_02.png) | **Aomori**<br>青森県<br>0x9949 | Aomori<br>青森市 | りんご<br>*ringo*<br>apples |
| ![Iwate](imagenes/tierra_03.png) | **Iwate**<br>岩手県<br>0x995E | Morioka<br>盛岡市 | なんぶ てつびん<br>*nanbu tetsubin*<br>Nanbu iron kettles |
| ![Miyagi](imagenes/tierra_04.png) | **Miyagi**<br>宮城県<br>0x9973 | Sendai<br>仙台市 | たなばた まつり<br>*tanabata matsuri*<br>the Tanabata festival |
| ![Akita](imagenes/tierra_05.png) | **Akita**<br>秋田県<br>0x9988 | Akita<br>秋田市 | なまはげ<br>*namahage*<br>the namahage, ogres that visit the houses |
| ![Yamagata](imagenes/tierra_06.png) | **Yamagata**<br>山形県<br>0x999D | Yamagata<br>山形市 | さくらんぼ<br>*sakuranbo*<br>cherries |
| ![Fukushima](imagenes/tierra_07.png) | **Fukushima**<br>福島県<br>0x99B2 | Fukushima<br>福島市 | ばんだい さん<br>*bandai san*<br>Mount Bandai |
| ![Ibaraki](imagenes/tierra_08.png) | **Ibaraki**<br>茨城県<br>0x99C7 | Mito<br>水戸市 | なっとう<br>*nattō*<br>nattō, fermented soybeans |
| ![Tochigi](imagenes/tierra_09.png) | **Tochigi**<br>栃木県<br>0x99DC | Utsunomiya<br>宇都宮市 | とうしょうぐう<br>*tōshōgū*<br>the Tōshō-gū shrine |
| ![Gunma](imagenes/tierra_10.png) | **Gunma**<br>群馬県<br>0x99F1 | Maebashi<br>前橋市 | だるま<br>*daruma*<br>daruma dolls |
| ![Saitama](imagenes/tierra_11.png) | **Saitama**<br>埼玉県<br>0x9A06 | Urawa<br>浦和市 | そうか せんべい<br>*sōka senbei*<br>Sōka rice crackers |
| ![Chiba](imagenes/tierra_12.png) | **Chiba**<br>千葉県<br>0x9A1B | Chiba<br>千葉市 | らっかせい<br>*rakkasei*<br>peanuts |
| ![Tōkyō](imagenes/tierra_13.png) | **Tōkyō**<br>東京都<br>0x9A30 | Tōkyō<br>東京都 | こうきょ<br>*kōkyo*<br>the Imperial Palace |
| ![Kanagawa](imagenes/tierra_14.png) | **Kanagawa**<br>神奈川県<br>0x9A45 | Yokohama<br>横浜市 | だいぶつ<br>*daibutsu*<br>the Great Buddha |
| ![Niigata](imagenes/tierra_15.png) | **Niigata**<br>新潟県<br>0x9A5A | Niigata<br>新潟市 | さど きんざん<br>*sado kinzan*<br>the Sado gold mine |
| ![Toyama](imagenes/tierra_16.png) | **Toyama**<br>富山県<br>0x9A6F | Toyama<br>富山市 | くすり<br>*kusuri*<br>medicines |
| ![Ishikawa](imagenes/tierra_17.png) | **Ishikawa**<br>石川県<br>0x9A84 | Kanazawa<br>金沢市 | けんろく えん<br>*kenrokuen*<br>the Kenroku-en garden |
| ![Fukui](imagenes/tierra_18.png) | **Fukui**<br>福井県<br>0x9A99 | Fukui<br>福井市 | とうじんぼう<br>*tōjinbō*<br>the Tōjinbō cliffs |
| ![Yamanashi](imagenes/tierra_19.png) | **Yamanashi**<br>山梨県<br>0x9AAE | Kōfu<br>甲府市 | ぶどう<br>*budō*<br>grapes |
| ![Nagano](imagenes/tierra_20.png) | **Nagano**<br>長野県<br>0x9AC3 | Nagano<br>長野市 | ぜんこう じ<br>*zenkōji*<br>the Zenkō-ji temple |
| ![Gifu](imagenes/tierra_21.png) | **Gifu**<br>岐阜県<br>0x9AD8 | Gifu<br>岐阜市 | がっしょう つくり<br>*gasshō tsukuri*<br>gasshō-style houses |
| ![Shizuoka](imagenes/tierra_22.png) | **Shizuoka**<br>静岡県<br>0x9AED | Shizuoka<br>静岡市 | うなぎ<br>*unagi*<br>eels |
| ![Aichi](imagenes/tierra_23.png) | **Aichi**<br>愛知県<br>0x9B02 | Nagoya<br>名古屋市 | なごや じょう<br>*nagoya jō*<br>Nagoya Castle |
| ![Mie](imagenes/tierra_24.png) | **Mie**<br>三重県<br>0x9B17 | Tsu<br>津市 | しんじゅ<br>*shinju*<br>pearls |
| ![Shiga](imagenes/tierra_25.png) | **Shiga**<br>滋賀県<br>0x9B2C | Ōtsu<br>大津市 | びわこ<br>*biwako*<br>Lake Biwa |
| ![Kyōto](imagenes/tierra_26.png) | **Kyōto**<br>京都府<br>0x9B41 | Kyōto<br>京都市 | きよみず でら<br>*kiyomizudera*<br>the Kiyomizu-dera temple |
| ![Ōsaka](imagenes/tierra_27.png) | **Ōsaka**<br>大阪府<br>0x9B56 | Ōsaka<br>大阪市 | おおさか じょう<br>*ōsaka jō*<br>Osaka Castle |
| ![Hyōgo](imagenes/tierra_28.png) | **Hyōgo**<br>兵庫県<br>0x9B6B | Kōbe<br>神戸市 | ひめじ じょう<br>*himeji jō*<br>Himeji Castle |
| ![Nara](imagenes/tierra_29.png) | **Nara**<br>奈良県<br>0x9B80 | Nara<br>奈良市 | なら だいぶつ<br>*nara daibutsu*<br>the Great Buddha of Nara |
| ![Wakayama](imagenes/tierra_30.png) | **Wakayama**<br>和歌山県<br>0x9B95 | Wakayama<br>和歌山市 | こうや さん<br>*kōya san*<br>Mount Kōya |
| ![Tottori](imagenes/tierra_31.png) | **Tottori**<br>鳥取県<br>0x9BAA | Tottori<br>鳥取市 | さきゅう<br>*sakyū*<br>the sand dunes |
| ![Hiroshima](imagenes/tierra_32.png) | **Hiroshima**<br>広島県<br>0x9BBF | Hiroshima<br>広島市 | みやじま<br>*miyajima*<br>Miyajima island |
| ![Shimane](imagenes/tierra_33.png) | **Shimane**<br>島根県<br>0x9BD4 | Matsue<br>松江市 | いずも たいしゃ<br>*izumo taisha*<br>the Izumo shrine |
| ![Okayama](imagenes/tierra_34.png) | **Okayama**<br>岡山県<br>0x9BE9 | Okayama<br>岡山市 | こうらくえん<br>*kōrakuen*<br>the Kōraku-en garden |
| ![Yamaguchi](imagenes/tierra_35.png) | **Yamaguchi**<br>山口県<br>0x9BFE | Yamaguchi<br>山口市 | あきよしどう<br>*akiyoshidō*<br>the Akiyoshi cave |
| ![Tokushima](imagenes/tierra_36.png) | **Tokushima**<br>徳島県<br>0x9C13 | Tokushima<br>徳島市 | あわ おどり<br>*awa odori*<br>the Awa Odori dance |
| ![Kagawa](imagenes/tierra_37.png) | **Kagawa**<br>香川県<br>0x9C28 | Takamatsu<br>高松市 | こんぴら ぐう<br>*konpiragū*<br>the Konpira shrine |
| ![Ehime](imagenes/tierra_38.png) | **Ehime**<br>愛媛県<br>0x9C3D | Matsuyama<br>松山市 | どうご おんせん<br>*dōgo onsen*<br>the Dōgo hot springs |
| ![Kōchi](imagenes/tierra_39.png) | **Kōchi**<br>高知県<br>0x9C52 | Kōchi<br>高知市 | はりまや ばし<br>*harimayabashi*<br>the Harimaya bridge |
| ![Fukuoka](imagenes/tierra_40.png) | **Fukuoka**<br>福岡県<br>0x9C67 | Fukuoka<br>福岡市 | はかた どんたく<br>*hakata dontaku*<br>the Hakata Dontaku festival |
| ![Saga](imagenes/tierra_41.png) | **Saga**<br>佐賀県<br>0x9C7C | Saga<br>佐賀市 | からつ やき<br>*karatsu yaki*<br>Karatsu pottery |
| ![Nagasaki](imagenes/tierra_42.png) | **Nagasaki**<br>長崎県<br>0x9C91 | Nagasaki<br>長崎市 | でじま<br>*dejima*<br>Dejima island |
| ![Kumamoto](imagenes/tierra_43.png) | **Kumamoto**<br>熊本県<br>0x9CA6 | Kumamoto<br>熊本市 | あそ ざん<br>*asozan*<br>Mount Aso |
| ![Ōita](imagenes/tierra_44.png) | **Ōita**<br>大分県<br>0x9CBB | Ōita<br>大分市 | せき ぶつ<br>*sekibutsu*<br>stone Buddhas |
| ![Miyazaki](imagenes/tierra_45.png) | **Miyazaki**<br>宮崎県<br>0x9CD0 | Miyazaki<br>宮崎市 | にちなん かいがん<br>*nichinan kaigan*<br>the Nichinan coast |
| ![Kagoshima](imagenes/tierra_46.png) | **Kagoshima**<br>鹿児島県<br>0x9CE5 | Kagoshima<br>鹿児島市 | さくら じま<br>*sakurajima*<br>the Sakurajima volcano |
| ![Okinawa](imagenes/tierra_47.png) | **Okinawa**<br>沖縄県<br>0x9CFA | Naha<br>那覇市 | しゅれい もん<br>*shureimon*<br>the Shurei gate |

## Three kinds of famous things

| | |
|---|---|
| ![place](imagenes/icono_sitio.png) | a place |
| ![festival](imagenes/icono_fiesta.png) | a festival or a custom |
| ![product](imagenes/icono_producto.png) | a product |

## How it knows where you are

It does not look at the drawing of the map. Each prefecture is a rectangle around its centre, and the game goes through the 47 records and takes the first one that contains the dot (`busca_provincia`, 0x90A1). Where two overlap, the lower number wins. That is why the name at the bottom does not always agree with the lines on the map. Over the sea you get three clouds.
