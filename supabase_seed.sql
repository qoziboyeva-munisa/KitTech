-- KidTech: Full Quiz and Exercise Seed
-- Run in: Supabase > SQL Editor > New query > Run


-- Step 1: Create tables

CREATE TABLE IF NOT EXISTS quiz_questions (
  id           BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  lesson_title TEXT   NOT NULL,
  question     TEXT   NOT NULL,
  type         TEXT   NOT NULL CHECK (type IN ('singleChoice', 'multipleChoice')),
  options      JSONB  NOT NULL,
  answer       JSONB  NOT NULL
);

CREATE TABLE IF NOT EXISTS exercises (
  id           BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  lesson_title TEXT   NOT NULL,
  type         TEXT   NOT NULL CHECK (type IN ('ordering', 'matching')),
  title        TEXT   NOT NULL,
  data         JSONB  NOT NULL
);


-- Step 2: Clear old data

TRUNCATE quiz_questions RESTART IDENTITY;
TRUNCATE exercises      RESTART IDENTITY;


-- Step 3: Quiz questions (5 per lesson)

INSERT INTO quiz_questions (lesson_title, question, type, options, answer) VALUES

-- Archa yasash
('Archa yasash', 'Archa qanday shaklga ega?',
 'singleChoice', '["Doira", "Kvadrat", "Uchburchak", "Oval"]', '2'),
('Archa yasash', 'Archa odatda qanday rangda bo''ladi?',
 'singleChoice', '["Sariq", "Qizil", "Yashil", "Ko''k"]', '2'),
('Archa yasash', 'Archa yasash uchun qaysi materiallar kerak?',
 'multipleChoice', '["Yashil qog''oz", "Qaychi", "Kleyka", "Kitob"]', '[0, 1, 2]'),
('Archa yasash', 'Archa yasashda birinchi nima qilinadi?',
 'singleChoice', '["Boyaladi", "Qog''oz kesiladi", "Suv qo''shiladi", "Yoqiladi"]', '1'),
('Archa yasash', 'Archaning tepasiga nima qo''yiladi?',
 'singleChoice', '["Doira", "Yulduz", "Kvadrat", "Uchburchak"]', '1'),

-- Qushcha
('Qushcha', 'Qushning tanasida nima bor?',
 'singleChoice', '["Suzgichlar", "Qanotlar", "Tikanlar", "Qobiq"]', '1'),
('Qushcha', 'Qush qaerda yashaydi?',
 'singleChoice', '["Suvda", "Yerda", "In yoki daraxtda", "Muzda"]', '2'),
('Qushcha', 'Qushcha yasashda qaysi ranglar ishlatiladi?',
 'multipleChoice', '["Sariq", "Ko''k", "Jigarrang", "Suv"]', '[0, 1, 2]'),
('Qushcha', 'Qushning nechta oyog''i bor?',
 'singleChoice', '["2 ta", "4 ta", "6 ta", "8 ta"]', '0'),
('Qushcha', 'Qushcha yasashda eng oxirgi qadam nima?',
 'singleChoice', '["Kesiladi", "Chiziladi", "Boyaladi", "Yopishtirилади"]', '2'),

-- Tipratikan
('Tipratikan', 'Tipratikanning tanasida nima bor?',
 'singleChoice', '["Pullar", "Tikanlar", "Suzgichlar", "Shoxlar"]', '1'),
('Tipratikan', 'Tipratikan qanday rangda bo''ladi?',
 'singleChoice', '["Yashil", "Ko''k", "Jigarrang", "Sariq"]', '2'),
('Tipratikan', 'Tipratikan nima iste''mol qiladi?',
 'singleChoice', '["Baliq", "Daraxt barglari", "Hasharotlar va mevalar", "Qum"]', '2'),
('Tipratikan', 'Tipratikan o''zini qanday himoya qiladi?',
 'singleChoice', '["Qochadi", "Tikanlarini ko''rsatadi", "Uchib ketadi", "Suvga tushadi"]', '1'),
('Tipratikan', 'Tipratikan yasashda qaysi materiallar kerak?',
 'multipleChoice', '["Jigarrang qog''oz", "Qaychi", "Kleyka", "Shisha"]', '[0, 1, 2]'),

-- Uy
('Uy', 'Uyning tomi qanday shaklga ega?',
 'singleChoice', '["Doira", "Kvadrat", "Uchburchak", "Oval"]', '2'),
('Uy', 'Uyning asosiy qismlari qaysilar?',
 'multipleChoice', '["Devor", "Tom", "Eshik", "Qanotlar"]', '[0, 1, 2]'),
('Uy', 'Qog''ozdan uy yasashda birinchi nima qilinadi?',
 'singleChoice', '["Boyaladi", "Qog''oz kesiladi", "Suv qo''shiladi", "O''chiriladi"]', '1'),
('Uy', 'Uy devorlarini ifodalovchi shakl qaysi?',
 'singleChoice', '["Doira", "Uchburchak", "Kvadrat", "Oval"]', '2'),
