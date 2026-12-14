"""Create shop.db with sample customers and orders (2026)."""
import sqlite3, random
random.seed(11)
db = sqlite3.connect("shop.db")
db.executescript("""DROP TABLE IF EXISTS orders; DROP TABLE IF EXISTS customers;
CREATE TABLE customers(customer_id INTEGER PRIMARY KEY, name TEXT, city TEXT);
CREATE TABLE orders(order_id INTEGER PRIMARY KEY, customer_id INTEGER REFERENCES customers, order_date TEXT, category TEXT, amount INTEGER);""")
price = {"Laptop": 45000, "Tablet": 22000, "Phone": 18000, "Accessory": 2500}
oid = 0
for c in range(1, 121):
    db.execute("INSERT INTO customers VALUES(?,?,?)", (c, f"Customer {c:03d}", random.choice(["Chennai","Coimbatore","Madurai","Salem"])))
    first = random.randint(1, 8)
    for m in range(first, 13):
        if m == first or random.random() < max(0.12, 0.55 - 0.07*(m-first)):
            oid += 1; cat = random.choice(list(price))
            db.execute("INSERT INTO orders VALUES(?,?,?,?,?)", (oid, c, f"2026-{m:02d}-{random.randint(1,28):02d}", cat, price[cat]*random.randint(1,3)))
db.commit()
