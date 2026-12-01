/* Use psql, the best Postgres client in the world */
\set ON_ERROR_STOP on

/* Making the script idempotent */
drop schema if exists aoc_2026_01 cascade;
create schema aoc_2026_01;
set search_path to 'aoc_2026_01';

/* Insert data into table */
create table input (
  id integer generated always as identity primary key,
  data text not null
);

\copy input(data) from 'input.csv';

/* Part 1 */
With winners(data, c) as (
  select data, count(*)
  from input
  group by data
  order by count(*) desc
  limit 3
)
select $$select $$ ||
  string_agg(data, '*') ||
  $$ as starOne$$
from winners
\gexec

/* Part 2 */
With winners(data, c) as (
  select data, count(*)
  from input
  group by data
  order by count(*)
  limit 3
)
select $$select $$ ||
  string_agg(data, '*') ||
  $$ as starTwo$$
from winners
\gexec