('Uy', 'Uyning qaysi qismlari yasaladi?',
 'multipleChoice', '["Tom", "Eshik", "Deraza", "Qanotlar"]', '[0, 1, 2]'),

-- Afsonaviy Qahramonlar
('Afsonaviy Qahramonlar', 'Afsonaviy qahramonlar qanday xususiyatga ega?',
 'singleChoice', '["Qo''rqoq", "Kuchsiz", "Jasur va kuchli", "Yolg''onchi"]', '2'),
('Afsonaviy Qahramonlar', 'Qahramonning himoya vositalari qaysilar?',
 'multipleChoice', '["Qalqon", "Dubulg''a", "Qilich", "Non"]', '[0, 1, 2]'),
('Afsonaviy Qahramonlar', 'Qahramon yasash uchun qaysi material kerak?',
 'singleChoice', '["Tosh", "Rangli qog''oz va karton", "Metall", "Shisha"]', '1'),
('Afsonaviy Qahramonlar', 'Qahramonning bosh kiyimi nima deyiladi?',
 'singleChoice', '["Shlyapa", "Dubulg''a", "Toj", "Ro''mol"]', '1'),
('Afsonaviy Qahramonlar', 'Qahramonni chizishda qaysi qismlar tasvirlanadi?',
 'multipleChoice', '["Bosh", "Tana", "Qurol-yarog''", "Suv"]', '[0, 1, 2]'),

-- Doiralardan Jonivorlar Yasash
('Doiralardan Jonivorlar Yasash', 'Bu darsda asosiy qaysi shakl ishlatiladi?',
 'singleChoice', '["Kvadrat", "Uchburchak", "Doira", "Yulduz"]', '2'),
('Doiralardan Jonivorlar Yasash', 'Doiradan qaysi jonvorni yasash mumkin?',
 'singleChoice', '["Faqat mushuk", "Faqat it", "Faqat baliq", "Har qanday jonvor"]', '3'),
('Doiralardan Jonivorlar Yasash', 'Doiralar bilan ishlashda nimalar kerak?',
 'multipleChoice', '["Rangli qog''oz", "Qaychi", "Kleyka", "Muz"]', '[0, 1, 2]'),
('Doiralardan Jonivorlar Yasash', 'Jonvorning boshi qanday doiradan yasaladi?',
 'singleChoice', '["Katta doira", "Kichik doira", "O''rta doira", "Oval"]', '1'),
('Doiralardan Jonivorlar Yasash', 'Doiradan jonvor yasashda qaysi qadamlar kerak?',
 'multipleChoice', '["Doira kesish", "Joylashtirish", "Yopishqoq qo''llash", "Suv quyish"]', '[0, 1, 2]'),

-- Frog
('Frog', 'Qurbaqa qanday rangda bo''ladi?',
 'singleChoice', '["Qizil", "Sariq", "Yashil", "Ko''k"]', '2'),
('Frog', 'Qurbaqa qaerda yashaydi?',
 'singleChoice', '["Cho''lda", "Suv yonida yoki suvda", "Tog''da", "Muzlikda"]', '1'),
('Frog', 'Qurbaqa yasashda qaysi ranglar asosiy?',
 'multipleChoice', '["Yashil", "Qora", "Binafsha", "Jigarrang"]', '[0, 1]'),
('Frog', 'Qurbaqaning nechta oyog''i bor?',
 'singleChoice', '["2 ta", "4 ta", "6 ta", "8 ta"]', '1'),
('Frog', 'Qurbaqa qanday harakat qiladi?',
 'singleChoice', '["Yuguradi", "Uchadi", "Sakraydi", "Suzadi"]', '2'),

-- Garoyib Sakkizoyoq
('Garoyib Sakkizoyoq', 'Sakkizoyoqning nechta oyog''i bor?',
 'singleChoice', '["4 ta", "6 ta", "8 ta", "10 ta"]', '2'),
('Garoyib Sakkizoyoq', 'Sakkizoyoq qaerda yashaydi?',
 'singleChoice', '["O''rmonda", "Dengizda", "Tog''da", "Sahrada"]', '1'),
('Garoyib Sakkizoyoq', 'Sakkizoyoq yasashda nimalar kerak?',
 'multipleChoice', '["Qog''oz yoki plastilin", "Qaychi", "Kleyka", "Shakar"]', '[0, 1, 2]'),
('Garoyib Sakkizoyoq', 'Sakkizoyoqning tanasi qanday shaklda?',
 'singleChoice', '["Uchburchak", "Kvadrat", "Dumaloq", "Oval"]', '2'),
('Garoyib Sakkizoyoq', 'Sakkizoyoq chizishda qaysi qismlar kerak?',
 'multipleChoice', '["Dumaloq bosh", "8 ta oyoq", "Ko''zlar", "Qanotlar"]', '[0, 1, 2]'),

-- Kuz Mavsumi
('Kuz Mavsumi', 'Kuzda barglar qanday rangga kiradi?',
 'singleChoice', '["Yashil qoladi", "Ko''k bo''ladi", "Sariq, qizil va to''q sariq", "Oq bo''ladi"]', '2'),
