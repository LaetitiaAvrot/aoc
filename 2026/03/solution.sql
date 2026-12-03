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
      from map as downLeft
      where upLeft.x = downLeft.x
        and upLeft.y + squareSize = downLeft.y
        and upLeft.value = downLeft.value)
    and exists(
      select 1
      from map as downRight
      where upLeft.x + squareSize = downRight.x
        and upLeft.y + squareSize = downRight.y
        and upLeft.value = downRight.value)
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
select sum(n) as starOne
from squares
;

create or replace function countRotatedSquares(squareSize integer, rotation integer)
returns integer as
$countRotatedSquares$
  select count(*)
  from map as upLeft
  where upLeft.value = '#'
    /* First let's check we have trees on each corner */
    and exists(
      select 1
      from map as upRight
      where upLeft.x + squareSize - rotation = upRight.x
        and upLeft.y + rotation = upRight.y
        and upLeft.value = upRight.value)
    and exists(
      select 1
      from map as downLeft
      where upLeft.x - rotation = downLeft.x
        and upLeft.y + squareSize - rotation = downLeft.y
        and upLeft.value = downLeft.value)
    and exists(
      select 1
      from map as downRight
      where upLeft.x + squareSize - 2*rotation = downRight.x
        and upLeft.y + squareSize = downRight.y
        and upLeft.value = downRight.value)
$countRotatedSquares$
language sql;

with maxValues(X) as (
  select max(x)
  from map
),
squares(squaresize, rotation, n) as (
  select squaresize, rotation, countRotatedSquares(squareSize, rotation)
  from maxValues,
    generate_series(1, x) as squareSize,
    generate_series(0, x-1) as rotation
  where squaresize > rotation
)
select sum(n) as starTwo
from squares
;


-- 283 too low
