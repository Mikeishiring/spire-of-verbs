-- Spire of Verbs: High Scores & Live Leaderboard
-- Hosted in the mikeshiring.com Supabase project (cdjfiwdathvenufjnotm)

create table if not exists public.spire_of_verbs_scores (
  id uuid primary key default gen_random_uuid(),
  player_id uuid not null,
  player_name text not null,
  mode text not null,
  score integer not null,
  floors_cleared integer not null,
  outcome text not null,
  hp_remaining integer not null,
  exact_hits integer not null default 0,
  total_rounds integer not null default 0,
  seed text not null,
  summary_emoji text not null default '',
  created_at timestamptz not null default now()
);

do $$
begin
  if not exists (
    select 1 from pg_constraint
    where conname = 'spire_scores_player_name_len'
      and conrelid = 'public.spire_of_verbs_scores'::regclass
  ) then
    alter table public.spire_of_verbs_scores
      add constraint spire_scores_player_name_len
      check (char_length(btrim(player_name)) between 1 and 24);
  end if;

  if not exists (
    select 1 from pg_constraint
    where conname = 'spire_scores_mode_valid'
      and conrelid = 'public.spire_of_verbs_scores'::regclass
  ) then
    alter table public.spire_of_verbs_scores
      add constraint spire_scores_mode_valid
      check (mode in ('spire', 'level1', 'level2', 'houses'));
  end if;

  if not exists (
    select 1 from pg_constraint
    where conname = 'spire_scores_outcome_valid'
      and conrelid = 'public.spire_of_verbs_scores'::regclass
  ) then
    alter table public.spire_of_verbs_scores
      add constraint spire_scores_outcome_valid
      check (outcome in ('victory', 'defeat', 'banked'));
  end if;

  if not exists (
    select 1 from pg_constraint
    where conname = 'spire_scores_score_bounds'
      and conrelid = 'public.spire_of_verbs_scores'::regclass
  ) then
    alter table public.spire_of_verbs_scores
      add constraint spire_scores_score_bounds
      check (
        score >= 0
        and score <= 100000
        and (mode <> 'spire' or score <= 4050)
      );
  end if;

  if not exists (
    select 1 from pg_constraint
    where conname = 'spire_scores_floors_bounds'
      and conrelid = 'public.spire_of_verbs_scores'::regclass
  ) then
    alter table public.spire_of_verbs_scores
      add constraint spire_scores_floors_bounds
      check (
        floors_cleared >= 0
        and floors_cleared <= 100
        and (mode <> 'spire' or floors_cleared <= 3)
      );
  end if;

  if not exists (
    select 1 from pg_constraint
    where conname = 'spire_scores_hp_bounds'
      and conrelid = 'public.spire_of_verbs_scores'::regclass
  ) then
    alter table public.spire_of_verbs_scores
      add constraint spire_scores_hp_bounds
      check (hp_remaining >= 0 and hp_remaining <= 5);
  end if;

  if not exists (
    select 1 from pg_constraint
    where conname = 'spire_scores_rounds_bounds'
      and conrelid = 'public.spire_of_verbs_scores'::regclass
  ) then
    alter table public.spire_of_verbs_scores
      add constraint spire_scores_rounds_bounds
      check (
        exact_hits >= 0
        and total_rounds >= 0
        and exact_hits <= total_rounds
        and total_rounds <= 600
      );
  end if;

  if not exists (
    select 1 from pg_constraint
    where conname = 'spire_scores_seed_valid'
      and conrelid = 'public.spire_of_verbs_scores'::regclass
  ) then
    alter table public.spire_of_verbs_scores
      add constraint spire_scores_seed_valid
      check (char_length(seed) between 1 and 8 and seed ~ '^[A-Z0-9]+$');
  end if;

  if not exists (
    select 1 from pg_constraint
    where conname = 'spire_scores_emoji_len'
      and conrelid = 'public.spire_of_verbs_scores'::regclass
  ) then
    alter table public.spire_of_verbs_scores
      add constraint spire_scores_emoji_len
      check (char_length(summary_emoji) <= 120);
  end if;
end $$;

create index if not exists idx_spire_scores_mode_rank
  on public.spire_of_verbs_scores (mode, score desc, floors_cleared desc, hp_remaining desc, created_at asc);

create index if not exists idx_spire_scores_player_mode
  on public.spire_of_verbs_scores (player_id, mode, created_at desc);

-- Enable Row Level Security
alter table public.spire_of_verbs_scores enable row level security;

drop policy if exists spire_scores_public_select on public.spire_of_verbs_scores;
create policy spire_scores_public_select
  on public.spire_of_verbs_scores
  for select
  to anon, authenticated
  using (true);

drop policy if exists spire_scores_public_insert on public.spire_of_verbs_scores;
create policy spire_scores_public_insert
  on public.spire_of_verbs_scores
  for insert
  to anon, authenticated
  with check (
    char_length(btrim(player_name)) between 1 and 24
    and mode in ('spire', 'level1', 'level2', 'houses')
    and outcome in ('victory', 'defeat', 'banked')
    and score >= 0
    and score <= 100000
    and (mode <> 'spire' or score <= 4050)
    and floors_cleared >= 0
    and (mode <> 'spire' or floors_cleared <= 3)
    and hp_remaining between 0 and 5
  );

-- Explicit Data API privileges (append-only for public clients: no update or delete)
grant usage on schema public to anon, authenticated;
revoke all on public.spire_of_verbs_scores from anon, authenticated;
grant select, insert on public.spire_of_verbs_scores to anon, authenticated;

-- Deduplicated leaderboard view: one best run per player per mode, displaying their latest handle
create or replace view public.spire_of_verbs_leaderboard
with (security_invoker = true) as
with best_runs as (
  select distinct on (mode, player_id)
    id,
    player_id,
    btrim(player_name) as best_run_name,
    mode,
    score,
    floors_cleared,
    outcome,
    hp_remaining,
    exact_hits,
    total_rounds,
    seed,
    summary_emoji,
    created_at
  from public.spire_of_verbs_scores
  order by mode, player_id, score desc, floors_cleared desc, hp_remaining desc, created_at asc
),
latest_names as (
  select distinct on (player_id)
    player_id,
    btrim(player_name) as player_name
  from public.spire_of_verbs_scores
  order by player_id, created_at desc
),
run_counts as (
  select
    mode,
    player_id,
    count(*)::integer as runs_submitted
  from public.spire_of_verbs_scores
  group by mode, player_id
)
select
  row_number() over (
    partition by b.mode
    order by b.score desc, b.floors_cleared desc, b.hp_remaining desc, b.created_at asc
  )::integer as rank,
  b.id,
  b.player_id,
  coalesce(n.player_name, b.best_run_name) as player_name,
  b.mode,
  b.score,
  b.floors_cleared,
  b.outcome,
  b.hp_remaining,
  b.exact_hits,
  b.total_rounds,
  b.seed,
  b.summary_emoji,
  c.runs_submitted,
  b.created_at
from best_runs b
join latest_names n on n.player_id = b.player_id
join run_counts c on c.mode = b.mode and c.player_id = b.player_id;

grant select on public.spire_of_verbs_leaderboard to anon, authenticated;