('Kuz Mavsumi', 'Kuz mavsumida nima sodir bo''ladi?',
 'multipleChoice', '["Barglar to''kiladi", "Havo soviydi", "Gul ochiladi", "Qushlar uchib ketadi"]', '[0, 1, 3]'),
('Kuz Mavsumi', 'Kuz rasmi uchun qaysi ranglar mos keladi?',
 'singleChoice', '["Ko''k va yashil", "Sariq, qizil va to''q sariq", "Oq va qora", "Binafsha"]', '1'),
('Kuz Mavsumi', 'Kuz mavsumida qaysi narsalar o''zgaradi?',
 'multipleChoice', '["Barg rangi", "Havo harorati", "Qor yog''adi", "Qushlar uchadi"]', '[0, 1, 3]'),
('Kuz Mavsumi', 'Kuz rasmini chizishda fon qanday rangda bo''ladi?',
 'singleChoice', '["Qizil", "Ko''k", "Yashil", "Sariq"]', '1'),

-- Tipratikon
('Tipratikon', 'Tipratikon tanasi qanday shaklda?',
 'singleChoice', '["Uzun va ingichka", "Dumaloq va tikanli", "Uchburchak", "Kvadrat"]', '1'),
('Tipratikon', 'Tipratikon yasash uchun qaysi material ishlatiladi?',
 'singleChoice', '["Plastik", "Rangli qog''oz yoki plastilin", "Tosh", "Mato"]', '1'),
('Tipratikon', 'Tipratikon tasvirida nima ko''rsatiladi?',
 'multipleChoice', '["Tikanlar", "Dumaloq ko''zlar", "Kichik burun", "Qanotlar"]', '[0, 1, 2]'),
('Tipratikon', 'Tipratikon qaysi hayvonlar guruhiga kiradi?',
 'singleChoice', '["Qushlar", "Baliqlar", "Sut emizuvchilar", "Hasharotlar"]', '2'),
('Tipratikon', 'Tipratikon yasashda qaysi qadamlar ketma-ket bajariladi?',
 'multipleChoice', '["Oval chizish", "Tikan qo''shish", "Rang berish", "Suv quyish"]', '[0, 1, 2]'),

-- Toshbaqa
('Toshbaqa', 'Toshbaqaning tanasi nimaga o''ralgan?',
 'singleChoice', '["Jun", "Qobiq", "Tikanlar", "Qanotlar"]', '1'),
('Toshbaqa', 'Toshbaqa qanday harakatlanadi?',
 'singleChoice', '["Juda tez", "Sekin", "Uchib", "Sakrab"]', '1'),
('Toshbaqa', 'Toshbaqa yasash uchun nimalar kerak?',
 'multipleChoice', '["Yashil qog''oz", "Qaychi", "Kleyka", "Shakar"]', '[0, 1, 2]'),
('Toshbaqa', 'Toshbaqaning nechta oyog''i bor?',
 'singleChoice', '["2 ta", "4 ta", "6 ta", "8 ta"]', '1'),
('Toshbaqa', 'Toshbaqa qobig''i nima uchun kerak?',
 'singleChoice', '["Bezak uchun", "Himoya uchun", "Suzish uchun", "Uchish uchun"]', '1'),

-- Tovus
('Tovus', 'Tovus qaysi qismi bilan mashhur?',
 'singleChoice', '["Tumshug''i", "Oyoqlari", "Chiroyli dumi", "Qanotlari"]', '2'),
('Tovus', 'Tovusning dumi qanday rangda bo''ladi?',
 'singleChoice', '["Bir rangli", "Ko''p rangli va chiroyli", "Qora", "Oq"]', '1'),
('Tovus', 'Tovus yasashda qaysi ranglar ishlatiladi?',
 'multipleChoice', '["Ko''k", "Yashil", "Sariq", "Binafsha"]', '[0, 1, 2, 3]'),
('Tovus', 'Tovusning boshidagi bezak nima deyiladi?',
 'singleChoice', '["Shlyapa", "Toj", "Dubulg''a", "Ro''mol"]', '1'),
('Tovus', 'Tovus rasmida qaysi qismlar bo''ladi?',
 'multipleChoice', '["Uzun dum", "Toj", "Ko''p rang", "Suzgichlar"]', '[0, 1, 2]'),

-- Asalari Mushukcha
('Asalari Mushukcha', 'Asalari nima ishlab chiqaradi?',
 'singleChoice', '["Sut", "Asal", "Tuxum", "Yog''"]', '1'),
('Asalari Mushukcha', 'Asalari mushukchaning rangi qanday?',
 'singleChoice', '["Ko''k va qizil", "Sariq va qora chiziqli", "Yashil", "Oq"]', '1'),
('Asalari Mushukcha', 'Asalari mushukcha yasashda nimalar kerak?',
 'multipleChoice', '["Sariq qog''oz", "Qora marker", "Kleyka", "Qizil bo''yoq"]', '[0, 1, 2]'),
