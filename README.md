# bash-dbms

A command-line database management system built in pure Bash.
Built as part of the ITI Shell Scripting course.

## Overview

`bash-dbms` stores each database as a directory and each table as plain-text
files, and exposes everything through an interactive, menu-driven interface.

## Requirements

- Bash 4 or newer
- `sed`, `awk`, `cut`, `tput` (available on any standard Linux system)

## Getting Started

```bash
git clone https://github.com/Irenaeus-XVI/bash-dbms.git
cd bash-dbms
mkdir -p databases
chmod +x bin/dbms
./bin/dbms
```

## Features

### Main menu

- Create database
- List databases
- Connect to database
- Drop database
- SQL mode (type SQL commands instead of using the menus)
### Database menu

- Create table
- List tables
- Drop table
- Insert into table
- Select from table
- Delete from table (by primary key)
- Update table (by primary key)

### Rules enforced

- Names must start with a letter or underscore, then letters, digits or `_`.
- Supported types: `int` (non-negative numbers only) and `string`.
- Every table has exactly one primary key, and it must be unique.
- Values cannot be empty or contain `:` (the field separator).
- Dropping a database or a table asks for confirmation first.

## SQL Mode

Choose **SQL Mode** from the main menu to type SQL commands instead of using
the menus. Keywords are case-insensitive and a trailing `;` is optional.

```
SHOW DATABASES
CREATE DATABASE school
USE school
CREATE TABLE students (id int pk, name string, age int)
INSERT INTO students VALUES (1, ali, 20)
SELECT * FROM students WHERE name = ali
UPDATE students SET age = 21 WHERE id = 1
DELETE FROM students WHERE id = 1
DROP TABLE students
DROP DATABASE school
```

The same validation rules apply as in the menus (names, `int` and `string`
types, unique primary key). Limitations: values cannot contain spaces,
`SELECT` supports `*` only, `WHERE` takes one condition with `=`, and
`UPDATE` and `DELETE` require a `WHERE`. Type `exit` to leave SQL mode.

## Data Storage

```
databases/
└── ITI/                 <- a database (directory)
    ├── students.meta    <- table schema
    └── students.data    <- table rows
```

`students.meta` has one line per column, in the form `name:type:pk`
(the last field is empty for non-key columns):

```
id:int:pk
name:string:
age:int:
```

`students.data` has one row per line, with fields separated by `:`:

```
1:IRENAEUS:24
2:mona:21
```

## Screenshots

| Main menu | Database menu |
|-----------|---------------|
| ![Main menu](docs/screenshots/main-menu.png) | ![Database menu](docs/screenshots/db-menu.png) |

| Create table | Select from table |
|--------------|-------------------|
| ![Create table](docs/screenshots/create-table.png) | ![Select](docs/screenshots/select.png) |

| SQL mode |
|----------|
| ![SQL mode](docs/screenshots/sql-mode.png) |

## Project Structure

```
bin/dbms             entry point
lib/utils.sh         colors, messages, path helpers
lib/validation.sh    name, value and uniqueness checks
lib/database.sh      create, list, drop, connect database
lib/table.sh         create, list, drop table
lib/crud.sh          insert, select, delete, update
lib/db_menu.sh       menu shown after connecting
lib/main_menu.sh     top-level menu
databases/           user data (ignored by git)
```

## Documentation

See [docs/architecture.md](docs/architecture.md) for how the pieces fit together.

## License

MIT
