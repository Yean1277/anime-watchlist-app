// Illustration index | display title | search aliases. Hand-curated for quick offline entry.
const titles = '''
19|葬送的芙莉莲|葬送のフリーレン|Frieren|Frieren Beyond Journey's End|Sousou no Frieren|葬送的芙莉蓮|芙莉莲|zsd fll
1|你的名字。|君の名は。|Your Name|Kimi no Na wa|ndmz
16|鬼灭之刃|鬼滅之刃|鬼滅の刃|Demon Slayer|Kimetsu no Yaiba|gmzr
2|千与千寻|千與千尋|千と千尋の神隠し|Spirited Away|神隐少女|神隱少女|qyqx
20|排球少年！！|ハイキュー!!|Haikyuu|Haikyu|pqsn
9|夏目友人帐|夏目友人帳|Natsume Yuujinchou|Natsume's Book of Friends|xmyrz
12|进击的巨人|進擊的巨人|進撃の巨人|Attack on Titan|Shingeki no Kyojin|AOT|jjdjr
8|海贼王|航海王|海賊王|ONE PIECE|ワンピース|hzw
24|间谍过家家|間諜家家酒|间谍家家酒|SPY×FAMILY|SPY X FAMILY|jdgjj
14|咒术回战|咒術回戰|呪術廻戦|Jujutsu Kaisen|JJK|zshz
17|火影忍者|NARUTO|ナルト|hyrz
11|灌篮高手|灌籃高手|SLAM DUNK|スラムダンク|glgs
26|紫罗兰永恒花园|紫羅蘭永恆花園|Violet Evergarden|ヴァイオレット・エヴァーガーデン|京紫
27|铃芽之旅|鈴芽之旅|すずめの戸締まり|Suzume|Suzume no Tojimari|铃芽户缔|lyzl
18|孤独摇滚！|孤獨搖滾|ぼっち・ざ・ろっく！|Bocchi the Rock|gdyg
4|哈尔的移动城堡|霍爾的移動城堡|ハウルの動く城|Howl's Moving Castle
10|龙猫|龍貓|となりのトトロ|My Neighbor Totoro|Totoro
5|秒速5厘米|秒速五厘米|秒速５センチメートル|5 Centimeters per Second|Byousoku 5 Centimeter
7|四月是你的谎言|四月是你的謊言|四月は君の嘘|Your Lie in April|Shigatsu wa Kimi no Uso|四谎
3|天气之子|天気の子|天氣之子|Weathering with You|Tenki no Ko
6|药屋少女的呢喃|藥師少女的獨語|药师少女的独语|薬屋のひとりごと|The Apothecary Diaries|Kusuriya no Hitorigoto
15|间谍教室|スパイ教室|Spy Classroom
24|名侦探柯南|名偵探柯南|名探偵コナン|Detective Conan|Case Closed|柯南|mztkn
16|死神|BLEACH|ブリーチ|境界
23|龙珠|七龙珠|七龍珠|ドラゴンボール|Dragon Ball
29|电锯人|鏈鋸人|链锯人|チェンソーマン|Chainsaw Man|djr
25|声之形|聲の形|聲之形|A Silent Voice|Koe no Katachi
21|死亡笔记|死亡筆記本|デスノート|Death Note|死亡笔记本
4|天空之城|天空の城ラピュタ|Castle in the Sky|Laputa
10|魔女宅急便|魔女の宅急便|Kiki's Delivery Service
28|崖上的波妞|崖の上のポニョ|Ponyo|悬崖上的金鱼姬
2|幽灵公主|幽靈公主|もののけ姫|Princess Mononoke
31|红猪|紅の豚|Porco Rosso
7|起风了|風立ちぬ|The Wind Rises|风起了
28|借东西的小人阿莉埃蒂|借りぐらしのアリエッティ|Arrietty
15|风之谷|風の谷のナウシカ|Nausicaä of the Valley of the Wind
2|你想活出怎样的人生|君たちはどう生きるか|The Boy and the Heron|苍鹭与少年
30|萤火虫之墓|火垂るの墓|Grave of the Fireflies
5|侧耳倾听|耳をすませば|Whisper of the Heart
10|猫的报恩|猫の恩返し|The Cat Returns
28|言叶之庭|言の葉の庭|The Garden of Words
2|萤火之森|蛍火の杜へ|Hotarubi no Mori e
1|星之声|ほしのこえ|Voices of a Distant Star
3|穿越时空的少女|時をかける少女|The Girl Who Leapt Through Time
30|夏日大作战|サマーウォーズ|Summer Wars
13|狼的孩子雨和雪|おおかみこどもの雨と雪|Wolf Children
0|通往夏天的隧道，再见的出口|夏へのトンネル、さよならの出口|The Tunnel to Summer, the Exit of Goodbyes
22|我想吃掉你的胰脏|君の膵臓をたべたい|I Want to Eat Your Pancreas
30|烟花|打ち上げ花火、下から見るか？横から見るか？|Fireworks
3|你好世界|HELLO WORLD
4|朝花夕誓|さよならの朝に約束の花をかざろう|Maquia
26|致不灭的你|不滅のあなたへ|To Your Eternity
18|轻音少女|けいおん！|K-ON|轻音部
18|BanG Dream! It's MyGO!!!!!|MyGO
18|Girls Band Cry|ガールズバンドクライ|哭泣少女乐队
25|吹响吧！上低音号|響け！ユーフォニアム|Sound Euphonium|京吹
18|NANA|娜娜|ナナ
25|Angel Beats!|天使的心跳
5|CLANNAD|团子大家族
13|CLANNAD AFTER STORY|团子大家族第二季
30|未闻花名|あの日見た花の名前を僕達はまだ知らない。|Anohana|我们仍未知道那天所看见的花的名字
25|冰菓|氷菓|Hyouka
22|辉夜大小姐想让我告白|かぐや様は告らせたい|Kaguya-sama Love is War|辉夜姬想让人告白
5|好想告诉你|君に届け|Kimi ni Todoke|From Me to You
0|青春猪头少年不会梦到兔女郎学姐|青春ブタ野郎はバニーガール先輩の夢を見ない|Rascal Does Not Dream of Bunny Girl Senpai|青猪
7|我的青春恋爱物语果然有问题|やはり俺の青春ラブコメはまちがっている。|Oregairu|春物
25|堀与宫村|ホリミヤ|Horimiya|堀與宮村
22|龙与虎|とらドラ！|Toradora
22|五等分的新娘|五等分の花嫁|The Quintessential Quintuplets
5|樱花庄的宠物女孩|さくら荘のペットな彼女|Sakurasou no Pet na Kanojo
5|擅长捉弄的高木同学|からかい上手の高木さん|Teasing Master Takagi-san
22|更衣人偶坠入爱河|その着せ替え人形は恋をする|My Dress-Up Darling|恋上换装娃娃
7|跃动青春|スキップとローファー|Skip and Loafer
9|水果篮子|フルーツバスケット|Fruits Basket
5|月色真美|月がきれい|Tsuki ga Kirei
30|月刊少女野崎君|月刊少女野崎くん|Monthly Girls' Nozaki-kun
22|会长是女仆大人|会長はメイド様！|Maid Sama
22|樱兰高校男公关部|桜蘭高校ホスト部|Ouran High School Host Club
25|中二病也要谈恋爱|中二病でも恋がしたい！|Love Chunibyo & Other Delusions
5|古见同学有交流障碍症|古見さんは、コミュ症です。|Komi Can't Communicate
22|败犬女主太多了！|負けヒロインが多すぎる！|Makeine
18|我推的孩子|【推しの子】|Oshi no Ko
25|章鱼哔的原罪|タコピーの原罪|Takopi's Original Sin
0|日常|Nichijou
15|悠哉日常大王|のんのんびより|Non Non Biyori
13|摇曳露营△|ゆるキャン△|Laid-Back Camp|Yuru Camp
13|比宇宙更远的地方|宇宙よりも遠い場所|A Place Further Than the Universe
7|小林家的龙女仆|小林さんちのメイドラゴン|Miss Kobayashi's Dragon Maid
22|请问您今天要来点兔子吗|ご注文はうさぎですか|Is the Order a Rabbit
17|食戟之灵|食戟のソーマ|Food Wars|Shokugeki no Soma
11|黑子的篮球|黒子のバスケ|Kuroko no Basket
11|灌篮高手电影版|THE FIRST SLAM DUNK|灌篮高手剧场版
20|蓝色监狱|ブルーロック|Blue Lock
20|网球王子|テニスの王子様|The Prince of Tennis
0|强风吹拂|風が強く吹いている|Run with the Wind
29|头文字D|頭文字D|Initial D
8|Free!|男子游泳部
20|足球小将|キャプテン翼|Captain Tsubasa
13|冰上的尤里|ユーリ!!! on ICE|Yuri on Ice
16|火影忍者疾风传|ナルト疾風伝|Naruto Shippuden
6|银魂|銀魂|Gintama
16|浪客剑心|るろうに剣心|Rurouni Kenshin
16|犬夜叉|Inuyasha
12|钢之炼金术师|鋼の錬金術師|Fullmetal Alchemist|钢炼
12|钢之炼金术师 FA|鋼の錬金術師 FULLMETAL ALCHEMIST|Fullmetal Alchemist Brotherhood|钢炼FA|FMAB
14|一拳超人|ワンパンマン|One Punch Man
14|灵能百分百|モブサイコ100|Mob Psycho 100
14|我的英雄学院|僕のヒーローアカデミア|My Hero Academia|Boku no Hero Academia
3|全职猎人|HUNTER×HUNTER|Hunter X Hunter|全职猎人2011|猎人
10|美少女战士|美少女戦士セーラームーン|Sailor Moon
4|魔卡少女樱|カードキャプターさくら|Cardcaptor Sakura|百变小樱
19|妖精的尾巴|FAIRY TAIL
21|黑执事|黒執事|Black Butler
14|东京喰种|東京喰種|东京食尸鬼|Tokyo Ghoul
29|东京复仇者|東京リベンジャーズ|Tokyo Revengers
8|文豪野犬|文豪ストレイドッグス|Bungo Stray Dogs
23|JOJO的奇妙冒险|ジョジョの奇妙な冒険|JoJo's Bizarre Adventure|JOJO
2|地狱乐|地獄楽|Hell's Paradise
10|野良神|ノラガミ|Noragami
3|炎炎消防队|炎炎ノ消防隊|Fire Force
21|怪兽8号|怪獣8号|Kaiju No. 8
23|胆大党|ダンダダン|Dan Da Dan|超自然武装当哒当
14|我独自升级|俺だけレベルアップな件|Solo Leveling
16|坂本日常|SAKAMOTO DAYS
17|迷宫饭|ダンジョン飯|Delicious in Dungeon|Dungeon Meshi
19|无职转生|無職転生|Mushoku Tensei
19|关于我转生变成史莱姆这档事|転生したらスライムだった件|That Time I Got Reincarnated as a Slime|转生史莱姆
4|Re：从零开始的异世界生活|Re:ゼロから始める異世界生活|Re:Zero|从零开始的异世界生活
19|为美好的世界献上祝福！|この素晴らしい世界に祝福を！|Konosuba
21|OVERLORD|オーバーロード|不死者之王|骨王
16|刀剑神域|ソードアート・オンライン|Sword Art Online|SAO
19|魔法少女小圆|魔法少女まどか☆マギカ|Puella Magi Madoka Magica
21|魔法使的新娘|魔法使いの嫁|The Ancient Magus' Bride
19|魔女之旅|魔女の旅々|Wandering Witch
15|来自深渊|メイドインアビス|Made in Abyss
4|国王排名|王様ランキング|Ranking of Kings
21|约定的梦幻岛|約束のネバーランド|The Promised Neverland
8|冰海战记|ヴィンランド・サガ|Vinland Saga|海盗战记
16|Fate/stay night|命运之夜
21|Fate/Zero|命运之夜前传
16|Fate/stay night Unlimited Blade Works|Fate UBW
3|新世纪福音战士|新世紀エヴァンゲリオン|Neon Genesis Evangelion|EVA
23|星际牛仔|カウボーイビバップ|Cowboy Bebop
14|赛博朋克：边缘行者|サイバーパンク エッジランナーズ|Cyberpunk Edgerunners
14|攻壳机动队|攻殻機動隊|Ghost in the Shell
24|命运石之门|シュタインズ・ゲート|Steins;Gate|石头门
14|心理测量者|PSYCHO-PASS
23|机动战士高达|機動戦士ガンダム|Mobile Suit Gundam
31|反叛的鲁路修|コードギアス 反逆のルルーシュ|Code Geass|叛逆的鲁鲁修
31|86－不存在的战区－|86 エイティシックス|86 Eighty Six|86
14|阿基拉|AKIRA
21|怪物|MONSTER
24|只有我不在的街道|僕だけがいない街|Erased
0|夏日重现|サマータイムレンダ|Summer Time Rendering
21|寄生兽|寄生獣|Parasyte
9|虫师|蟲師|Mushishi
9|昭和元禄落语心中|昭和元禄落語心中
13|三月的狮子|3月のライオン|March Comes in Like a Lion
25|哆啦A梦|ドラえもん|Doraemon|机器猫
17|蜡笔小新|クレヨンしんちゃん|Crayon Shin-chan
7|樱桃小丸子|ちびまる子ちゃん|Chibi Maruko-chan
7|宝可梦|精灵宝可梦|神奇宝贝|口袋妖怪|ポケットモンスター|Pokemon|Pokémon
23|数码宝贝|数码暴龙|デジモンアドベンチャー|Digimon Adventure
2|罗小黑战记|The Legend of Hei
16|一人之下|Hitori no Shita
24|时光代理人|Link Click
9|天官赐福|Heaven Official's Blessing
16|魔道祖师|Mo Dao Zu Shi
12|斗罗大陆|Soul Land
2|凡人修仙传
3|斗破苍穹
14|全职高手|The King's Avatar
6|刺客伍六七|伍六七|Scissor Seven
28|大鱼海棠|Big Fish and Begonia
16|哪吒之魔童降世|哪吒|Ne Zha
8|哪吒之魔童闹海|Ne Zha 2
''';