('Asalari Mushukcha', 'Asalari mushukchaning qaysi qismlari bor?',
 'multipleChoice', '["Qanotlar", "Mushuk quloqlari", "Chiziqlar", "Suzgichlar"]', '[0, 1, 2]'),
('Asalari Mushukcha', 'Asalari mushukcha qanday jonivor?',
 'singleChoice', '["Haqiqiy jonvor", "Xayoliy aralash obraz", "Dengiz hayvoni", "O''rmon hayvoni"]', '1'),

-- Xonqizi
('Xonqizi', 'Xonqizi qanday rangda bo''ladi?',
 'singleChoice', '["Ko''k", "Sariq", "Qizil va qora nuqtali", "Yashil"]', '2'),
('Xonqizi', 'Xonqizining tanasida nima bor?',
 'singleChoice', '["Tikanlar", "Qanotlar", "Qora nuqtalar", "Qobiq"]', '2'),
('Xonqizi', 'Xonqizi yasash uchun qaysi ranglar kerak?',
 'multipleChoice', '["Qizil", "Qora", "Yashil", "Sariq"]', '[0, 1]'),
('Xonqizi', 'Xonqizining nechta oyog''i bor?',
 'singleChoice', '["4 ta", "6 ta", "8 ta", "2 ta"]', '1'),
('Xonqizi', 'Xonqizi yasashda qaysi qadamlar kerak?',
 'multipleChoice', '["Qizil tana chizish", "Qora bosh qo''shish", "Nuqtalar chizish", "Qanotlar chizish"]', '[0, 1, 2]');


-- Step 4: Exercises (4 per lesson: 2 ordering + 2 matching)

INSERT INTO exercises (lesson_title, type, title, data) VALUES

-- Archa yasash
('Archa yasash', 'ordering', 'Archa yasash qadamlarini tartibga soling',
 '{"prompt": "Archa yasash qadamlarini to''g''ri tartibga qo''ying", "items": ["Yashil qog''oz kesib oling", "Uchburchak shakllar yasang", "Uchburchaklarni ustma-ust yopishiring", "Yulduz va bezaklar qo''shing"]}'),
('Archa yasash', 'ordering', 'Archa bezash qadamlari',
 '{"prompt": "Archani bezash ketma-ketligini to''g''rilang", "items": ["Archani tayorlang", "Rangli qog''oz sharlar yasang", "Sharlarni archaga yopishiring", "Tepaga yulduz qo''ying"]}'),
('Archa yasash', 'matching', 'Archa qismlarini ulang',
 '{"prompt": "Archa qismlarini ularning tavsifi bilan ulang", "pairs": [{"left": "Tana", "right": "Uchburchak shakl"}, {"left": "Poya", "right": "Jigarrang to''rtburchak"}, {"left": "Yulduz", "right": "Tepada joylashadi"}, {"left": "Rang", "right": "Yashil"}]}'),
('Archa yasash', 'matching', 'Materiallarni vazifasiga ulang',
 '{"prompt": "Har bir materialni uning vazifasi bilan ulang", "pairs": [{"left": "Yashil qog''oz", "right": "Archa tanasi uchun"}, {"left": "Qaychi", "right": "Kesish uchun"}, {"left": "Kleyka", "right": "Yopishqoq uchun"}, {"left": "Qizil qog''oz", "right": "Bezak uchun"}]}'),

-- Qushcha
('Qushcha', 'ordering', 'Qushcha yasash qadamlari',
 '{"prompt": "Qushcha yasash qadamlarini to''g''ri tartibga qo''ying", "items": ["Qushcha shaklini chizing", "Shaklni kesib oling", "Tumshug'' va qanotlarni yopishiring", "Ko''zlarni chizing va boyating"]}'),
('Qushcha', 'ordering', 'Qush rasmini chizish qadamlari',
 '{"prompt": "Qush rasmini chizish ketma-ketligini tartibga soling", "items": ["Oval tana chizing", "Bosh doirasini qo''shing", "Qanotlar chizing", "Oyoq va tumshug'' qo''shing"]}'),
('Qushcha', 'matching', 'Qush a''zolarini toping',
 '{"prompt": "Qush a''zolarini ularning vazifasi bilan ulang", "pairs": [{"left": "Qanotlar", "right": "Uchish uchun"}, {"left": "Tumshug''", "right": "Ovqat yeyish uchun"}, {"left": "Ko''zlar", "right": "Ko''rish uchun"}, {"left": "Oyoqlar", "right": "Yurish uchun"}]}'),
('Qushcha', 'matching', 'Qush ranglarini ulang',
 '{"prompt": "Qush qismlarini ularning rangiga ulang", "pairs": [{"left": "Qanotlar", "right": "Ko''k yoki jigarrang"}, {"left": "Tumshug''", "right": "Sariq yoki to''q sariq"}, {"left": "Ko''z", "right": "Qora"}, {"left": "Oyoqlar", "right": "Sariq"}]}'),

