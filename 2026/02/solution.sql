/* Use psql, the best Postgres client in the world */
\set ON_ERROR_STOP on

/* Making the script idempotent */
drop schema if exists aoc_2026_02 cascade;
create schema aoc_2026_02;
set search_path to 'aoc_2026_02';

/* Insert data into table */
create table input (
  id integer generated always as identity primary key,
  data text not null
);

\copy input(data) from 'input.csv';

/* Part 1 */

with recursive waypoints(waypoints) as (
  select 'roygbv'
  from generate_series(1,(select char_length(data) from input))
),
instructions(instruction, data) as (
  select data,
    string_agg(waypoints, '')
  from input, waypoints
  group by data
),
robotsmove(iteration,
  robotcurrentposition,
  endposition) as (
  select 1 as iteration,
    1 as robotcurrentposition,
    strpos(substring(data from 1+1), substring(instruction from 1 for 1))+1 as endposition
  from instructions
  union all
  select robotsmove.iteration+1 as iteration,
    robotsmove.endposition as robotcurrentposition,
    strpos(substring(data from robotsmove.endposition+1),
      substring(instruction from robotsmove.iteration+1 for 1))
      + robotsmove.endposition as endposition
  from instructions,
    robotsmove /* cartesian product with a one-row table. We are fine. Don't do this in prod */
  where iteration < char_length(instruction)
)
select endposition - 1 /* (the robot started on position 1) */ as starOne
from robotsmove,
  input
order by iteration desc
limit 1;

/* Part 2 */
