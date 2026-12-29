import Foundation
struct Dish { let id: String, name: String, slots: [Slot], diet: Diet, region: String, parts: [String], items: [String] }
/// The things you cook at 23.
let QUICK = "Quick and café"
/// name | meals it suits | region | the things on the plate, by their name in Foods
private let RAW = """
Luchi and alur dom|b|Bengal|Luchi,Alur dom
Radhaballabhi and cholar dal|b|Bengal|Radhaballabhi,Cholar dal
Koraishutir kochuri|b|Bengal|Koraishutir kochuri
Chirer polao|b|Bengal|Chirer polao
Muri, chanachur and kola|bc|Bengal|Muri,Chanachur,Banana
Sujir mohonbhog|b|Bengal|Sujir mohonbhog
Doi chire with nolen gur|b|Bengal|Doi chire
Moglai porota|cd|Bengal|Moglai porota
Dim toast and cha|b|Bengal|Dim toast,Cha
Bhat, musur dal, alu bhaja|ld|Bengal|Bhat,Musur dal,Alu bhaja
Bhat, bhaja muger dal, beguni|ld|Bengal|Bhat,Bhaja muger dal,Beguni
Shukto with bhat|l|Bengal|Shukto,Bhat
Alu posto, biulir dal and bhat|l|Bengal|Alu posto,Biulir dal,Bhat
Jhinge posto and bhat|l|Bengal|Jhinge posto,Bhat
Potoler dorma and bhat|l|Bengal|Potoler dorma,Bhat
Mochar ghonto and bhat|l|Bengal|Mochar ghonto,Bhat
Echorer dalna and bhat|ld|Bengal|Echorer dalna,Bhat
Chhanar dalna and bhat|ld|Bengal|Chhanar dalna,Bhat
Dhokar dalna and ruti|ld|Bengal|Dhokar dalna,Ruti
Bandhakopir torkari and ruti|d|Bengal|Bandhakopir torkari,Ruti
Phulkopir roast and polao|ld|Bengal|Phulkopir roast,Polao
Labra and khichuri|l|Bengal|Labra,Khichuri
Bhoger khichuri and beguni|ld|Bengal|Bhoger khichuri,Beguni
Lau chingri and bhat|l|Bengal|Lau chingri,Bhat
Macher jhol and bhat|ld|Bengal|Macher jhol,Bhat
Rui kalia and bhat|l|Bengal|Rui kalia,Bhat
Shorshe ilish and bhat|l|Bengal|Shorshe ilish,Bhat
Doi maach and bhat|ld|Bengal|Doi maach,Bhat
Pabda jhal and bhat|l|Bengal|Pabda jhal,Bhat
Bhetki paturi and bhat|l|Bengal|Bhetki paturi,Bhat
Chingri malaikari and bhat|l|Bengal|Chingri malaikari,Bhat
Chingri bhapa and bhat|l|Bengal|Chingri bhapa,Bhat
Dimer dalna and bhat|ld|Bengal|Dimer dalna,Bhat
Kosha mangsho and luchi|ld|Bengal|Kosha mangsho,Luchi
Robibarer mangshor jhol and bhat|l|Bengal|Mangshor jhol,Bhat
Murgir jhol and bhat|ld|Bengal|Murgir jhol,Bhat
Kolkata biryani with alu|ld|Bengal|Kolkata mutton biryani
Kolkata chicken biryani|ld|Bengal|Kolkata chicken biryani
Fish fry and salad|cd|Bengal|Fish fry,Salad
Ruti, begun bhaja and dal|d|Bengal|Ruti,Begun bhaja,Dal
Ruti and alur torkari|d|Bengal|Ruti,Alur torkari
Ghugni|c|Bengal|Ghugni
Beguni and muri|c|Bengal|Beguni,Muri
Peyaji and cha|c|Bengal|Peyaji,Cha
Singara and cha|c|Bengal|Singara,Cha
Jhalmuri|c|Bengal|Jhalmuri
Phuchka|c|Bengal|Phuchka
Vegetable chop|c|Bengal|Vegetable chop
Egg roll|c|Bengal|Egg roll
Kathi roll|cd|Bengal|Kathi roll
Biscuit and lebu cha|c|Bengal|Biscuits,Lebu cha
Patishapta|c|Bengal|Patishapta
Payesh|c|Bengal|Payesh
Poha|b|Maharashtra|Poha
Sabudana khichdi|bcld|Maharashtra|Sabudana khichdi
Thalipeeth and curd|b|Maharashtra|Thalipeeth,Curd
Misal pav|bc|Maharashtra|Misal pav
Vada pav|c|Maharashtra|Vada pav
Varan bhaat with ghee|ld|Maharashtra|Varan,Bhat,Ghee
Pithla bhakri|d|Maharashtra|Pithla,Bhakri
Aloo paratha and curd|b|Punjab|Aloo paratha,Curd
Gobi paratha and curd|b|Punjab|Gobi paratha,Curd
Chole and kulche|bl|Punjab|Chole,Kulcha
Rajma chawal|ld|Punjab|Rajma,Bhat
Kadhi pakora and chawal|l|Punjab|Kadhi pakora,Bhat
Sarson saag and makki roti|ld|Punjab|Sarson saag,Makki roti
Dal makhani and naan|d|Punjab|Dal makhani,Naan
Paneer butter masala and roti|ld|Punjab|Paneer butter masala,Ruti
Butter chicken and roti|d|Punjab|Butter chicken,Ruti
Aloo gobi and roti|ld|Punjab|Aloo gobi,Ruti
Bharwa baingan and roti|d|Rajasthan|Bharwa baingan,Ruti
Dal baati churma|l|Rajasthan|Panchmel dal,Baati,Churma
Gatte ki sabzi and roti|ld|Rajasthan|Gatte ki sabzi,Ruti
Ker sangri and bajra roti|l|Rajasthan|Ker sangri,Bajra roti
Laal maas and bajra roti|d|Rajasthan|Laal maas,Bajra roti
Bedmi puri and aloo|b|Uttar Pradesh|Bedmi puri,Aloo sabzi
Tehri|ld|Uttar Pradesh|Tehri
Lucknowi biryani|ld|Uttar Pradesh|Lucknowi biryani
Nihari and naan|d|Uttar Pradesh|Nihari,Naan
Arhar dal, bhindi and roti|ld|Uttar Pradesh|Arhar dal,Bhindi,Ruti
Lauki chana dal and roti|d|Uttar Pradesh|Lauki chana dal,Ruti
Litti chokha|ld|Bihar|Litti,Chokha
Sattu sharbat and banana|b|Bihar|Sattu sharbat,Banana
Thukpa|d|Hills|Thukpa
Vegetable momo and soup|cd|Hills|Vegetable momo,Vegetable soup
Chicken momo|cd|Hills|Chicken momo
Khar, bhaat and pitika|l|Assam|Khar,Bhat,Pitika
Masor tenga and bhaat|l|Assam|Masor tenga,Bhat
Dalma and bhaat|ld|Odisha|Dalma,Bhat
Pakhala bhaat and badi|l|Odisha|Pakhala bhaat,Badi
Idli, sambar and chutney|bd|Tamil Nadu|Idli,Sambar,Coconut chutney
Masala dosa|bd|Karnataka|Masala dosa,Sambar,Coconut chutney
Rava upma|b|Tamil Nadu|Rava upma
Ven pongal|b|Tamil Nadu|Ven pongal
Curd rice and pickle|ld|Tamil Nadu|Curd rice,Achar
Lemon rice and papad|l|Tamil Nadu|Lemon rice,Papad
Sambar sadam and poriyal|l|Tamil Nadu|Sambar sadam,Poriyal
Chettinad chicken and rice|ld|Tamil Nadu|Chettinad chicken,Bhat
Bisi bele bath|ld|Karnataka|Bisi bele bath
Akki roti and chutney|b|Karnataka|Akki roti,Coconut chutney
Ragi mudde and saaru|l|Karnataka|Ragi mudde,Saaru
Appam and vegetable stew|bd|Kerala|Appam,Vegetable stew
Puttu and kadala curry|b|Kerala|Puttu,Kadala curry
Avial and rice|l|Kerala|Avial,Bhat
Meen moilee and rice|ld|Kerala|Meen moilee,Bhat
Kerala chicken curry and appam|d|Kerala|Kerala chicken curry,Appam
Pesarattu and allam chutney|b|Andhra|Pesarattu,Allam chutney
Gongura pappu and rice|l|Andhra|Gongura pappu,Bhat
Hyderabadi biryani|ld|Telangana|Hyderabadi biryani
Tamarind pulihora|l|Andhra|Tamarind rice
Dhokla and chutney|bc|Gujarat|Dhokla,Green chutney
Methi thepla and curd|bc|Gujarat|Methi thepla,Curd
Undhiyu and puri|l|Gujarat|Undhiyu,Puri
Gujarati dal, bhaat, shaak|ld|Gujarat|Gujarati dal,Bhat,Gujarati shaak
Khandvi|c|Gujarat|Khandvi
Goan fish curry and rice|l|Goa|Goan fish curry,Bhat
Xacuti and poi|d|Goa|Xacuti,Poi
Rogan josh and rice|ld|Kashmir|Rogan josh,Bhat
Rajma, haak and rice|l|Kashmir|Rajma,Haak,Bhat
Vegetable khichdi and papad|d|Everywhere|Vegetable khichdi,Papad
Dal, jeera rice and salad|ld|Everywhere|Dal,Jeera rice,Salad
Palak paneer and roti|ld|Everywhere|Palak paneer,Ruti
Matar paneer and roti|ld|Everywhere|Matar paneer,Ruti
Egg curry and rice|ld|Everywhere|Egg curry,Bhat
Anda bhurji and pav|bd|Everywhere|Anda bhurji,Pav
Masala omelette and toast|b|Everywhere|Omelette,Toast
Besan chilla|bd|Everywhere|Besan chilla
Oats upma|b|Everywhere|Oats upma
Vegetable pulao and raita|ld|Everywhere|Vegetable pulao,Raita
Mushroom matar and roti|d|Everywhere|Mushroom matar,Ruti
Roast chicken and salad|d|Everywhere|Roast chicken,Salad
Tomato soup and toast|d|Everywhere|Tomato soup,Toast
Fruit and curd bowl|bc|Everywhere|Fruit and curd bowl
Roasted makhana and cha|c|Everywhere|Roasted makhana,Cha
Sweet potato chaat|c|Everywhere|Sweet potato chaat
Maggi with cheese|cd|Quick and café|Maggi with cheese
Egg Maggi|cd|Quick and café|Egg Maggi
Overnight oats and berries|b|Quick and café|Overnight oats
Avocado toast and eggs|b|Quick and café|Avocado toast,Dim bhaja
Banana pancakes|b|Quick and café|Banana pancakes
Peanut butter toast and banana|b|Quick and café|Peanut butter toast,Banana
Smoothie bowl|b|Quick and café|Smoothie bowl
French toast|b|Quick and café|French toast
Cold coffee and grilled cheese|bc|Quick and café|Cold coffee,Grilled cheese
Peri peri fries|c|Quick and café|Peri peri fries
Loaded nachos|c|Quick and café|Loaded nachos
Iced matcha and a cookie|c|Quick and café|Iced matcha,Cookies
Hummus, pita and cucumber|cl|Quick and café|Hummus,Pita,Cucumber
Red sauce pasta|ld|Quick and café|Red sauce pasta
Pesto pasta|ld|Quick and café|Pesto pasta
Creamy mushroom pasta|d|Quick and café|Creamy mushroom pasta
Ramen with a soft egg|d|Quick and café|Ramen,Dim seddho
Veg hakka noodles|ld|Quick and café|Veg hakka noodles
Chilli chicken and noodles|d|Quick and café|Chilli chicken,Veg hakka noodles
Kimchi fried rice|ld|Quick and café|Kimchi fried rice
Chicken burger and slaw|ld|Quick and café|Chicken burger,Slaw
Chicken shawarma wrap|ld|Quick and café|Chicken shawarma wrap
Paneer tikka wrap|ld|Quick and café|Paneer tikka wrap
Burrito bowl|ld|Quick and café|Burrito bowl
Tawa pizza|d|Quick and café|Tawa pizza
Thai green curry and rice|ld|Quick and café|Thai green curry,Bhat
Boiled chana and lemon|c|Everywhere|Boiled chana
Samosa and chutney|c|Everywhere|Samosa,Tamarind chutney
Bread pakora|c|Everywhere|Bread pakora
Roasted peanuts and cha|c|Everywhere|Roasted peanuts,Cha
Bhel puri|c|Maharashtra|Bhel puri
Banana bread and coffee|c|Everywhere|Banana bread,Coffee
"""
/// Ready-made plates. What each one needs, and whether it's veg, comes from the things on it.
let DISHES: [Dish] = { let by = Dictionary(FOODS.map { ($0.name, $0) }, uniquingKeysWith: { a, _ in a }), S: [Character: Slot] = ["b": .breakfast, "l": .lunch, "c": .chai, "d": .dinner]; return RAW.trim.parts("\n").map { l in let p = l.parts("|"), ps = p[3].parts(","), fs = ps.map { by[$0]! }; return Dish(id: slugId(p[0]), name: p[0], slots: p[1].map { S[$0]! }, diet: fs.contains { $0.diet == .nonveg } ? .nonveg : fs.contains { $0.diet == .egg } ? .egg : .veg, region: p[2], parts: ps, items: fs.flatMap(\.items).unique) } }()
func allowed(_ d: Diet, _ who: Diet) -> Bool { who == .nonveg || d == .veg || (who == .egg && d == .egg) }
let STALLS: [(name: String, icon: String, items: [String])] = [
  ("Sabzi and fruit", "sprout", "potato,onion,tomato,ginger,garlic,green chilli,coriander,cauliflower,cabbage,brinjal,spinach,pumpkin,bottle gourd,ridge gourd,pointed gourd,okra,carrot,beans,green peas,capsicum,drumstick,raw banana,banana flower,bitter gourd,curry leaves,coconut,lemon,cucumber,beetroot,mushroom,mint,methi leaves,mustard greens,gongura leaves,sweet potato,purple yam,raw papaya,raw jackfruit,banana,apple,pomegranate,banana leaf,avocado,berries,corn,broccoli,raw mango,red spinach,malabar spinach,pumpkin flowers,taro stems,pineapple,mango,orange,guava,papaya,grapes,watermelon,daab".parts(",")),
  ("Fish, meat and eggs", "utensils", "rohu,hilsa,prawns,pabda,bhetki,chicken,mutton,eggs,katla,parshe,tangra,koi,mourola,crab,tuna,fish head,chicken nuggets".parts(",")),
  ("Milk and dairy", "droplet", "milk,curd,paneer,chhana,ghee,butter,cream,cheese,mishti doi,ice cream".parts(",")),
  ("Dal, rice and masala", "basket", []),
]
private let STALL_OF: [String: String] = Dictionary(STALLS.flatMap { s in s.items.map { ($0, s.name) } }, uniquingKeysWith: { a, _ in a })
func stallOf(_ item: String) -> String { STALL_OF[item.low] ?? STALLS[3].name }
