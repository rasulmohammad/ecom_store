# CSC 33600 Assignment 2 - E-commerce Clothing Store

This repo holds the SQL code for the database assignment. One file: `ecommerce_store.sql`.

---

## 1. What the pieces mean (plain explanation)

**SQL Server** is Microsoft's database program. It stores your data in tables and
enforces rules on that data. It runs as a background service; you talk to it by
sending SQL commands.

**SSMS (SQL Server Management Studio)** is the Windows app most people use to send
those commands and click around the database. It is Windows only. On your Mac you
will use **Azure Data Studio** instead, which does the same job. The database itself
runs inside **Docker** (a way to run the SQL Server service on your Mac without
installing Windows).

**A table** is a grid: columns are the fields, rows are the records.

**A constraint** is a rule the database refuses to break. If you try to insert data
that breaks a rule, the insert fails with an error. The assignment is really a tour
of the main constraint types:

| Constraint | What it does | Where in our code |
|---|---|---|
| PRIMARY KEY | One column that uniquely identifies each row | `Id`, `OrderId`, `OrderItemId` |
| UNIQUE | No two rows share this value | `Username` |
| NOT NULL | Value cannot be empty | `Password`, `ConfirmPassword` |
| CHECK (attribute) | A rule on one column | `Age BETWEEN 12 AND 100`, `Gender IN ('F','M')` |
| CHECK (tuple) | A rule comparing two columns in the same row | `Password = ConfirmPassword` |
| FOREIGN KEY | A column that must match a value in another table | `Orders.UserId`, `OrderItems.OrderId` |

**Foreign key actions** decide what happens to the child row when the parent changes:
- `ON DELETE SET NULL` (Orders): delete a User, and that user's orders stay but their
  `UserId` becomes empty.
- `ON UPDATE CASCADE` (OrderItems): change an Order's id, and the matching order items
  change to follow it automatically.

**Why three tables that point at each other:** this is the whole point of a relational
database. A User places Orders; each Order contains OrderItems. Instead of repeating
the user's name on every item, you link by id.

---

## 2. How the three tables fit the assignment

- **Table 1 `[User]`** - exactly the columns the assignment demands, with the tuple
  check that Password must equal ConfirmPassword. (`User` is a reserved word, so it is
  written `[User]` with brackets.)
- **Table 2 `Orders`** - our topic table, foreign key to `[User]`, `ON DELETE SET NULL`.
- **Table 3 `OrderItems`** - our topic table, foreign key to `Orders`, `ON UPDATE CASCADE`.

Note: the id columns are plain integers (not auto-numbered). This is on purpose so you
can delete and update id values by hand for the Section 4 tests.

---

## 3. Running it on your Mac (Docker + Azure Data Studio)

**Step 1 - Install Docker Desktop.** Download from docker.com, open it, let it start.

**Step 2 - Start SQL Server.** Open Terminal and run (pick your own strong password,
keep the quotes). The `--platform linux/amd64` flag is required on Apple Silicon Macs,
because the SQL Server image is built for Intel chips and runs under emulation:

```bash
docker run -e "ACCEPT_EULA=Y" -e "MSSQL_SA_PASSWORD=YourStrong!Pass1" \
  -p 1433:1433 --name sqlserver \
  --platform linux/amd64 \
  -d mcr.microsoft.com/mssql/server:2022-latest
```

In Docker Desktop, go to Settings > General and turn on "Use Rosetta for x86/amd64
emulation" if it is there. It makes the emulated SQL Server noticeably faster.

Check it is running:

```bash
docker ps
```

**Step 3 - Use the MSSQL extension for VS Code.** (Azure Data Studio was retired in
Feb 2026; this is Microsoft's current tool.) Install the extension, then click the
**SQL Server** icon in the left bar, **Add Connection**:
- Server: `localhost`
- Authentication: `SQL Login`
- User name: `sa`
- Password: the one you set above
- Trust server certificate: yes / checked

**Step 4 - Run the script.** Open `ecommerce_store.sql` in VS Code. Run
Section 1 and 2 first (they succeed). Then run each Section 3 statement one at a time
to see the errors. Then Section 4.

If a later run complains the database is in use, that is the drop-and-recreate at the
top; it is handled, just re-run from the top.

---

## 4. Screenshots to capture for the report (Part 2)

The report needs proof the database is real and the rules work. Grab these:

1. The three tables in the left sidebar expanded, showing their columns (this is the
   "Table Designer / columns" screenshot the assignment asks for).
2. `SELECT *` results for each of the three tables (the valid data).
3. Each of the four Section 3 errors (age, gender, duplicate username, password
   mismatch).
4. The Section 4 results: Orders showing `UserId` become NULL after the delete, and
   OrderItems showing the OrderId cascade after the update.

---

## 5. Work split

- **You:** run the database, capture the screenshots in Section 4 above, hand off this
  SQL file + the screenshots.
- **Partner:** writes the report prose (description of the database, why this topic,
  its usefulness) and assembles the document, pasting in your SQL and screenshots.

The report cannot be finished until the code is run, so your part comes first.