-- Tipratikan
('Tipratikan', 'ordering', 'Tipratikan yasash qadamlari',
 '{"prompt": "Tipratikan yasash qadamlarini tartibga soling", "items": ["Oval shakl chizing", "Tikanlarni qo''shing", "Yuz a''zolarini chizing", "Jigarrang rang bering"]}'),
('Tipratikan', 'ordering', 'Tipratikan rasmini chizish',
 '{"prompt": "Tipratikan rasmini chizish ketma-ketligini to''g''rilang", "items": ["Dumaloq tana chizing", "Tikanlar naqshini chizing", "Ko''z va burunni qo''shing", "Rang bering va bezating"]}'),
('Tipratikan', 'matching', 'Tipratikan xususiyatlarini toping',
 '{"prompt": "Tipratikan a''zolarini ularning tavsifi bilan ulang", "pairs": [{"left": "Tikanlar", "right": "Himoya vositasi"}, {"left": "Burun", "right": "Hidlash uchun"}, {"left": "Ko''zlar", "right": "Ko''rish uchun"}, {"left": "Oyoqlar", "right": "Yurish uchun"}]}'),
('Tipratikan', 'matching', 'Ranglarni jonivorga ulang',
 '{"prompt": "Tipratikan qismlarini ularning rangiga ulang", "pairs": [{"left": "Tana", "right": "Jigarrang"}, {"left": "Tikanlar", "right": "To''q jigarrang"}, {"left": "Ko''z", "right": "Qora"}, {"left": "Burun", "right": "Qora"}]}'),

-- Uy
('Uy', 'ordering', 'Uy yasash qadamlari',
 '{"prompt": "Qog''ozdan uy yasash qadamlarini tartibga soling", "items": ["Kvadrat shakl chizing (devorlar)", "Tepasiga uchburchak qo''shing (tom)", "Eshik va derazalar chizing", "Uyni rangli qilib boyating"]}'),
('Uy', 'ordering', 'Uy rasmini bezash',
 '{"prompt": "Uy rasmini bezash ketma-ketligini tartibga soling", "items": ["Uyning konturini chizing", "Tom va devorlarni bo''yang", "Eshik va derazalarni qo''shing", "Atrofga daraxt va gul qo''shing"]}'),
('Uy', 'matching', 'Uy qismlarini toping',
 '{"prompt": "Uy qismlarini ularning shakllariga ulang", "pairs": [{"left": "Devorlar", "right": "Kvadrat shakl"}, {"left": "Tom", "right": "Uchburchak shakl"}, {"left": "Eshik", "right": "To''rtburchak shakl"}, {"left": "Deraza", "right": "Kichik kvadrat"}]}'),
('Uy', 'matching', 'Uy qismlarini vazifasiga ulang',
 '{"prompt": "Uy qismlarini ularning vazifasi bilan ulang", "pairs": [{"left": "Tom", "right": "Yomg''irdan himoya"}, {"left": "Eshik", "right": "Ichkariga kirish"}, {"left": "Deraza", "right": "Yorug''lik olish"}, {"left": "Devorlar", "right": "Uyni tutib turish"}]}'),

-- Afsonaviy Qahramonlar
('Afsonaviy Qahramonlar', 'ordering', 'Qahramon yasash qadamlari',
 '{"prompt": "Afsonaviy qahramon yasash qadamlarini tartibga soling", "items": ["Qahramon shaklini chizing", "Zirhli kiyim va qalqon qo''shing", "Yuz va sochlari chizing", "Rangli boyab tugatiling"]}'),
('Afsonaviy Qahramonlar', 'ordering', 'Qahramon kiyimini yasash',
 '{"prompt": "Qahramon kiyimini yasash ketma-ketligini to''g''rilang", "items": ["Asosiy shakl chizing", "Zirh naqshlarini qo''shing", "Rangli bo''yang", "Tafsilotlarni chizing"]}'),
('Afsonaviy Qahramonlar', 'matching', 'Qahramon qurollarini toping',
 '{"prompt": "Qahramon qurollarini ularning vazifasi bilan ulang", "pairs": [{"left": "Qalqon", "right": "Himoya uchun"}, {"left": "Qilich", "right": "Kurash uchun"}, {"left": "Dubulg''a", "right": "Bosh himoyasi"}, {"left": "Mantiya", "right": "Kiyim"}]}'),
('Afsonaviy Qahramonlar', 'matching', 'Qahramonlarni xususiyatiga ulang',
 '{"prompt": "Qahramonlarni ularning xususiyati bilan ulang", "pairs": [{"left": "Qalqon tutadi", "right": "Himoyachi"}, {"left": "Qilich ko''taradi", "right": "Jangchi"}, {"left": "Uchadi", "right": "Supermen"}, {"left": "To''r otadi", "right": "Spidermen"}]}'),

