import sys
import os
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker

# Add the parent directory to sys.path so we can import app modules
sys.path.append(os.path.join(os.path.dirname(__file__), '../../'))

from app.core.config import settings
from app.core.database import Base
from app.dishes.models import Dish, Category

# Database connection
engine = create_engine(settings.SQLALCHEMY_DATABASE_URI)
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)

def seed_dishes():
    db = SessionLocal()
    try:
        # Check if categories exist, if not create them
        categories = ["Main Courses", "Soups", "Salads", "Desserts", "Drinks"]
        category_map = {}
        for cat_name in categories:
            cat = db.query(Category).filter(Category.name == cat_name).first()
            if not cat:
                cat = Category(name=cat_name)
                db.add(cat)
                db.commit()
                db.refresh(cat)
                print(f"Created category: {cat.name}")
            category_map[cat_name] = cat

        # Sample Dishes with Images
        dishes_data = [
            {
                "name": "Plov (Osh)",
                "description": "Traditional rice dish with carrots, meat, and spices.",
                "price": 45.00,
                "category": "Main Courses",
                "image_url": "https://upload.wikimedia.org/wikipedia/commons/thumb/6/63/Osh_Plov.jpg/800px-Osh_Plov.jpg"
            },
            {
                "name": "Lagman",
                "description": "Hand-pulled noodles with meat and vegetables in a savory broth.",
                "price": 35.00,
                "category": "Soups",
                "image_url": "https://upload.wikimedia.org/wikipedia/commons/thumb/1/1a/Lagman01.jpg/800px-Lagman01.jpg"
            },
            {
                "name": "Manty",
                "description": "Steamed dumplings filled with spiced meat and onions.",
                "price": 30.00,
                "category": "Main Courses",
                "image_url": "https://upload.wikimedia.org/wikipedia/commons/thumb/7/7f/Manty_01.jpg/800px-Manty_01.jpg"
            },
            {
                "name": "Shashlik",
                "description": "Grilled marinated meat skewers.",
                "price": 25.00,
                "category": "Main Courses",
                "image_url": "https://upload.wikimedia.org/wikipedia/commons/thumb/a/a2/Shashlik.jpg/800px-Shashlik.jpg"
            },
            {
                "name": "Samsa",
                "description": "Baked pastry with meat filling.",
                "price": 10.00,
                "category": "Main Courses",
                "image_url": "https://upload.wikimedia.org/wikipedia/commons/thumb/c/c5/Samsa.jpg/800px-Samsa.jpg"
            },
            {
                "name": "Greek Salad",
                "description": "Fresh salad with feta cheese, olives, and veggies.",
                "price": 25.00,
                "category": "Salads",
                "image_url": "https://upload.wikimedia.org/wikipedia/commons/thumb/2/29/Greek_Salad.jpg/800px-Greek_Salad.jpg"
            },
             {
                "name": "Lentil Soup",
                "description": "Hearty lentil soup with spices.",
                "price": 20.00,
                "category": "Soups",
                "image_url": "https://upload.wikimedia.org/wikipedia/commons/thumb/2/23/Mercimek_Sorbasi.jpg/800px-Mercimek_Sorbasi.jpg"
            },
             {
                "name": "Baklava",
                "description": "Sweet pastry made of layers of filo with chopped nuts and sweetened and held together with syrup or honey.",
                "price": 15.00,
                "category": "Desserts",
                "image_url": "https://upload.wikimedia.org/wikipedia/commons/thumb/c/c7/Baklava%281%29.png/800px-Baklava%281%29.png"
            }
        ]

        print("Seeding dishes...")
        for dish_data in dishes_data:
            existing_dish = db.query(Dish).filter(Dish.name == dish_data["name"]).first()
            if not existing_dish:
                cat = category_map.get(dish_data["category"])
                new_dish = Dish(
                    name=dish_data["name"],
                    description=dish_data["description"],
                    price=dish_data["price"],
                    category_id=cat.id if cat else None,
                    image_url=dish_data["image_url"],
                    is_available=True
                )
                db.add(new_dish)
                print(f"Added dish: {new_dish.name}")
            else:
                print(f"Dish exists: {existing_dish.name}")
                if not existing_dish.image_url:
                     existing_dish.image_url = dish_data["image_url"]
                     print(f"Updated image for: {existing_dish.name}")

        db.commit()
        print("Seeding completed successfully!")

    except Exception as e:
        print(f"An error occurred: {e}")
        db.rollback()
    finally:
        db.close()

if __name__ == "__main__":
    seed_dishes()
