import Foundation
/// One thing on a plate. A meal is a few of these together. Your own dishes have no kind until you give them one.
struct Food: Equatable, Identifiable { var id: String; var name: String; var kind: FoodKind?; var diet: Diet; var region: String; var items: [String]; var aka: [String] = []; var loose: [String] = [] }
let FOOD_KINDS: [(id: FoodKind, name: String)] = [(.rice, "Rice"), (.bread, "Ruti and bread"), (.dal, "Dal"), (.veg, "Torkari"), (.fish, "Fish"), (.meat, "Meat and egg"), (.fry, "Bhaja"), (.side, "On the side"), (.breakfast, "Breakfast"), (.snack, "Snacks"), (.quick, "Quick and café"), (.sweet, "Sweets and fruit"), (.drink, "Drinks")]
/// Which shelf to look at first for each meal.
let ORDER: [Slot: [FoodKind]] = [.breakfast: [.breakfast, .bread, .meat, .sweet, .drink, .veg, .dal, .side, .quick, .snack, .fry, .rice, .fish], .lunch: [.rice, .bread, .dal, .fry, .veg, .fish, .meat, .side, .sweet, .quick, .drink, .snack, .breakfast], .chai: [.snack, .drink, .fry, .quick, .sweet, .bread, .meat, .side, .breakfast, .dal, .veg, .fish, .rice], .dinner: [.bread, .rice, .dal, .veg, .fish, .meat, .fry, .side, .quick, .sweet, .drink, .snack, .breakfast]]
private let REGION = ["B": "Bengal", "E": "Everywhere", "M": "Maharashtra", "P": "Punjab", "RJ": "Rajasthan", "U": "Uttar Pradesh", "BR": "Bihar", "H": "Hills", "A": "Assam", "O": "Odisha", "T": "Tamil Nadu", "K": "Karnataka", "KL": "Kerala", "AP": "Andhra", "TS": "Telangana", "G": "Gujarat", "GA": "Goa", "KS": "Kashmir"]
/// name | veg, egg or non-veg | from | what to buy | other names and spellings. A ~ marks a loose word: it finds the food, but your own word stays on the plate.
private let RAW = """
# rice
Bhat|v|E|rice|rice,steamed rice,white rice,chawal,bhaat
Ghee bhat|v|B|rice,ghee|ghee rice
Panta bhat|v|B|rice,onion,green chilli
Khichuri|v|B|gobindobhog rice,moong dal,ghee|khichdi
Bhoger khichuri|v|B|gobindobhog rice,moong dal,potato,green peas,ghee
Polao|v|B|gobindobhog rice,ghee,cashews|pulao
Basanti polao|v|B|gobindobhog rice,ghee,cashews,raisins|mishti polao
Kolkata mutton biryani|n|B|basmati rice,mutton,potato,curd,onion,kewra|mutton biryani,mutton biriyani
Kolkata chicken biryani|n|B|basmati rice,chicken,potato,eggs,curd|~biryani,~biriyani,chicken biryani,chicken biriyani
Egg biryani|e|E|basmati rice,eggs,onion,curd|~biriyani
Veg biryani|v|E|basmati rice,carrot,beans,cauliflower,curd|~biriyani
Brown rice|v|E|brown rice
Jeera rice|v|E|basmati rice,cumin
Vegetable pulao|v|E|basmati rice,green peas,carrot,beans|veg polao
Vegetable khichdi|v|E|rice,moong dal,carrot,green peas,ghee
Veg fried rice|v|E|rice,carrot,beans,capsicum|~fried rice
Egg fried rice|e|E|rice,eggs,carrot,beans|~fried rice
Chicken fried rice|n|E|rice,chicken,eggs,carrot|~fried rice
Kimchi fried rice|e|E|rice,kimchi,eggs,garlic
Tehri|v|U|basmati rice,potato,cauliflower,green peas
Lucknowi biryani|n|U|basmati rice,mutton,curd,saffron|~biriyani
Hyderabadi biryani|n|TS|basmati rice,chicken,curd,mint,onion|~biriyani
Curd rice|v|T|rice,curd,curry leaves|thayir sadam,doi bhat
Lemon rice|v|T|rice,lemon,peanuts,curry leaves
Sambar sadam|v|T|rice,toor dal,drumstick
Tamarind rice|v|AP|rice,tamarind,peanuts,curry leaves|pulihora
Coconut rice|v|KL|rice,coconut,curry leaves
Bisi bele bath|v|K|rice,toor dal,carrot,beans,ghee
Pakhala bhaat|v|O|rice,curd,cucumber
# bread
Ruti|v|E|atta|roti,chapati,phulka,rooti
Luchi|v|B|maida,oil
Porota|v|E|maida,oil|paratha
Moglai porota|e|B|maida,eggs,onion,green chilli|mughlai paratha
Koraishutir kochuri|v|B|maida,green peas,ginger|matar kachori
Radhaballabhi|v|B|maida,urad dal
Dal puri|v|B|maida,chana dal
Puri|v|E|atta,oil|poori
Lachha paratha|v|E|maida,ghee
Paneer paratha|v|E|atta,paneer,green chilli
Naan|v|E|maida,curd
Garlic naan|v|E|maida,curd,garlic,butter
Pav|v|E|pav|pao,bun
Bread|v|E|bread|pauruti,paurutti
Pita|v|E|pita
Aloo paratha|v|P|atta,potato,green chilli|alu porota
Gobi paratha|v|P|atta,cauliflower,ginger|kopir porota
Kulcha|v|P|maida,curd|kulche
Makki roti|v|P|maize flour,ghee
Bajra roti|v|RJ|bajra flour,ghee
Baati|v|RJ|atta,ghee
Bedmi puri|v|U|atta,urad dal
Litti|v|BR|atta,sattu
Bhakri|v|M|jowar flour
Thalipeeth|v|M|besan,atta,onion
Methi thepla|v|G|atta,methi leaves,curd
Akki roti|v|K|rice flour,onion,coconut
Ragi mudde|v|K|ragi flour
Poi|v|GA|poi
# dal
Dal|v|E|dal|daal,lentils
Musur dal|v|B|masoor dal,onion|masoor dal,red lentils
Bhaja muger dal|v|B|moong dal,ghee|moong dal,mug dal,muger dal
Cholar dal|v|B|chana dal,coconut|chana dal
Biulir dal|v|B|urad dal,fennel,ginger|kolai dal,urad dal
Motor dal|v|B|matar dal
Lau diye muger dal|v|B|moong dal,bottle gourd|lau dal
Tetor dal|v|B|moong dal,bitter gourd
Aam dal|v|B|masoor dal,raw mango|tok dal
Macher matha diye dal|n|B|moong dal,fish head|muri ghonto,fish head dal
Dal tadka|v|E|toor dal,garlic,cumin|yellow dal,tarka dal,dal fry
Panchmel dal|v|RJ|toor dal,chana dal,ghee
Arhar dal|v|U|toor dal|toor dal
Lauki chana dal|v|U|bottle gourd,chana dal
Rajma|v|P|rajma,onion,tomato,ginger|kidney beans
Chole|v|P|chickpeas,onion,tomato|chana masala,chhole
Dal makhani|v|P|urad dal,rajma,butter,cream
Kadhi pakora|v|P|curd,besan,onion|kadhi
Varan|v|M|toor dal,ghee
Matki usal|v|M|matki,onion|sprouts curry
Gujarati dal|v|G|toor dal,jaggery,peanuts
Sambar|v|T|toor dal,drumstick,tamarind|sambhar
Rasam|v|T|tomato,tamarind,black pepper|saaru
Saaru|v|K|toor dal,spinach
Kadala curry|v|KL|black chana,coconut
Gongura pappu|v|AP|toor dal,gongura leaves,garlic
Dalma|v|O|toor dal,raw papaya,pumpkin,drumstick
# veg
Shukto|v|B|bitter gourd,raw banana,drumstick,sweet potato,mustard
Alu posto|v|B|potato,posto|aloo posto,~posto
Jhinge posto|v|B|ridge gourd,posto
Alur dom|v|B|potato,tomato,ginger|aloo dum,alu dom
Alur torkari|v|B|potato,tomato|alu torkari,aloo sabzi
Alu phulkopir dalna|v|B|potato,cauliflower,tomato,ginger|phulkopir torkari,~fulkopi
Phulkopir roast|v|B|cauliflower,curd,cashews|fulkopir roast
Bandhakopir torkari|v|B|cabbage,potato,green peas|~bandhakopi,~cabbage
Mochar ghonto|v|B|banana flower,potato,coconut|~mocha
Echorer dalna|v|B|raw jackfruit,potato,tomato|~echor
Chhanar dalna|v|B|chhana,potato,tomato,ginger|chanar dalna
Dhokar dalna|v|B|chana dal,potato,ginger|~dhoka
Potoler dorma|v|B|pointed gourd,paneer,raisins
Alu potoler dalna|v|B|potato,pointed gourd,tomato|alu potol
Labra|v|B|pumpkin,cauliflower,brinjal,spinach
Chorchori|v|B|pumpkin,brinjal,potato,mustard|charchari
Lau ghonto|v|B|bottle gourd,moong dal|~lau,~bottle gourd
Kumror chokka|v|B|pumpkin,black chana,potato|~kumro,~pumpkin
Begun pora|v|B|brinjal,onion,mustard oil|baingan bharta
Alu begun|v|B|potato,brinjal,tomato
Palong shaak|v|B|spinach,garlic|~spinach,~palak
Lal shaak|v|B|red spinach,garlic
Pui shaak|v|B|malabar spinach,pumpkin,potato
Soyabean torkari|v|B|soya chunks,potato,tomato|soya chunks,soybean curry
Paneer torkari|v|E|paneer,tomato,potato|paneer curry,~paneer
Mushroom|v|E|mushroom,garlic,onion|mushrooms,mashroom,chhatu
Mushroom matar|v|E|mushroom,green peas,tomato
Palak paneer|v|E|spinach,paneer,garlic
Matar paneer|v|E|green peas,paneer,tomato|motor paneer
Kadai paneer|v|E|paneer,capsicum,onion,tomato
Paneer bhurji|v|E|paneer,onion,tomato
Malai kofta|v|E|paneer,potato,cream,cashews
Mixed veg|v|E|carrot,beans,green peas,cauliflower|mix veg,mixed vegetables
Stir-fried veggies|v|E|broccoli,capsicum,carrot,garlic|sauteed vegetables,stir fry
Vegetable stew|v|KL|coconut milk,potato,carrot,beans
Avial|v|KL|raw banana,drumstick,carrot,coconut,curd
Paneer butter masala|v|P|paneer,tomato,butter,cream|paneer makhani
Aloo gobi|v|P|potato,cauliflower,ginger
Sarson saag|v|P|mustard greens,spinach,ghee
Bharwa baingan|v|RJ|brinjal,peanuts,besan
Gatte ki sabzi|v|RJ|besan,curd
Ker sangri|v|RJ|ker sangri
Bhindi|v|U|okra,onion|dharosh,~okra
Aloo sabzi|v|U|potato,tomato
Chokha|v|BR|brinjal,potato,tomato
Pithla|v|M|besan,onion,garlic
Khar|v|A|raw papaya,mustard oil
Undhiyu|v|G|purple yam,brinjal,beans,coconut
Gujarati shaak|v|G|okra,potato|shaak
Poriyal|v|T|beans,coconut,curry leaves
Haak|v|KS|spinach,mustard oil
# fish
Lau chingri|n|B|bottle gourd,prawns|lau chingdi
Macher jhol|n|B|rohu,potato,tomato,ginger|machher jhol,fish curry,~maach,~mach
Rui kalia|n|B|rohu,onion,curd,tomato|~kalia
Doi maach|n|B|rohu,curd,onion,ginger|doi mach
Katla jhal|n|B|katla,mustard,green chilli|macher jhal
Shorshe ilish|n|B|hilsa,mustard,green chilli|sorshe ilish,~ilish
Ilish bhapa|n|B|hilsa,mustard,coconut|bhapa ilish
Ilisher jhol|n|B|hilsa,brinjal,green chilli
Pabda jhal|n|B|pabda,mustard,green chilli|pabda
Parshe jhal|n|B|parshe,mustard,green chilli|parshe
Tangra jhal|n|B|tangra,brinjal,mustard|tangra
Tel koi|n|B|koi,mustard oil,green chilli|~koi
Bhetki paturi|n|B|bhetki,mustard,coconut,banana leaf|~paturi
Chingri malaikari|n|B|prawns,coconut milk,onion|malai curry,~chingri
Chingri bhapa|n|B|prawns,mustard,coconut|bhapa chingri
Potol chingri|n|B|pointed gourd,prawns,potato
Kochur loti chingri|n|B|taro stems,prawns,coconut|~loti
Mourola chorchori|n|B|mourola,potato,brinjal|mourola
Crab curry|n|B|crab,onion,coconut|kankra
Prawn masala|n|E|prawns,onion,tomato
Grilled fish|n|E|bhetki,lemon,garlic
Tuna|n|E|tuna|tuna salad
Masor tenga|n|A|rohu,tomato,lemon
Meen moilee|n|KL|bhetki,coconut milk,curry leaves|fish molee
Goan fish curry|n|GA|bhetki,coconut,tamarind
# meat
Murgir jhol|n|B|chicken,potato,onion,ginger|chicken curry,chicken jhol,~murgi,~chicken
Kosha murgi|n|B|chicken,onion,curd,garlic|chicken kosha
Mangshor jhol|n|B|mutton,potato,onion,ginger|mutton curry,~mangsho,~mutton
Kosha mangsho|n|B|mutton,onion,curd,garlic|kasha mangsho,mutton kosha
Doi murgi|n|B|chicken,curd,ginger|doi chicken
Chicken rezala|n|B|chicken,curd,cashews,posto
Chicken chaap|n|B|chicken,curd,posto,kewra
Chicken bharta|n|B|chicken,eggs,cream,tomato
Chicken stew|n|B|chicken,carrot,raw papaya,potato
Dimer dalna|e|B|eggs,potato,onion,tomato|egg curry,dimer jhol,~dim,dimer curry
Dim kosha|e|B|eggs,onion,tomato|egg kosha
Dim seddho|e|E|eggs|boiled egg,boiled eggs,dim sheddho,~egg
Dim bhaja|e|E|eggs|fried egg,poached egg,dim poach
Omelette|e|E|eggs,onion,green chilli|omlet,omlate,mamlet,masala omelette,dimer omelette
Scrambled eggs|e|E|eggs,butter,milk
Egg curry|e|E|eggs,onion,tomato
Anda bhurji|e|E|eggs,onion,tomato|egg bhurji,dim bhurji
Roast chicken|n|E|chicken,curd,lemon
Grilled chicken|n|E|chicken,lemon,garlic
Chilli chicken|n|E|chicken,capsicum,garlic|chili chicken
Chicken kebab|n|E|chicken,curd,ginger|~kebab,kabab
Keema|n|E|mutton,green peas,onion|qeema
Chicken korma|n|E|chicken,curd,cashews
Butter chicken|n|P|chicken,tomato,butter,cream
Tandoori chicken|n|P|chicken,curd,lemon
Chettinad chicken|n|T|chicken,black pepper,curry leaves
Kerala chicken curry|n|KL|chicken,coconut milk,curry leaves
Xacuti|n|GA|chicken,coconut
Laal maas|n|RJ|mutton,red chilli,curd
Nihari|n|U|mutton,ginger,fennel
Rogan josh|n|KS|mutton,curd,fennel
# fry
Alu bhaja|v|B|potato|aloo bhaja,potato fry
Jhuri alu bhaja|v|B|potato,peanuts|jhurjhure alu bhaja
Alu seddho|v|B|potato,mustard oil,green chilli|alu makha,aloo sheddho,mashed potato,alu bhate
Begun bhaja|v|B|brinjal|fried brinjal
Beguni|v|B|brinjal,besan
Potol bhaja|v|B|pointed gourd
Uchche bhaja|v|B|bitter gourd|korola bhaja,ucche bhaja
Kumro bhaja|v|B|pumpkin
Dharosh bhaja|v|B|okra|bhindi fry
Phulkopi bhaja|v|B|cauliflower|fulkopi bhaja
Peyaji|v|B|onion,besan|piyaji,onion pakora
Posto bora|v|B|posto,onion
Daler bora|v|B|masoor dal,onion|dal bora
Kumro phuler bora|v|B|pumpkin flowers,besan
Bori bhaja|v|B|bori|bori
Mochar chop|v|B|banana flower,potato,peanuts
Vegetable chop|v|B|beetroot,carrot,potato,peanuts,bread
Maach bhaja|n|B|rohu,mustard oil|mach bhaja,fried fish,rui bhaja
Ilish bhaja|n|B|hilsa,mustard oil|fried ilish
Chingri bhaja|n|B|prawns,garlic|fried prawns
Fish fry|n|B|bhetki,bread,eggs,lemon|fish cutlet
Pakora|v|E|besan,onion,potato|pakoda
Chicken pakora|n|E|chicken,besan
Papad|v|E|papad|papor,papadum
Pitika|v|A|potato,mustard oil
Badi|v|O|badi
# side
Tomato chutney|v|B|tomato,khejur,jaggery|~chutney,chaatni
Aamer chutney|v|B|raw mango,jaggery|mango chutney,aam chutney
Pineapple chutney|v|B|pineapple,raisins|anarosher chutney
Khejur amshottor chutney|v|B|khejur,amshotto
Kasundi|v|B|kasundi
Lebu and lonka|v|B|lemon,green chilli|~lemon,gondhoraj lebu,lebu lonka
Salad|v|E|cucumber,onion,tomato,lemon|green salad,kachumber
Raita|v|E|curd,cucumber|boondi raita
Curd|v|E|curd|tok doi,~doi,dahi,yogurt,yoghurt
Achar|v|E|pickle|pickle,aachar
Green chutney|v|E|coriander,mint,green chilli|dhonepata chutney
Tamarind chutney|v|E|tamarind,jaggery
Slaw|v|E|cabbage,carrot,mayonnaise|coleslaw
Hummus|v|E|hummus
Cucumber|v|E|cucumber|shosha
Ghee|v|E|ghee
Butter|v|E|butter|makhon
Coconut chutney|v|T|coconut,curry leaves
Allam chutney|v|AP|ginger,tamarind|ginger chutney
# breakfast
Chirer polao|v|B|chire,peanuts,green peas,carrot,onion
Doi chire|v|B|chire,curd,nolen gur,banana
Sujir mohonbhog|v|B|sooji,milk,ghee,raisins|~suji
Dim toast|e|B|bread,eggs,onion,green chilli|egg toast
Toast|v|E|bread,butter|buttered toast,bread butter
Cheese toast|v|E|bread,cheese
Jam toast|v|E|bread,jam
Peanut butter toast|v|E|bread,peanut butter
Avocado toast|v|E|bread,avocado,chilli flakes
French toast|e|E|bread,eggs,milk,honey
Cornflakes|v|E|cornflakes,milk|cereal
Muesli|v|E|muesli,milk|granola
Oats|v|E|oats,milk|porridge
Overnight oats|v|E|oats,milk,berries,honey
Oats upma|v|E|oats,carrot,beans,curry leaves
Smoothie bowl|v|E|banana,berries,curd,granola
Banana pancakes|e|E|banana,oats,eggs,honey|pancakes
Besan chilla|v|E|besan,onion,tomato,coriander|cheela
Poha|v|M|poha,onion,peanuts,curry leaves,lemon
Sabudana khichdi|v|M|sabudana,peanuts,potato,green chilli,lemon
Dhokla|v|G|besan,curd,green chilli
Idli|v|T|idli rice,urad dal
Dosa|v|T|idli rice,urad dal|plain dosa
Masala dosa|v|K|idli rice,urad dal,potato,onion
Medu vada|v|T|urad dal,curry leaves|~vada
Rava upma|v|T|sooji,onion,curry leaves,cashews|upma,~suji
Ven pongal|v|T|rice,moong dal,black pepper,ghee,cashews
Appam|v|KL|idli rice,coconut milk
Puttu|v|KL|rice flour,coconut
Pesarattu|v|AP|green moong,ginger,onion
# snack
Muri|v|B|muri|puffed rice
Chanachur|v|B|chanachur|bhujia
Jhalmuri|v|B|muri,peanuts,cucumber,onion,mustard oil
Phuchka|v|B|phuchka shells,potato,tamarind,black chana|pani puri,golgappa
Ghugni|v|B|yellow peas,coconut,onion,tamarind
Singara|v|B|maida,cauliflower,potato,peanuts
Egg roll|e|B|maida,eggs,onion,cucumber
Kathi roll|n|B|maida,chicken,onion,lemon|chicken roll
Nimki|v|B|maida,oil
Samosa|v|E|maida,potato,green peas
Vegetable momo|v|H|maida,cabbage,carrot,ginger|veg momo
Chicken momo|n|H|maida,chicken,onion,ginger|~momo
Bread pakora|v|E|bread,besan,potato
Roasted makhana|v|E|makhana,ghee|fox nuts
Roasted peanuts|v|E|peanuts|badam,~peanuts
Boiled chana|v|E|black chana,onion,lemon,coriander|chola,~sprouts
Sweet potato chaat|v|E|sweet potato,lemon,pomegranate
Biscuits|v|E|biscuits|biscuit
Popcorn|v|E|popcorn
Chips|v|E|chips
Corn|v|E|corn,butter,lemon|bhutta,sweet corn
Pav bhaji|v|M|pav,potato,tomato,green peas,butter
Misal pav|v|M|matki,pav,sev,onion
Vada pav|v|M|potato,besan,pav,garlic
Bhel puri|v|M|muri,sev,onion,tamarind,potato
Khandvi|v|G|besan,curd,coconut
# quick
Maggi|v|E|maggi,onion,green chilli|~noodles
Maggi with cheese|v|E|maggi,cheese,onion,green chilli
Egg Maggi|e|E|maggi,eggs,onion,green chilli
Sandwich|v|E|bread,cucumber,tomato,cheese|veg sandwich
Chicken sandwich|n|E|bread,chicken,mayonnaise
Grilled cheese|v|E|bread,cheese,butter
Red sauce pasta|v|E|pasta,tomato,garlic,cheese|~pasta
White sauce pasta|v|E|pasta,milk,cheese,mushroom|~pasta
Pesto pasta|v|E|pasta,pesto,cheese,lemon
Creamy mushroom pasta|v|E|pasta,mushroom,cream,garlic
Ramen|v|E|noodles,spinach,garlic
Veg hakka noodles|v|E|noodles,cabbage,carrot,capsicum|chowmein,~chow mein
Egg chowmein|e|E|noodles,eggs,cabbage,carrot|~chow mein
Chicken chowmein|n|E|noodles,chicken,cabbage,carrot|~chow mein
Pizza|v|E|pizza
Tawa pizza|v|E|pizza base,cheese,tomato,capsicum,corn
Veg burger|v|E|burger buns,potato,cheese,tomato|~burger
Chicken burger|n|E|burger buns,chicken,cheese|~burger
Chicken shawarma wrap|n|E|pita,chicken,curd,garlic,cucumber|shawarma
Paneer tikka wrap|v|E|atta,paneer,curd,onion,capsicum|paneer roll
Burrito bowl|v|E|rice,rajma,corn,tomato,curd
Thai green curry|v|E|coconut milk,green curry paste,broccoli,mushroom
Tomato soup|v|E|tomato,butter,garlic|~soup
Vegetable soup|v|E|carrot,cabbage,beans,corn|~soup,sweet corn soup
Chicken soup|n|E|chicken,carrot,garlic|~soup
Thukpa|n|H|noodles,chicken,carrot,cabbage,garlic
Peri peri fries|v|E|potato,peri peri masala
French fries|v|E|potato|fries
Loaded nachos|v|E|nachos,cheese,tomato,onion,corn
Chicken nuggets|n|E|chicken nuggets|nuggets
# sweet
Rosogolla|v|B|rosogolla|rasgulla,roshogolla
Sandesh|v|B|sandesh|shondesh
Mishti doi|v|B|mishti doi|sweet curd
Payesh|v|B|gobindobhog rice,milk,nolen gur,cashews|kheer
Patishapta|v|B|maida,milk,coconut,nolen gur|pithe
Pantua|v|B|pantua|ledikeni
Jilipi|v|B|jilipi|jalebi
Nolen gur|v|B|nolen gur|jaggery,gur
Gulab jamun|v|E|gulab jamun
Rasmalai|v|E|rasmalai
Halwa|v|E|sooji,ghee,cashews
Churma|v|RJ|atta,ghee,jaggery
Ice cream|v|E|ice cream
Brownie|e|E|brownie
Cake|e|E|cake
Cookies|v|E|cookies|cookie
Chocolate|v|E|chocolate
Banana bread|e|E|banana,maida,eggs
Banana|v|E|banana|kola
Apple|v|E|apple|aapel
Mango|v|E|mango|aam
Orange|v|E|orange|komola,komla lebu
Guava|v|E|guava|peyara
Papaya|v|E|papaya|pepe
Grapes|v|E|grapes|angur
Pomegranate|v|E|pomegranate|bedana
Watermelon|v|E|watermelon|tormuj
Fruit bowl|v|E|banana,apple,papaya|~fruits,~fruit,fruit salad
Fruit and curd bowl|v|E|banana,apple,curd,honey
Nuts|v|E|mixed nuts|almonds,dry fruits,kaju
# drink
Cha|v|E|tea leaves,milk|tea,chai,dudh cha,milk tea
Lebu cha|v|B|lemon,tea leaves|lemon tea
Lal cha|v|B|tea leaves|black tea,liquor cha
Green tea|v|E|green tea
Coffee|v|E|coffee,milk
Black coffee|v|E|coffee
Cold coffee|v|E|coffee,milk
Iced matcha|v|E|matcha,milk|matcha
Milk|v|E|milk|dudh
Haldi milk|v|E|milk,haldi|turmeric milk
Hot chocolate|v|E|milk,cocoa
Ghol|v|B|curd|buttermilk,chaas
Lassi|v|P|curd
Lebur shorbot|v|B|lemon|nimbu pani,lemonade,lebur jol
Aam pora shorbot|v|B|raw mango|aam panna
Daab|v|B|daab|coconut water,daber jol
Sattu sharbat|v|BR|sattu,lemon|chhatur shorbot,~sattu
Orange juice|v|E|orange|~juice
Smoothie|v|E|banana,berries,milk
Protein shake|v|E|protein powder,milk,banana
"""
let FOODS: [Food] = { var at = FoodKind.rice; return RAW.trim.parts("\n").compactMap { l in if l.hasPrefix("#") { at = FoodKind(rawValue: l.from(2))!; return nil }; let p = l.parts("|"), aka = (p.at(4) ?? "").parts(",").filter { !$0.isEmpty }; return Food(id: slugId(p[0]), name: p[0], kind: at, diet: p[1] == "n" ? .nonveg : p[1] == "e" ? .egg : .veg, region: REGION[p[2]] ?? p[2], items: (p.at(3) ?? "").parts(",").filter { !$0.isEmpty }, aka: aka.filter { !$0.hasPrefix("~") }, loose: aka.filter { $0.hasPrefix("~") }.map { $0.from(1) }) } }()
func slugId(_ s: String) -> String { rx("[^a-z]+").sub(s.low, "-") }