-- Doiralardan Jonivorlar Yasash
('Doiralardan Jonivorlar Yasash', 'ordering', 'Doiradan jonvor yasash',
 '{"prompt": "Doiradan jonvor yasash qadamlarini tartibga soling", "items": ["Turli o''lchamdagi doiralar chizing", "Doiralarni kesib oling", "Doiralarni jonvor shaklida joylashtiring", "Yopishtirib ko''z va boshqa a''zolarni chizing"]}'),
('Doiralardan Jonivorlar Yasash', 'ordering', 'Doiralardan mushuk yasash',
 '{"prompt": "Doiralardan mushuk yasash qadamlarini tartibga soling", "items": ["Katta doira kesi (tana)", "Kichik doira kesi (bosh)", "Doiralarni birlashtiring", "Ko''z, quloq va mo''ylov qo''shing"]}'),
('Doiralardan Jonivorlar Yasash', 'matching', 'Doiralarni qismlarga ulang',
 '{"prompt": "Doiralar jonvorning qaysi qismlari ekanini ulang", "pairs": [{"left": "1 ta katta doira", "right": "Tana"}, {"left": "1 ta kichik doira", "right": "Bosh"}, {"left": "4 ta uzunchoq shakl", "right": "Oyoqlar"}, {"left": "2 ta mayda doira", "right": "Ko''zlar"}]}'),
('Doiralardan Jonivorlar Yasash', 'matching', 'Jonvorlarni o''lchamga ulang',
 '{"prompt": "Jonvorlar uchun kerakli doira o''lchamini ulang", "pairs": [{"left": "Fil", "right": "Juda katta doiralar"}, {"left": "Kapalak", "right": "Kichik doiralar"}, {"left": "It", "right": "O''rta doiralar"}, {"left": "Chumoli", "right": "Eng kichik doiralar"}]}'),

-- Frog
('Frog', 'ordering', 'Qurbaqa yasash qadamlari',
 '{"prompt": "Qurbaqa yasash qadamlarini tartibga soling", "items": ["Dumaloq tana chizing", "4 ta oyoq qo''shing", "Katta ko''zlar chizing", "Og''iz chizing va yashil rang bering"]}'),
('Frog', 'ordering', 'Qurbaqa rasmini chizish',
 '{"prompt": "Qurbaqa rasmini chizish ketma-ketligini to''g''rilang", "items": ["Oval tana chizing", "Bosh va ko''zlarni qo''shing", "Old va orqa oyoqlarni chizing", "Og''iz va burunni qo''shing"]}'),
('Frog', 'matching', 'Qurbaqa xususiyatlarini toping',
 '{"prompt": "Qurbaqa a''zolarini ularning tavsifi bilan ulang", "pairs": [{"left": "Ko''zlar", "right": "Katta va dumaloq"}, {"left": "Rang", "right": "Yashil"}, {"left": "Oyoqlar", "right": "4 ta, sakrash uchun"}, {"left": "Yashash joyi", "right": "Suv yoni"}]}'),
('Frog', 'matching', 'Suv jonvorlarini ulang',
 '{"prompt": "Suv yonida yashaydigan jonvorlarni ulang", "pairs": [{"left": "Qurbaqa", "right": "Suv yonida sakraydi"}, {"left": "Baliq", "right": "Suvda suzadi"}, {"left": "O''rdak", "right": "Suvda g''o''ng''illaydi"}, {"left": "Qisqichbaqa", "right": "Qumda yashaydi"}]}'),

-- Garoyib Sakkizoyoq
('Garoyib Sakkizoyoq', 'ordering', 'Sakkizoyoq yasash qadamlari',
 '{"prompt": "Sakkizoyoq yasash qadamlarini tartibga soling", "items": ["Dumaloq bosh chizing", "8 ta uzun oyoq qo''shing", "Ko''zlarni chizing", "Rang bering va bezating"]}'),
('Garoyib Sakkizoyoq', 'ordering', 'Sakkizoyoq rasmini chizish',
 '{"prompt": "Sakkizoyoq rasmini chizish ketma-ketligini to''g''rilang", "items": ["Katta oval bosh chizing", "Pastga 8 ta uzun chiziq chizing", "Har bir chiziqni egri qiling", "Ko''z va og''iz qo''shing"]}'),
('Garoyib Sakkizoyoq', 'matching', 'Dengiz jonvorlarini toping',
 '{"prompt": "Dengiz jonvorlarini ularning xususiyati bilan ulang", "pairs": [{"left": "Sakkizoyoq", "right": "8 ta oyog''i bor"}, {"left": "Baliq", "right": "Suzgichlari bor"}, {"left": "Qisqichbaqa", "right": "Qisqichlari bor"}, {"left": "Medusa", "right": "Shaffof tanasi bor"}]}'),
('Garoyib Sakkizoyoq', 'matching', 'Sakkizoyoq qismlarini ulang',
 '{"prompt": "Sakkizoyoq qismlarini ularning tavsifi bilan ulang", "pairs": [{"left": "Bosh", "right": "Katta va dumaloq"}, {"left": "Oyoqlar", "right": "8 ta uzun"}, {"left": "Ko''zlar", "right": "Katta"}, {"left": "Rang", "right": "Qizil yoki to''q sariq"}]}'),

