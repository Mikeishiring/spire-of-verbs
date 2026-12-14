-- Spire of Verbs: Avatar Uploads (Supabase Storage) & Player PFP Columns
-- Hosted in the mikeshiring.com Supabase project (cdjfiwdathvenufjnotm)

-- 1. Public Storage bucket for player avatars / PFP screenshots (2 MB max, images only)
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'spire-avatars',
  'spire-avatars',
  true,
  2097152,
  array['image/webp', 'image/png', 'image/jpeg', 'image/gif']
)
on conflict (id) do update
set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

-- Append-only public storage policies for spire-avatars (no public overwrite/delete)
drop policy if exists spire_avatars_public_read on storage.objects;
create policy spire_avatars_public_read
  on storage.objects
  for select
  to anon, authenticated
  using (bucket_id = 'spire-avatars');

drop policy if exists spire_avatars_public_upload on storage.objects;
create policy spire_avatars_public_upload
  on storage.objects
  for insert
  to anon, authenticated
  with check (
    bucket_id = 'spire-avatars'
    and (storage.foldername(name))[1] ~ '^[0-9a-f]{8}-[0-9a-f]{4}-[1-5][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$'
  );

-- 2. Add avatar_url and twitter_handle to spire_of_verbs_scores + allow profile sync rows
alter table public.spire_of_verbs_scores
  add column if not exists avatar_url text not null default '',
  add column if not exists twitter_handle text not null default '';

alter table public.spire_of_verbs_scores
  drop constraint if exists spire_scores_outcome_valid;
alter table public.spire_of_verbs_scores
  add constraint spire_scores_outcome_valid
  check (
    outcome in ('victory', 'defeat', 'banked', 'profile')
    and (outcome <> 'profile' or score = 0)
  );

do $$
begin
  if not exists (
    select 1 from pg_constraint
    where conname = 'spire_scores_avatar_url_valid'
      and conrelid = 'public.spire_of_verbs_scores'::regclass
  ) then
    alter table public.spire_of_verbs_scores
      add constraint spire_scores_avatar_url_valid
      check (
        char_length(avatar_url) <= 500
        and (
          avatar_url = ''
          or avatar_url ~ '^https://(cdjfiwdathvenufjnotm\.supabase\.co/storage/v1/object/public/spire-avatars/|unavatar\.io/x/|pbs\.twimg\.com/)'
        )
      );
  end if;

  if not exists (
    select 1 from pg_constraint
    where conname = 'spire_scores_twitter_handle_valid'
      and conrelid = 'public.spire_of_verbs_scores'::regclass
  ) then
    alter table public.spire_of_verbs_scores
      add constraint spire_scores_twitter_handle_valid
      check (
        char_length(twitter_handle) <= 32
        and (twitter_handle = '' or twitter_handle ~ '^[A-Za-z0-9_]{1,15}$')
      );
  end if;
end $$;

-- Update INSERT RLS policy to include profile outcome and avatar/handle checks
drop policy if exists spire_scores_public_insert on public.spire_of_verbs_scores;
create policy spire_scores_public_insert
  on public.spire_of_verbs_scores
  for insert
  to anon, authenticated
  with check (
    char_length(btrim(player_name)) between 1 and 24
    and mode in ('spire', 'level1', 'level2', 'houses')
    and outcome in ('victory', 'defeat', 'banked', 'profile')
    and (outcome <> 'profile' or score = 0)
    and score >= 0
    and score <= 100000
    and (mode <> 'spire' or score <= 4050)
    and floors_cleared >= 0
    and (mode <> 'spire' or floors_cleared <= 3)
    and hp_remaining between 0 and 5
    and char_length(avatar_url) <= 500
    and (
      avatar_url = ''
      or avatar_url ~ '^https://(cdjfiwdathvenufjnotm\.supabase\.co/storage/v1/object/public/spire-avatars/|unavatar\.io/x/|pbs\.twimg\.com/)'
    )
    and (twitter_handle = '' or twitter_handle ~ '^[A-Za-z0-9_]{1,15}$')
  );

-- 3. Upgrade leaderboard view to expose latest avatar_url & twitter_handle while ignoring 'profile' rows in scoring/run counts
drop view if exists public.spire_of_verbs_leaderboard;
create view public.spire_of_verbs_leaderboard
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
    count(*)::integer as runs_submitted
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

grant select on public.spire_of_verbs_leaderboard to anon, authenticated;
