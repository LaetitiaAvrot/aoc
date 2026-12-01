# Advent of Code in SQL

My [Advent of Code](https://adventofcode.com) solutions, in PostgreSQL SQL
only, run with psql. Postgres is built from source by
[pgBuilder](https://github.com/LaetitiaAvrot/pgBuilder), included as a git
submodule.

## Setup

You need Docker with Compose and a PostgreSQL checkout, by default in
`../postgresql`.

```sh
git clone --recurse-submodules https://github.com/LaetitiaAvrot/adventofcode-sql.git
cd adventofcode-sql
make up        # build Postgres from the checkout and start it
```

To use a checkout somewhere else, put `PGSRC = /path/to/postgresql` in a
`config.mk` file. It is not committed.

## Most useful commands

Run `make` to list every command. `Y` defaults to the current year and `D`
to today, so in December `make new` and `make day` need no arguments.

| Command | What it does |
| --- | --- |
| `make new` | Create today's folder from `template.sql`. |
| `make day INPUT=example` | Run today's solution on `example.csv`, then stay in psql. |
| `make day INPUT=full` | Same on `full.csv`, your puzzle input. |
| `make day` | Same on the input used last time. |
| `make run INPUT=full` | Run today's solution and exit, without psql. |
| `make day Y=2022 D=9` | Work on an older day. |
| `make psql` | Open psql from the repo root. |
| `make up` | Rebuild Postgres after changing the checkout. |
| `make reset` | Remove the container and its data. |

`make day` and `make run` print which input is used before and after the
results: green for `FULL.CSV`, yellow for `EXAMPLE.CSV`, red for anything
else. Check it is green before submitting an answer.

## A typical day

```sh
make new                     # creates the folder and solution.sql
# paste the example in example.csv and your input in full.csv
make day INPUT=example       # loads the data and leaves you in psql
```

In psql, the day's schema is already the `search_path`, so you can query
`input` right away and build the query step by step. Copy what works into
`solution.sql`, then reload it without leaving psql:

```
\i solution.sql
```

If the script fails, psql stops at the error and you keep the prompt. When
the example gives the right answer, `\q` and run on your input:

```sh
make day INPUT=full
```

psql history is kept in `.psql_history`, ignored by git, so it survives
container restarts.

## Layout

```
2025/01/solution.sql   one folder per day
2025/01/example.csv    example from the puzzle
2025/01/full.csv       your puzzle input
2025/01/input.csv      symlink to the one to use, set by INPUT
template.sql           starting point for a new day
compose.aoc.yaml       mounts this repo in the pgBuilder container
pgBuilder/             submodule
```

Solutions load their data with `\copy input from 'input.csv'`, relative to
the day folder, where `make day` and `make run` start psql. Since 2025, each day uses its
own schema named after the year and day (`aoc_2025_01`), so every script
can be rerun, and you can work on a new day while keeping the previous ones.

## Puzzle inputs

The inputs are not in this repo. The Advent of Code author
[asks people not to share them](https://adventofcode.com/about), so all
`.csv` files are ignored by git. To run a solution, paste your own input
in `full.csv`.

## Updating pgBuilder

```sh
make update-builder
git commit pgBuilder -m "Update pgBuilder"
```

## License

[PostgreSQL License](LICENSE).