-- Kuz Mavsumi
('Kuz Mavsumi', 'ordering', 'Kuz manzarasi yasash',
 '{"prompt": "Kuz manzarasini chizish qadamlarini tartibga soling", "items": ["Daraxt tanasini chizing", "Shoxlarni qo''shing", "Sariq va qizil barglar chizing", "Fonni ko''k rang bilan boyating"]}'),
('Kuz Mavsumi', 'ordering', 'Kuz bargi yasash',
 '{"prompt": "Qog''ozdan kuz bargi yasash ketma-ketligini to''g''rilang", "items": ["Barg shaklini chizing", "Kesib oling", "Sariq va qizil bo''yang", "Bezating"]}'),
('Kuz Mavsumi', 'matching', 'Kuz belgilarini toping',
 '{"prompt": "Kuz belgilarini ularning tavsifi bilan ulang", "pairs": [{"left": "Barglar", "right": "Sariq va qizil rangda"}, {"left": "Havo", "right": "Sovuq va salqin"}, {"left": "Daraxtlar", "right": "Yalang''och bo''ladi"}, {"left": "Qushlar", "right": "Issiq o''lkaga uchadi"}]}'),
('Kuz Mavsumi', 'matching', 'Mavsumlarni ulang',
 '{"prompt": "Mavsumlarni ularning xususiyati bilan ulang", "pairs": [{"left": "Kuz", "right": "Barglar to''kiladi"}, {"left": "Qish", "right": "Qor yog''adi"}, {"left": "Bahor", "right": "Gullar ochiladi"}, {"left": "Yoz", "right": "Havo issiq"}]}'),

-- Tipratikon
('Tipratikon', 'ordering', 'Tipratikon yasash qadamlari',
 '{"prompt": "Tipratikon yasash qadamlarini tartibga soling", "items": ["Dumaloq oval tana chizing", "Tikanlar naqshini chizing", "Yuz a''zolarini qo''shing", "Jigarrang rang bering"]}'),
('Tipratikon', 'ordering', 'Tipratikon tikanlarini chizish',
 '{"prompt": "Tipratikon tikanlarini chizish ketma-ketligini to''g''rilang", "items": ["Asosiy oval shaklni chizing", "Tepadan tikan chizishni boshlang", "Tikanlarni butun tanaga joylashtiring", "Tikanlarning uchini o''tkir qiling"]}'),
('Tipratikon', 'matching', 'Tipratikon a''zolarini toping',
 '{"prompt": "Tipratikon a''zolarini ularning tavsifi bilan ulang", "pairs": [{"left": "Tikanlar", "right": "Himoya qiladi"}, {"left": "Burun", "right": "Qora va kichik"}, {"left": "Ko''zlar", "right": "Kichik va dumaloq"}, {"left": "Oyoqlar", "right": "Qisqa"}]}'),
('Tipratikon', 'matching', 'Tikanli narsalarni ulang',
 '{"prompt": "Tikanli narsalarni ularning tavsifi bilan ulang", "pairs": [{"left": "Tipratikon", "right": "Kichik tikanli jonvor"}, {"left": "Kaktus", "right": "Tikanli o''simlik"}, {"left": "Atirgul", "right": "Tikanli gul"}, {"left": "Kirpi", "right": "Ruscha tipratikon"}]}'),

-- Toshbaqa
('Toshbaqa', 'ordering', 'Toshbaqa yasash qadamlari',
 '{"prompt": "Toshbaqa yasash qadamlarini tartibga soling", "items": ["Oval qobiq chizing", "Bosh va 4 ta oyoq qo''shing", "Qobiqqa naqsh chizing", "Yuz chizing va yashil rang bering"]}'),
('Toshbaqa', 'ordering', 'Toshbaqa qobig''ini chizish',
 '{"prompt": "Toshbaqa qobig''i naqshini chizish ketma-ketligini to''g''rilang", "items": ["Katta oval chizing", "Ichiga olti burchaklar chizing", "Naqshlarni qoralang", "Yashil rang bering"]}'),
('Toshbaqa', 'matching', 'Toshbaqa xususiyatlarini toping',
 '{"prompt": "Toshbaqa xususiyatlarini ularning tavsifi bilan ulang", "pairs": [{"left": "Qobiq", "right": "Himoya uchun"}, {"left": "Oyoqlar", "right": "4 ta, sekin yurish"}, {"left": "Rang", "right": "Yashil yoki jigarrang"}, {"left": "Harakat", "right": "Juda sekin"}]}'),
('Toshbaqa', 'matching', 'Qobiqli hayvonlarni ulang',
 '{"prompt": "Qobiqli hayvonlarni ularning yashash joyi bilan ulang", "pairs": [{"left": "Toshbaqa", "right": "Quruqlik va suvda"}, {"left": "Qisqichbaqa", "right": "Dengizda"}, {"left": "Chig''anoq", "right": "Dengiz tubida"}, {"left": "Kichik toshbaqa", "right": "Ko''lda"}]}'),

