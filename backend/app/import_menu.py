import asyncio
import logging
from sqlalchemy import select
from app.core.database import AsyncSessionLocal, Base
from app.dishes.models import Category, Dish

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

# DATA FROM FRONTEND (MenuPage.tsx)
categories_list = [
    "Все", "Завтраки", "Супы", "Салаты", "Горячие", "На мангале", 
    "Пицца", "Донер", "Кофе", "Чай", "Фреши", "Мохито", "Десерты"
]

dishes_list = [
    # Завтраки
    {"id": 101, "name": "Завтрак Saray (4 пер.)", "price": 140, "image_url": "/menu/Breakfast/1_breakfast.png", "category": "Завтраки"},
    {"id": 102, "name": "Завтрак Saray (2 пер.)", "price": 70, "image_url": "/menu/Breakfast/2_breakfast.png", "category": "Завтраки"},
    {"id": 103, "name": "Завтрак Saray (1 пер.)", "price": 40, "image_url": "/menu/Breakfast/3_breakfast.png", "category": "Завтраки"},
    {"id": 105, "name": "Суджуклу омлет", "price": 25, "image_url": "/menu/Breakfast/5_breakfast.png", "category": "Завтраки"},
    {"id": 106, "name": "Кавурмали омлет", "price": 25, "image_url": "/menu/Breakfast/6_breakfast.png", "category": "Завтраки"},
    {"id": 107, "name": "Чиколата", "price": 8, "image_url": "/menu/Breakfast/7_breakfast.png", "category": "Завтраки"},
    {"id": 108, "name": "Салам", "price": 8, "image_url": "/menu/Breakfast/8_breakfast.png", "category": "Завтраки"},
    {"id": 109, "name": "Каймак", "price": 10, "image_url": "/menu/Breakfast/9_breakfast.png", "category": "Завтраки"},
    {"id": 110, "name": "Терея", "price": 12, "image_url": "/menu/Breakfast/10_breakfast.png", "category": "Завтраки"},
    {"id": 111, "name": "Бал", "price": 8, "image_url": "/menu/Breakfast/11_breakfast.png", "category": "Завтраки"},
    {"id": 112, "name": "Менемен", "price": 20, "image_url": "/menu/Breakfast/12_breakfast.png", "category": "Завтраки"},
    {"id": 113, "name": "Пейнерли поача", "price": 5, "image_url": "/menu/Breakfast/13_breakfast.png", "category": "Завтраки"},
    {"id": 114, "name": "Клубника", "price": 8, "image_url": "/menu/Breakfast/14_breakfast.png", "category": "Завтраки"},
    {"id": 115, "name": "Малина", "price": 8, "image_url": "/menu/Breakfast/15_breakfast.png", "category": "Завтраки"},
    {"id": 116, "name": "Сыр Кашар", "price": 8, "image_url": "/menu/Breakfast/16_breakfast.png", "category": "Завтраки"},
    {"id": 117, "name": "Бринза", "price": 10, "image_url": "/menu/Breakfast/17_breakfast.png", "category": "Завтраки"},
    {"id": 118, "name": "Карышик", "price": 12, "image_url": "/menu/Breakfast/18_breakfast.png", "category": "Завтраки"},
    {"id": 119, "name": "Йешил", "price": 10, "image_url": "/menu/Breakfast/19_breakfast.png", "category": "Завтраки"},
    {"id": 120, "name": "Су бурек", "price": 16, "image_url": "/menu/Breakfast/20_breakfast.png", "category": "Завтраки"},
    {"id": 122, "name": "Этли бурек", "price": 20, "image_url": "/menu/Breakfast/20_breakfast.png", "category": "Завтраки"},
    {"id": 121, "name": "Куруйемиш", "price": 10, "image_url": "/menu/Breakfast/21_breakfast.png", "category": "Завтраки"},
    # Супы
    {"id": 202, "name": "Себзели", "price": 18, "image_url": "/menu/Soups/1_Soups.jpg", "category": "Супы"},
    {"id": 203, "name": "Мерджимек", "price": 14, "image_url": "/menu/Soups/2_Soups.jpg", "category": "Супы"},
    {"id": 204, "name": "Эзогелин", "price": 14, "image_url": "/menu/Soups/3_Soups.jpg", "category": "Супы"},
    {"id": 205, "name": "Сарай пача", "price": 22, "image_url": "/menu/Soups/4_Soups.jpg", "category": "Супы"},
    {"id": 206, "name": "Куфтели йогурт", "price": 18, "image_url": "/menu/Soups/5_Soups.jpg", "category": "Супы"},
    # Салаты
    {"id": 301, "name": "Чиг кофте (4 пер.)", "price": 100, "image_url": "/menu/Salads/1.png", "category": "Салаты"},
    {"id": 302, "name": "Аджи эзме", "price": 9, "image_url": "/menu/Salads/2.png", "category": "Салаты"},
    {"id": 303, "name": "Мантар", "price": 13, "image_url": "/menu/Salads/3.png", "category": "Салаты"},
    {"id": 304, "name": "Панджар", "price": 10, "image_url": "/menu/Salads/4.png", "category": "Салаты"},
    {"id": 305, "name": "Сус бибэр", "price": 6, "image_url": "/menu/Salads/5.png", "category": "Салаты"},
    {"id": 306, "name": "Патлиджан соус", "price": 13, "image_url": "/menu/Salads/6.png", "category": "Салаты"},
    {"id": 307, "name": "Огород", "price": 13, "image_url": "/menu/Salads/7.png", "category": "Салаты"},
    {"id": 308, "name": "Мужской каприз", "price": 17, "image_url": "/menu/Salads/8.png", "category": "Салаты"},
    {"id": 309, "name": "Черкез", "price": 17, "image_url": "/menu/Salads/9.png", "category": "Салаты"},
    {"id": 310, "name": "Сарма", "price": 13, "image_url": "/menu/Salads/10.png", "category": "Салаты"},
    {"id": 311, "name": "Йешил салата", "price": 17, "image_url": "/menu/Salads/11.png", "category": "Салаты"},
    {"id": 312, "name": "Патлиджан", "price": 14, "image_url": "/menu/Salads/12.png", "category": "Салаты"},
    {"id": 313, "name": "Мясной", "price": 15, "image_url": "/menu/Salads/13.png", "category": "Салаты"},
    {"id": 314, "name": "Цезарь с курицей", "price": 30, "image_url": "/menu/Salads/14.png", "category": "Салаты"},
    {"id": 315, "name": "Рукколо с грушой", "price": 30, "image_url": "/menu/Salads/15.png", "category": "Салаты"},
    {"id": 316, "name": "Греческий", "price": 30, "image_url": "/menu/Salads/16.png", "category": "Салаты"},
    {"id": 317, "name": "Хрустящий баклажан", "price": 30, "image_url": "/menu/Salads/17.png", "category": "Салаты"},
    {"id": 318, "name": "Курица и авокадо с апелс соусем", "price": 30, "image_url": "/menu/Salads/18.png", "category": "Салаты"},
    {"id": 319, "name": "Грин салат авокадо", "price": 30, "image_url": "/menu/Salads/19.png", "category": "Салаты"},
    {"id": 320, "name": "Сарай", "price": 13, "image_url": "/menu/Salads/20.png", "category": "Салаты"},
    {"id": 321, "name": "Чобан салата", "price": 19, "image_url": "/menu/Salads/21.png", "category": "Салаты"},
    # Горячие
    {"id": 401, "name": "Куру фасулье", "price": 33, "image_url": "/menu/Hot/1_hot.jpg", "category": "Горячие"},
    {"id": 402, "name": "Сарай тандыр", "price": 70, "image_url": "/menu/Hot/2_hot.jpg", "category": "Горячие"},
    {"id": 403, "name": "Орман кебаб", "price": 44, "image_url": "/menu/Hot/3_hot.jpg", "category": "Горячие"},
    {"id": 404, "name": "Эт гувеч", "price": 44, "image_url": "/menu/Hot/4_hot.jpg", "category": "Горячие"},
    {"id": 405, "name": "Эт соте", "price": 50, "image_url": "/menu/Hot/5_hot.jpg", "category": "Горячие"},
    {"id": 406, "name": "Али назик", "price": 50, "image_url": "/menu/Hot/6_hot.jpg", "category": "Горячие"},
    {"id": 407, "name": "Тавук дурум", "price": 50, "image_url": "/menu/Hot/7_hot.jpg", "category": "Горячие"},
    {"id": 408, "name": "Измир куфте", "price": 38, "image_url": "/menu/Hot/8_hot.jpg", "category": "Горячие"},
    {"id": 409, "name": "Чокертме кебаби", "price": 60, "image_url": "/menu/Hot/9_hot.jpg", "category": "Горячие"},
    {"id": 410, "name": "Кари соуслу тавук", "price": 52, "image_url": "/menu/Hot/10_hot.jpg", "category": "Горячие"},
    {"id": 411, "name": "Бифстроганов", "price": 60, "image_url": "/menu/Hot/11_hot.jpg", "category": "Горячие"},
    {"id": 412, "name": "Киремитте эт", "price": 52, "image_url": "/menu/Hot/12_hot.jpg", "category": "Горячие"},
    {"id": 413, "name": "Фахита (гов, кур)", "price": 85, "image_url": "/menu/Hot/13_hot.jpg", "category": "Горячие"},
    {"id": 414, "name": "Домате соуслу кашарли кофте", "price": 60, "image_url": "/menu/Hot/14_hot.jpg", "category": "Горячие"},
    {"id": 415, "name": "Кулбасти", "price": 50, "image_url": "/menu/Hot/15_hot.jpg", "category": "Горячие"},
    {"id": 416, "name": "ББК соуслу Тавук", "price": 48, "image_url": "/menu/Hot/16_hot.jpg", "category": "Горячие"},
     # На мангале
    {"id": 501, "name": "Эзмели кебаб", "price": 55, "image_url": "/menu/Grill/1_mangal.jpg", "category": "На мангале"},
    {"id": 502, "name": "Сарай султан", "price": 55, "image_url": "/menu/Grill/2_mangal.jpg", "category": "На мангале"},
    {"id": 503, "name": "Пирзола", "price": 75, "image_url": "/menu/Grill/3_mangal.jpg", "category": "На мангале"},
    {"id": 504, "name": "Бонфиле", "price": 75, "image_url": "/menu/Grill/4_mangal.jpg", "category": "На мангале"},
    {"id": 505, "name": "Бифштекс Стейк", "price": 68, "image_url": "/menu/Grill/5_mangal.jpg", "category": "На мангале"},
    {"id": 506, "name": "Т-Бон Стейк", "price": 125, "image_url": "/menu/Grill/6_mangal.jpg", "category": "На мангале"},
    {"id": 507, "name": "Дана кабурга (200 гр)", "price": 70, "image_url": "/menu/Grill/7_mangal.jpg", "category": "На мангале"},
    {"id": 508, "name": "Даллас Стейк", "price": 125, "image_url": "/menu/Grill/8_mangal.jpg", "category": "На мангале"},
    {"id": 509, "name": "Томогавк", "price": 125, "image_url": "/menu/Grill/9_mangal.jpg", "category": "На мангале"},
    {"id": 510, "name": "Филе миньон стейк", "price": 75, "image_url": "/menu/Grill/10_mangal.jpg", "category": "На мангале"},
    {"id": 511, "name": "Канат", "price": 48, "image_url": "/menu/Grill/11_mangal.jpg", "category": "На мангале"},
    {"id": 512, "name": "Сарай канат", "price": 52, "image_url": "/menu/Grill/12_mangal.jpg", "category": "На мангале"},
    {"id": 513, "name": "Сарай изгара", "price": 68, "image_url": "/menu/Grill/13_mangal.jpg", "category": "На мангале"},
    {"id": 514, "name": "Тавук шиш", "price": 45, "image_url": "/menu/Grill/14_mangal.jpg", "category": "На мангале"},
    {"id": 515, "name": "Тавук пирзола", "price": 48, "image_url": "/menu/Grill/15_mangal.jpg", "category": "На мангале"},
    {"id": 516, "name": "Маджука (кур, гов)", "price": 75, "image_url": "/menu/Grill/16_mangal.jpg", "category": "На мангале"},
    {"id": 517, "name": "Чопшиш кебаб", "price": 75, "image_url": "/menu/Grill/17_mangal.jpg", "category": "На мангале"},
    {"id": 518, "name": "Изгара кофте", "price": 48, "image_url": "/menu/Grill/18_mangal.jpg", "category": "На мангале"},
    {"id": 519, "name": "Кузу шиш & Дана шиш", "price": 58, "image_url": "/menu/Grill/19_mangal.jpg", "category": "На мангале"},
    {"id": 520, "name": "Сарайли миниклер", "price": 46, "image_url": "/menu/Grill/20_mangal.jpg", "category": "На мангале"},
    {"id": 521, "name": "Джигер шиш", "price": 48, "image_url": "/menu/Grill/21_mangal.jpg", "category": "На мангале"},
    {"id": 522, "name": "Шишли софра", "price": 68, "image_url": "/menu/Grill/22_mangal.jpg", "category": "На мангале"},
    {"id": 523, "name": "Мангал кофте", "price": 48, "image_url": "/menu/Grill/23_mangal.jpg", "category": "На мангале"},
    {"id": 524, "name": "Чоп шиш", "price": 35, "image_url": "/menu/Grill/24_mangal.jpg", "category": "На мангале"},
    {"id": 525, "name": "Доматес кофте", "price": 48, "image_url": "/menu/Grill/25_mangal.jpg", "category": "На мангале"},
    {"id": 526, "name": "Шишли софра", "price": 68, "image_url": "/menu/Grill/26_mangal.jpg", "category": "На мангале"},
    {"id": 527, "name": "Леззет кебаб", "price": 68, "image_url": "/menu/Grill/27_mangal.jpg", "category": "На мангале"},
    {"id": 528, "name": "Бейти", "price": 55, "image_url": "/menu/Grill/28_mangal.jpg", "category": "На мангале"},
    {"id": 529, "name": "Куриный кебаб (Стамбул)", "price": 46, "image_url": "/menu/Grill/29_mangal.jpg", "category": "На мангале"},
    {"id": 530, "name": "Адана & Урфа", "price": 50, "image_url": "/menu/Grill/30_mangal.jpg", "category": "На мангале"},
    {"id": 531, "name": "Патлиджанлы бейти", "price": 58, "image_url": "/menu/Grill/31_mangal.jpg", "category": "На мангале"},
    {"id": 532, "name": "Султан софрасы (2/4 перс)", "price": 250, "image_url": "/menu/Grill/32_mangal.jpg", "category": "На мангале"},
    {"id": 533, "name": "Атеш кулеси", "price": 1000, "image_url": "/menu/Grill/33_mangal.jpg", "category": "На мангале"},
    {"id": 534, "name": "Карышык кебаб (1/2/4 перс)", "price": 200, "image_url": "/menu/Grill/34_mangal.jpg", "category": "На мангале"},
    {"id": 535, "name": "Сарай специал (6 перс)", "price": 550, "image_url": "/menu/Grill/35_mangal.jpg", "category": "На мангале"},
    {"id": 536, "name": "Султан софрасы (4/6 перс)", "price": 370, "image_url": "/menu/Grill/36_mangal.jpg", "category": "На мангале"},
    {"id": 537, "name": "Маклубе (8 перс)", "price": 370, "image_url": "/menu/Grill/37_mangal.jpg", "category": "На мангале"},
    # Пицца
    {"id": 601, "name": "Микс", "price": 45, "image_url": "/menu/Pizza/1_p.png", "category": "Пицца"},
    {"id": 602, "name": "Кыймалы кашарли", "price": 42, "image_url": "/menu/Pizza/2_p.png", "category": "Пицца"},
    {"id": 603, "name": "Кашарлы", "price": 38, "image_url": "/menu/Pizza/3_p.png", "category": "Пицца"},
    {"id": 604, "name": "Донерли", "price": 45, "image_url": "/menu/Pizza/4_p.png", "category": "Пицца"},
    {"id": 605, "name": "Испанаклы", "price": 32, "image_url": "/menu/Pizza/5_p.png", "category": "Пицца"},
    {"id": 606, "name": "Биг бургер", "price": 40, "image_url": "/menu/Pizza/6_p.png", "category": "Пицца"},
    {"id": 607, "name": "Чиз бургер", "price": 40, "image_url": "/menu/Pizza/6_p.png", "category": "Пицца"},
    {"id": 608, "name": "Донер бургер", "price": 42, "image_url": "/menu/Pizza/6_p.png", "category": "Пицца"},
    {"id": 609, "name": "Чиккен бургер", "price": 40, "image_url": "/menu/Pizza/6_p.png", "category": "Пицца"},
    {"id": 610, "name": "Куриный", "price": 55, "image_url": "/menu/Pizza/7_p.png", "category": "Пицца"},
    {"id": 611, "name": "Донер", "price": 60, "image_url": "/menu/Pizza/8_p.png", "category": "Пицца"},
    {"id": 612, "name": "С грибами", "price": 55, "image_url": "/menu/Pizza/9_p.png", "category": "Пицца"},
    {"id": 613, "name": "Охотничья", "price": 55, "image_url": "/menu/Pizza/10_p.png", "category": "Пицца"},
    {"id": 614, "name": "Маргарита", "price": 55, "image_url": "/menu/Pizza/11_p.png", "category": "Пицца"},
    {"id": 615, "name": "4 сыра", "price": 55, "image_url": "/menu/Pizza/12_p.png", "category": "Пицца"},
    {"id": 616, "name": "Мясной", "price": 60, "image_url": "/menu/Pizza/13_p.png", "category": "Пицца"},
    {"id": 617, "name": "Диабло", "price": 60, "image_url": "/menu/Pizza/14_p.png", "category": "Пицца"},
    {"id": 618, "name": "Лахмаджун", "price": 30, "image_url": "/menu/Pizza/15_p.png", "category": "Пицца"},
    {"id": 619, "name": "Донерли лахмаджун", "price": 35, "image_url": "/menu/Pizza/16_p.png", "category": "Пицца"},
    # Донер
    {"id": 701, "name": "Адана дурум", "price": 38, "image_url": "/menu/Doner/1_doner.jpg", "category": "Донер"},
    {"id": 702, "name": "Кофте дурум", "price": 30, "image_url": "/menu/Doner/2_doner.jpg", "category": "Донер"},
    {"id": 703, "name": "Томбик донер", "price": 34, "image_url": "/menu/Doner/3_doner.jpg", "category": "Донер"},
    {"id": 704, "name": "Тавук дурум", "price": 30, "image_url": "/menu/Doner/4_doner.jpg", "category": "Донер"},
    {"id": 705, "name": "Эт донер", "price": 48, "image_url": "/menu/Doner/5_doner.jpg", "category": "Донер"},
    {"id": 706, "name": "Искендер", "price": 52, "image_url": "/menu/Doner/6_doner.jpg", "category": "Донер"},
    {"id": 707, "name": "Донер бейти", "price": 52, "image_url": "/menu/Doner/7_doner.jpg", "category": "Донер"},
    # Кофе
    {"id": 801, "name": "Турецкий", "price": 10, "image_url": "/menu/Coffee/1_k.png", "category": "Кофе"},
    {"id": 802, "name": "Латте", "price": 18, "image_url": "/menu/Coffee/2_k.png", "category": "Кофе"},
    {"id": 803, "name": "Эспрессо", "price": 8, "image_url": "/menu/Coffee/3_k.png", "category": "Кофе"},
    {"id": 804, "name": "Капучино", "price": 18, "image_url": "/menu/Coffee/4_k.png", "category": "Кофе"},
    {"id": 805, "name": "Американо", "price": 18, "image_url": "/menu/Coffee/5_k.png", "category": "Кофе"},
    # Чай
    {"id": 901, "name": "Бардак чай", "price": 2, "image_url": "/menu/Tea/1_с.png", "category": "Чай"},
    {"id": 902, "name": "С лимоном", "price": 8, "image_url": "/menu/Tea/2_c.png", "category": "Чай"},
    {"id": 903, "name": "Фруктовый", "price": 14, "image_url": "/menu/Tea/3_c.png", "category": "Чай"},
    {"id": 904, "name": "Чёрный чай", "price": 4, "image_url": "/menu/Tea/4_c.png", "category": "Чай"},
    {"id": 905, "name": "Зелёный чай", "price": 4, "image_url": "/menu/Tea/5_c.png", "category": "Чай"},
    {"id": 906, "name": "Турецкий чай", "price": 6, "image_url": "/menu/Tea/6_c.png", "category": "Чай"},
    # Фреши
    {"id": 1001, "name": "Фреш яблочный", "price": 10, "image_url": "/menu/Fresh/1_f.png", "category": "Фреши"},
    {"id": 1002, "name": "Фреш апельсиновый", "price": 20, "image_url": "/menu/Fresh/2_f.png", "category": "Фреши"},
    {"id": 1003, "name": "Фреш арбузовый", "price": 10, "image_url": "/menu/Fresh/3_f.png", "category": "Фреши"},
    {"id": 1004, "name": "Фреш микс", "price": 10, "image_url": "/menu/Fresh/4_f.png", "category": "Фреши"},
    {"id": 1005, "name": "Фреш свекольный", "price": 10, "image_url": "/menu/Fresh/5_f.png", "category": "Фреши"},
    # Мохито
    {"id": 1006, "name": "Мохито классический", "price": 20, "image_url": "/menu/Mojito/1_m.png", "category": "Мохито"},
    {"id": 1007, "name": "Мохито клубничный", "price": 20, "image_url": "/menu/Mojito/2_m.png", "category": "Мохито"},
    {"id": 1008, "name": "Лимонад", "price": 10, "image_url": "/menu/Mojito/3_m.png", "category": "Мохито"},
    # Десерты
    {"id": 1101, "name": "Катмер", "price": 40, "image_url": "/menu/Desserts/1_d.png", "category": "Десерты"},
    {"id": 1102, "name": "Фисташковая баклава", "price": 23, "image_url": "/menu/Desserts/2_d.png", "category": "Десерты"},
    {"id": 1103, "name": "Сан-Себастьян", "price": 28, "image_url": "/menu/Desserts/3_d.png", "category": "Десерты"},
    {"id": 1104, "name": "Сарма баклава", "price": 23, "image_url": "/menu/Desserts/4_d.png", "category": "Десерты"},
    {"id": 1105, "name": "Карамель триличе малина", "price": 14, "image_url": "/menu/Desserts/5_d.png", "category": "Десерты"},
    {"id": 1106, "name": "Сутлач", "price": 9, "image_url": "/menu/Desserts/6_d.png", "category": "Десерты"},
    {"id": 1107, "name": "Кунефе", "price": 40, "image_url": "/menu/Desserts/7_d.png", "category": "Десерты"},
]

