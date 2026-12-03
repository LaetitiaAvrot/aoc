/* Use psql, the best Postgres client in the world */
\set ON_ERROR_STOP on

/* Making the script idempotent */
drop schema if exists aoc_2026_03 cascade;
create schema aoc_2026_03;
set search_path to 'aoc_2026_03';

/* Insert data into table */
create table input (
  id integer generated always as identity primary key,
  data text not null
);

\copy input(data) from 'input.csv';

/* Let's create the engine map in a map table with coordinates */
create table map(
  x integer,
  y integer,
  value char(1)
);

insert into map (
  select x, id, value
  from input
    left join lateral unnest(regexp_split_to_array(data,'')) with ordinality as t(value,x) on true
);

create or replace function countSquares(squareSize integer) returns integer as
$countSquares$
  select count(*)
  from map as upLeft
  where upLeft.value = '#'
    /* First let's check we have trees on each corner */
    and exists(
      select 1
      from map as upRight
      where upLeft.y = upRight.y
        and upLeft.x + squareSize = upRight.x
        and upLeft.value = upRight.value)
    and exists(
      select 1
      from map as downRight
      where upLeft.x = downRight.x
        and upLeft.y + squareSize = downRight.y
        and upLeft.value = downRight.value)
    and exists(
      select 1
      from map as downLeft
      where upLeft.x + squareSize = downLeft.x
        and upLeft.y + squareSize = downLeft.y
        and upLeft.value = downLeft.value)
$countSquares$
language sql;

with maxValues(X) as (
  select max(x)
  from map
),
squares(n) as (
  select countSquares(squareSize)
  from maxValues,
    generate_series(1, x) as squareSize
)
select sum(n)
from squares
;

-- 556 too high
