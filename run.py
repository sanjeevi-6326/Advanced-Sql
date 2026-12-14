import sqlite3
db = sqlite3.connect("shop.db")
with open("results.md", "w") as out:
    for block in open("queries.sql").read().strip().split("\n\n"):
        title = block.splitlines()[0][3:]
        cur = db.execute(block); rows = cur.fetchall()
        head = [c[0] for c in cur.description]
        out.write(f"## {title}\n\n| " + " | ".join(head) + " |\n|" + "---|"*len(head) + "\n")
        for r in rows: out.write("| " + " | ".join(map(str, r)) + " |\n")
        out.write("\n")
        print(title, len(rows), rows[:4])
