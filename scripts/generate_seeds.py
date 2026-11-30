"""Generate synthetic e-commerce seed CSVs (stdlib only, fixed random seed -> reproducible).

Run from the project root:  python3 scripts/generate_seeds.py
"""
import csv
import random
from datetime import datetime, timedelta
from pathlib import Path

random.seed(42)
OUT = Path(__file__).resolve().parent.parent / "seeds"
OUT.mkdir(exist_ok=True)

N_CUSTOMERS, N_PRODUCTS, N_ORDERS = 200, 40, 2000
START, END = datetime(2026, 1, 1), datetime(2026, 11, 29)

FIRST = ["Aarav", "Diya", "Rohan", "Meera", "Kabir", "Isha", "Vikram", "Anaya", "Arjun", "Sara",
         "Liam", "Emma", "Noah", "Olivia", "Lucas", "Mia", "Ethan", "Ava", "Leo", "Zoe"]
LAST = ["Sharma", "Patel", "Singh", "Gupta", "Nair", "Rao", "Khan", "Das", "Smith", "Brown",
        "Garcia", "Muller", "Rossi", "Tanaka", "Silva", "Jones", "Lee", "Clark", "Young", "Hall"]
COUNTRIES = ["India", "United States", "United Kingdom", "Germany", "Singapore", "Australia"]
SEGMENTS = ["Consumer", "Corporate", "Small Business"]
CATALOG = {
    "Electronics": ["Wireless Earbuds", "Smart Watch", "Bluetooth Speaker", "Power Bank", "Webcam", "Keyboard", "Mouse", "USB Hub"],
    "Home": ["Desk Lamp", "Coffee Maker", "Air Purifier", "Storage Box", "Wall Clock", "Throw Pillow", "Candle Set", "Plant Pot"],
    "Fashion": ["Running Shoes", "Denim Jacket", "Backpack", "Sunglasses", "Wrist Wallet", "Cotton Tee", "Wool Scarf", "Cap"],
    "Sports": ["Yoga Mat", "Dumbbell Set", "Water Bottle", "Resistance Bands", "Skipping Rope", "Gym Bag", "Cycling Gloves", "Foam Roller"],
    "Books": ["Data Handbook", "Cooking Basics", "Travel Atlas", "Mystery Novel", "Sci-Fi Anthology", "Design Notes", "History Guide", "Poetry Book"],
}
STATUSES = ["Delivered", "Shipped", "Cancelled"]
STATUS_WEIGHTS = [0.78, 0.14, 0.08]


def write(name, header, rows):
    with open(OUT / name, "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(header)
        w.writerows(rows)


customers = []
for cid in range(1, N_CUSTOMERS + 1):
    first, last = random.choice(FIRST), random.choice(LAST)
    signup = START - timedelta(days=random.randint(0, 365))
    customers.append([cid, f"{first} {last}", f"{first}.{last}.{cid}@example.com".lower(),
                      random.choices(SEGMENTS, [0.6, 0.25, 0.15])[0], random.choice(COUNTRIES),
                      signup.strftime("%Y-%m-%d")])
write("customers.csv", ["customer_id", "name", "email", "segment", "country", "signup_date"], customers)

products = []
pid = 1
for category, names in CATALOG.items():
    for name in names:
        products.append([pid, name, category, round(random.uniform(5, 250), 2)])
        pid += 1
assert len(products) == N_PRODUCTS
write("products.csv", ["product_id", "product_name", "category", "list_price"], products)

span = int((END - START).total_seconds())
orders = []
for oid in range(1, N_ORDERS + 1):
    product = random.choice(products)
    ts = START + timedelta(seconds=random.randint(0, span))
    orders.append([oid, random.randint(1, N_CUSTOMERS), product[0], ts.strftime("%Y-%m-%d %H:%M:%S"),
                   random.choices([1, 2, 3, 4, 5], [0.55, 0.25, 0.1, 0.06, 0.04])[0], product[3],
                   random.choice([0, 0, 0, 5, 10, 15]), random.choices(STATUSES, STATUS_WEIGHTS)[0]])
orders.sort(key=lambda r: r[3])
for i, r in enumerate(orders, 1):  # ids follow time order
    r[0] = i
write("orders.csv", ["order_id", "customer_id", "product_id", "order_date", "quantity", "unit_price",
                     "discount_pct", "order_status"], orders)
print(f"customers={len(customers)} products={len(products)} orders={len(orders)} -> {OUT}")
