/* Use psql, the best Postgres client in the world */
\set ON_ERROR_STOP on

/* Making the script idempotent */
drop schema if exists aoc_2025_01 cascade;
create schema aoc_2025_01;
set search_path to 'aoc_2025_01';

/* Insert data into table */
create table input (
  id integer generated always as identity primary key,
  data text not null,
  processed bigint generated always as (
    (regexp_replace(data, 'L|R', ''))::bigint
  )
);

\copy input(data) from 'input.csv';

/* Part 1 */
with recursive dial(id, data, processed, dial) as
(
  select id,
    data,
    processed,
    /* check if we go left (-) or right (+) */
    case when substring(data from 1 for 1) = 'L'
      then
        case when mod(50 - processed,100) < 0
          then 100 + mod(50 - processed, 100)
          else mod(50 - processed, 100)
        end
      else
        case when 50 + processed > 99
          then mod(50 + processed, 100)
          else 50 + processed
        end
    end as dial
  from input
  where id = 1
  union all
  select input.id, input.data, input.processed,
    case when substring(input.data from 1 for 1) = 'L'
      then
        case when mod(dial - input.processed, 100) < 0
          then 100 + mod(dial - input.processed, 100)
          else mod(dial - input.processed, 100)
        end
      else
        case when dial + input.processed > 99
          then mod(dial + input.processed, 100)
          else dial + input.processed
        end
    end as dial
  from dial
    inner join input on input.id = dial.id + 1
)
select count(*) as "StarOne"
from dial
where dial = 0
;

/* Part 2 */
with recursive dial(id, data, processed, dial, zeros) as
(
  select id,
    data,
    processed,
    /* check if we go left (-) or right (+) */
    case when substring(data from 1 for 1) = 'L'
      then
        case when mod(50 - processed,100) < 0
          then 100 + mod(50 - processed, 100)
          else mod(50 - processed, 100)
        end
      else
        case when 50 + processed > 99
          then mod(50 + processed, 100)
          else 50 + processed
        end
    end as dial,
    /* check if we passed the zero */
    case when substring(data from 1 for 1) = 'L'
      then
        case when 50 - processed < 0
          then abs((50 - processed) / 100) + 1
          else abs((50 - processed) / 100)
        end
      else case when (50 + processed) / 100 <> 0
        then (50 + processed) / 100
        else 1
      end
    end as zeros
  from input
  where id = 1
  union all
  select input.id, input.data, input.processed,
    case when substring(input.data from 1 for 1) = 'L'
      then
        case when mod(dial - input.processed, 100) < 0
          then 100 + mod(dial - input.processed, 100)
          else mod(dial - input.processed, 100)
        end
      else
        case when dial + input.processed > 99
          then mod(dial + input.processed, 100)
          else dial + input.processed
        end
    end as dial,
    /* check if we passed the zero */
    case when substring(input.data from 1 for 1) = 'L'
      then
        case when dial - input.processed < 0
            then abs((dial - input.processed) / 100)
          when dial - input.processed > 0
            then 0
          else  1
        end
      else case when (dial + input.processed) / 100 <> 0
        then (dial + input.processed) / 100
        else 1
      end
    end as zeros
  from dial
    inner join input on input.id = dial.id + 1
)
select sum(zeros) as "StarTwo"
from dial
;
