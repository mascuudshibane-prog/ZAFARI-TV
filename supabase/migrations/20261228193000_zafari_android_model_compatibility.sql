-- ZAFARI TV Android model compatibility migration
alter table public.profiles
  add column if not exists user_id uuid,
  add column if not exists full_name text not null default '',
  add column if not exists email text not null default '',
  add column if not exists email_verified boolean not null default false,
  add column if not exists account_status text not null default 'ACTIVE',
  add column if not exists notifications_enabled boolean not null default true,
  add column if not exists live_alerts_enabled boolean not null default true,
  add column if not exists upcoming_alerts_enabled boolean not null default true,
  add column if not exists favorite_team_ids text[] not null default '{}',
  add column if not exists favorite_competition_ids text[] not null default '{}';
alter table public.teams
  add column if not exists stadium text,
  add column if not exists primary_color_hex text not null default '#D91424',
  add column if not exists secondary_color_hex text not null default '#15151B',
  add column if not exists active boolean not null default true;
alter table public.competitions
  add column if not exists short_name text not null default '',
  add column if not exists category text not null default '',
  add column if not exists season text not null default '2026/27',
  add column if not exists featured boolean not null default false,
  add column if not exists active boolean not null default true;
alter table public.matches
  add column if not exists competition_name text not null default '',
  add column if not exists competition_category text not null default '',
  add column if not exists home_team_name text not null default '',
  add column if not exists home_team_short text not null default '',
  add column if not exists home_logo_url text,
  add column if not exists home_color_hex text not null default '#D91424',
  add column if not exists away_team_name text not null default '',
  add column if not exists away_team_short text not null default '',
  add column if not exists away_logo_url text,
  add column if not exists away_color_hex text not null default '#2B2B36',
  add column if not exists stadium text not null default '',
  add column if not exists match_date_text text not null default '',
  add column if not exists kickoff_time_text text not null default '',
  add column if not exists kickoff_epoch_millis bigint not null default 0,
  add column if not exists duration_minutes integer not null default 110,
  add column if not exists match_minute text not null default '',
  add column if not exists stream_available boolean not null default false,
  add column if not exists enabled boolean not null default true,
  add column if not exists featured boolean not null default false;
alter table public.streams
  add column if not exists authorized boolean not null default false,
  add column if not exists fallback_message text not null default 'Live stream will be available soon.',
  add column if not exists updated_by_uid uuid;
alter table public.notifications
  add column if not exists type text not null default 'COMPETITION',
  add column if not exists competition_id uuid,
  add column if not exists target_scope text not null default 'ALL',
  add column if not exists updated_at timestamptz not null default now();
alter table public.favorites
  add column if not exists target_type text not null default 'TEAM',
  add column if not exists target_id text not null default '',
  add column if not exists target_name text not null default '';
create table if not exists public.admin_settings (
  id text primary key,
  fixtures_api_base_url text,
  live_scores_api_base_url text,
  stats_api_base_url text,
  teams_api_base_url text,
  competitions_api_base_url text,
  notifications_api_base_url text,
  fixtures_api_configured boolean not null default false,
  live_scores_api_configured boolean not null default false,
  stats_api_configured boolean not null default false,
  teams_api_configured boolean not null default false,
  competitions_api_configured boolean not null default false,
  notifications_api_configured boolean not null default false,
  push_notifications_enabled boolean not null default false,
  maintenance_mode boolean not null default false,
  platform_tagline text not null default 'Somali Football Live',
  updated_at timestamptz not null default now()
);
alter table public.admin_audit_logs
  add column if not exists actor_email text not null default '',
  add column if not exists summary text not null default '';
create index if not exists matches_kickoff_epoch_idx on public.matches(kickoff_epoch_millis);
create index if not exists matches_enabled_status_idx on public.matches(enabled, status);
create index if not exists notifications_user_created_idx on public.notifications(user_id, created_at desc);
create index if not exists favorites_target_idx on public.favorites(target_type, target_id);
insert into public.competitions (name, slug, description, region, is_active, sort_order, short_name, category, season, featured, active)
values
('Somali Premier League','somali-premier-league','Top-flight football division in Somalia.','Somalia',true,1,'SPL','Somali Premier League','2026/27',true,true),
('Mogadishu District Football','mogadishu-district','Inter-district football across Mogadishu.','Mogadishu',true,2,'MDF','Mogadishu District Football','2026/27',true,true),
('Mogadishu Regional Competitions','mogadishu-regional','Regional cups and youth championships.','Benadir / Mogadishu',true,3,'MRC','Mogadishu Regional Competitions','2026/27',false,true),
('Somali National League','somali-national-league','National league competitions.','Somalia',true,4,'SNL','Somali National League','2026/27',false,true),
('Somali Cup','somali-cup','National knockout football cup.','Somalia',true,5,'SC','Somali Cup','2026/27',true,true),
('Regional Football Competitions','regional-football','Regional championship football.','Somalia',true,6,'RFC','Regional Football Competitions','2026/27',false,true),
('National Team Matches','national-team','Somalia national team fixtures.','International',true,7,'OCEAN STARS','National Team Matches','2026/27',true,true),
('Friendly Matches','friendly-matches','Club and national friendly fixtures.','Somalia',true,8,'FRI','Friendly Matches','2026/27',false,true),
('Other Somali Football Competitions','other-somali','Additional community and special tournaments.','Somalia',true,9,'OTHER','Other Somali Football Competitions','2026/27',false,true)
on conflict (slug) do update set short_name=excluded.short_name, category=excluded.category, season=excluded.season, featured=excluded.featured, active=excluded.active, updated_at=now();
insert into public.admin_settings (id) values ('main') on conflict (id) do nothing;
