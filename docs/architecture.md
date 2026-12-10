# Architecture

How bash-dbms is organized and how its pieces work together.

## Startup Flow

`bin/dbms` is the only file you run. It does three things:

1. Computes `PROJECT_ROOT` from its own location, so the program works from any directory.
2. Defines `DB_ROOT` (`$PROJECT_ROOT/databases`) as a read-only variable.
3. Loads every file in `lib/` with `source`, then calls `main_menu`.

The load order matters: `lib/utils.sh` and `lib/validation.sh` come first because every other file calls their functions.

## Modules

| File | Responsibility |
|------|----------------|
| `lib/utils.sh` | Colors, `print_success/error/warning`, `pause`, and path helpers (`table_meta`, `table_data`, `table_exists`, `pk_position`) |
| `lib/validation.sh` | `is_valid_name`, `is_valid_int`, `is_valid_value`, `is_unique_in_column` |
| `lib/database.sh` | Create, list, drop and connect to a database |
| `lib/table.sh` | Create, list and drop a table |
| `lib/crud.sh` | Insert, select, delete and update rows |
| `lib/db_menu.sh` | Menu shown after connecting to a database |
| `lib/main_menu.sh` | Top-level menu shown at startup |

Each module only uses functions from files loaded before it.

## Navigation Flow

```
main_menu
 ├── Create / List / Drop Database
 └── Connect To Database  -> sets CURRENT_DB, calls db_menu
                              ├── Create / List / Drop Table
                              ├── Insert / Select / Delete / Update
                              └── Back to Main Menu  -> clears CURRENT_DB
```

Both menus use `select` for the options and `case` to run the matching function. `CURRENT_DB` is a global variable: every table helper reads it to know which database folder to work in.

## Data Model

```
databases/<db_name>/<table>.meta   schema, one line per column
databases/<db_name>/<table>.data   rows, one line per row
```

A `.meta` line is `name:type:pk` (the last field is empty for non-key columns). A `.data` line holds the values separated by `:`, in the same order as the `.meta` lines.

Example for a `students` table:

```
students.meta        students.data
id:int:pk            1:IRENAEUS:24
name:string:         2:mona:21
age:int:
```

## Insert Flow

`insert_into_table` shows how the modules cooperate:

1. Validates the table name (`is_valid_name`) and checks it exists (`table_exists`).
2. Reads the `.meta` file line by line to get each column's name, type and key.
3. For each column, prompts for a value, then checks it:
   - `is_valid_value`: not empty, no `:`
   - `is_valid_int`: if the type is `int`
   - `is_unique_in_column`: if the column is the primary key
4. If every check passes, appends the joined row to the `.data` file.

Any failed check prints an error and stops, so nothing is written.

## Design Decisions

- **Plain text storage**: easy to inspect with `cat` and to process with `awk` and `cut`.
- **`:` as separator**: simple to parse, so values containing `:` are rejected.
- **One primary key per table**: required at creation, and it is what `delete` and `update` use to find a row.
- **Safe rewrites**: `delete` and `update` write the result to a `.tmp` file and then `mv` it over the original, so a failure never leaves a half-written table.
- **`int` means non-negative**: only digits are accepted.
