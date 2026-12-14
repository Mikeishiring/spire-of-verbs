-- Each ranked climb can have several saved checkpoints. Legacy rows keep their own IDs.
alter table public.spire_of_verbs_scores
  add column run_id uuid,
  drop constraint spire_scores_score_bounds,
  drop constraint spire_scores_floors_bounds,
  add constraint spire_scores_score_bounds check (
    score between 0 and 100000 and (mode <> 'spire' or score <= 8850)
  ),
  add constraint spire_scores_floors_bounds check (
    floors_cleared between 0 and 100 and (mode <> 'spire' or floors_cleared <= 10)
  );

-- Keep the existing insert-only access, identity checks and separate practice modes.
alter policy spire_scores_public_insert on public.spire_of_verbs_scores
  with check (
    char_length(btrim(player_name)) between 1 and 24
    and mode in ('spire', 'level1', 'level2', 'houses')
    and outcome in ('victory', 'defeat', 'banked', 'profile')
    and (outcome <> 'profile' or score = 0)
    and score >= 0
    and score <= 100000
    and (mode <> 'spire' or score <= 8850)
    and floors_cleared >= 0
    and (mode <> 'spire' or floors_cleared <= 10)
    and hp_remaining between 0 and 5
    and char_length(avatar_url) <= 500
    and (
      avatar_url = ''
      or avatar_url ~ '^https://(cdjfiwdathvenufjnotm\.supabase\.co/storage/v1/object/public/spire-avatars/|unavatar\.io/x/|pbs\.twimg\.com/)'
    )
    and (twitter_handle = '' or twitter_handle ~ '^[A-Za-z0-9_]{1,15}$')
  );

-- Rank the best cumulative score. Never add a checkpoint to a later total.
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
  where outcome <> 'profile'
  order by mode, player_id, score desc, floors_cleared desc, hp_remaining desc, created_at asc
),
latest_names as (
  select distinct on (player_id)
    player_id,
    btrim(player_name) as player_name
  from public.spire_of_verbs_scores
  order by player_id, created_at desc
),
latest_avatars as (
  select distinct on (player_id)
    player_id,
    avatar_url
  from public.spire_of_verbs_scores
  where avatar_url <> ''
  order by player_id, created_at desc
),
latest_handles as (
  select distinct on (player_id)
    player_id,
    twitter_handle
  from public.spire_of_verbs_scores
  where twitter_handle <> ''
  order by player_id, created_at desc
),
run_counts as (
  select
    mode,
    player_id,
    count(distinct coalesce(run_id, id))::integer as runs_submitted
  from public.spire_of_verbs_scores
  where outcome <> 'profile'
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
  coalesce(a.avatar_url, '') as avatar_url,
  coalesce(h.twitter_handle, '') as twitter_handle,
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
left join latest_avatars a on a.player_id = b.player_id
left join latest_handles h on h.player_id = b.player_id
join run_counts c on c.mode = b.mode and c.player_id = b.player_id;