async def sync_menu():
    async with AsyncSessionLocal() as session:
        # 1. Sync Categories
        cat_map = {}
        for cat_name in categories_list:
            if cat_name == "Все": continue
            
            stmt = select(Category).where(Category.name == cat_name)
            existing = (await session.execute(stmt)).scalar_one_or_none()
            if not existing:
                new_cat = Category(name=cat_name)
                session.add(new_cat)
                await session.flush()
                cat_map[cat_name] = new_cat.id
                logger.info(f"Created category: {cat_name}")
            else:
                cat_map[cat_name] = existing.id

        await session.commit()

        # 2. Sync Dishes
        for d in dishes_list:
            stmt = select(Dish).where(Dish.id == d["id"])
            existing = (await session.execute(stmt)).scalar_one_or_none()
            
            cat_id = cat_map.get(d["category"])
            
            if not existing:
                new_dish = Dish(
                    id=d["id"],
                    name=d["name"],
                    price=d["price"],
                    image_url=d["image_url"],
                    category_id=cat_id,
                    is_available=True
                )
                session.add(new_dish)
                logger.info(f"Added dish: {d['name']} (ID: {d['id']})")
            else:
                # Update existing just in case price/name changed in frontend
                existing.name = d["name"]
                existing.price = d["price"]
                existing.image_url = d["image_url"]
                existing.category_id = cat_id
                logger.info(f"Updated dish: {d['name']} (ID: {d['id']})")

        await session.commit()
        logger.info("Menu synchronization complete!")

if __name__ == "__main__":
    asyncio.run(sync_menu())