-- Tovus
('Tovus', 'ordering', 'Tovus yasash qadamlari',
 '{"prompt": "Tovus yasash qadamlarini tartibga soling", "items": ["Tana va boshni chizing", "Uzun dum patlarini qo''shing", "Bosh tojini chizing", "Ko''p rangli boyab tugatiling"]}'),
('Tovus', 'ordering', 'Tovus dumini chizish',
 '{"prompt": "Tovus dumini chizish ketma-ketligini to''g''rilang", "items": ["Tanadan pastga yoy chizing", "Uzun patlarni chizing", "Har bir patga ko''z naqsh chizing", "Ko''p rang bering"]}'),
('Tovus', 'matching', 'Tovus xususiyatlarini toping',
 '{"prompt": "Tovus xususiyatlarini ularning tavsifi bilan ulang", "pairs": [{"left": "Dum", "right": "Uzun va chiroyli"}, {"left": "Rang", "right": "Ko''p rangli"}, {"left": "Toj", "right": "Boshida joylashadi"}, {"left": "Dum ko''zlari", "right": "Xalqasimon naqsh"}]}'),
('Tovus', 'matching', 'Ranglarni tovus patlariga ulang',
 '{"prompt": "Ranglarni tovus patlari qismlariga ulang", "pairs": [{"left": "Xalqa markazi", "right": "Ko''k"}, {"left": "Xalqa atrofi", "right": "Yashil"}, {"left": "Pat uchi", "right": "Sariq"}, {"left": "Pat o''rtasi", "right": "Binafsha"}]}'),

-- Asalari Mushukcha
('Asalari Mushukcha', 'ordering', 'Asalari mushukcha yasash qadamlari',
 '{"prompt": "Asalari mushukcha yasash qadamlarini tartibga soling", "items": ["Dumaloq tana chizing", "Sariq va qora chiziqlar qo''shing", "Qanotlarni chizing", "Mushuk quloqlari va yuz chizing"]}'),
('Asalari Mushukcha', 'ordering', 'Asalari mushukcha yuzini chizish',
 '{"prompt": "Asalari mushukcha yuzini chizish ketma-ketligini to''g''rilang", "items": ["Yumaloq bosh chizing", "Mushuk quloqlarini qo''shing", "Ko''z va burunni chizing", "Mo''ylov va og''iz chizing"]}'),
('Asalari Mushukcha', 'matching', 'Asalari mushukcha qismlarini toping',
 '{"prompt": "Asalari mushukcha qismlarini ularning tavsifi bilan ulang", "pairs": [{"left": "Qanotlar", "right": "Asalaridek, uchish uchun"}, {"left": "Chiziqlar", "right": "Sariq va qora"}, {"left": "Quloqlar", "right": "Mushuknikidek uchli"}, {"left": "Tana", "right": "Dumaloq"}]}'),
('Asalari Mushukcha', 'matching', 'Asalari va mushuk xususiyatlarini ulang',
 '{"prompt": "Xususiyatlarni to''g''ri jonivorga ulang", "pairs": [{"left": "Asal ishlab chiqaradi", "right": "Asalari"}, {"left": "Miyovlaydi", "right": "Mushuk"}, {"left": "Qanotlari bor", "right": "Asalari"}, {"left": "Yunglu tana", "right": "Mushuk"}]}'),

-- Xonqizi
('Xonqizi', 'ordering', 'Xonqizi yasash qadamlari',
 '{"prompt": "Xonqizi yasash qadamlarini tartibga soling", "items": ["Qizil dumaloq tana chizing", "Qora bosh qo''shing", "Orqaga qora nuqtalar chizing", "6 ta oyoq va mo''ylov qo''shing"]}'),
('Xonqizi', 'ordering', 'Xonqizi rasmini chizish',
 '{"prompt": "Xonqizi rasmini chizish ketma-ketligini to''g''rilang", "items": ["Qizil oval chizing", "O''rtaga chiziq chizing (qanotlar chizig''i)", "Qora bosh qo''shing", "Nuqtalar va oyoqlar chizing"]}'),
('Xonqizi', 'matching', 'Xonqizi xususiyatlarini toping',
 '{"prompt": "Xonqizi xususiyatlarini ularning tavsifi bilan ulang", "pairs": [{"left": "Tana rangi", "right": "Qizil"}, {"left": "Nuqtalar", "right": "Qora"}, {"left": "Oyoqlar", "right": "6 ta"}, {"left": "Bosh", "right": "Qora"}]}'),
('Xonqizi', 'matching', 'Hasharotlarni rangiga ulang',
 '{"prompt": "Hasharotlarni ularning asosiy rangiga ulang", "pairs": [{"left": "Xonqizi", "right": "Qizil va qora"}, {"left": "Asalari", "right": "Sariq va qora"}, {"left": "Kapalak", "right": "Har xil rangli"}, {"left": "Chumoli", "right": "Qora"}]}');
