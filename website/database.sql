-- What the website (zeebahealth.com) needs in the database.
-- Copied from the live London Supabase project on 30 Nov 2026. These objects were made by hand in
-- Supabase, not by the server's Alembic migrations, so this file is the only written copy.
--
-- The website calls the functions below directly with the Supabase publishable key:
--   POST https://<project>.supabase.co/rest/v1/rpc/join_waitlist_v2
--   POST https://<project>.supabase.co/rest/v1/rpc/submit_research_response
-- Both tables have row level security on and no policies, so the public key cannot read or write
-- them except through these functions.

create table if not exists public.waitlist (
  id bigint generated always as identity primary key,
  email text not null,
  name text,
  source text not null default 'form',
  created_at timestamptz not null default now(),
  email_consent boolean,
  consent_version text,
  consent_at timestamptz
);
create unique index if not exists waitlist_email_unique on public.waitlist (lower(email));
alter table public.waitlist enable row level security;

create table if not exists public.research_responses (
  id bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  source text not null default 'web',
  consent_version text,
  answers jsonb not null
);
alter table public.research_responses enable row level security;

-- Older sign-up function, kept for old copies of the page.
create or replace function public.join_waitlist(p_email text, p_name text default null, p_source text default null)
 returns void
 language sql
 security definer
 set search_path to ''
as $function$
  insert into public.waitlist (email, name, source)
  values (
    lower(trim(p_email)),
    nullif(trim(p_name), ''),
    coalesce(nullif(left(regexp_replace(lower(coalesce(p_source, '')), '[^a-z0-9_.-]', '', 'g'), 40), ''), 'form')
  )
  on conflict (lower(email)) do nothing;
$function$;

-- Current sign-up function: refuses without consent to email.
create or replace function public.join_waitlist_v2(p_email text, p_name text default null, p_source text default null, p_email_consent boolean default false, p_consent_version text default null)
 returns void
 language plpgsql
 security definer
 set search_path to ''
as $function$
begin
  if p_email is null or length(p_email) > 254 or p_email !~ '^[^\s@]+@[^\s@]+\.[^\s@]+$' then
    raise exception 'invalid email';
  end if;
  if not coalesce(p_email_consent, false) then
    raise exception 'consent required';
  end if;
  insert into public.waitlist (email, name, source, email_consent, consent_version, consent_at)
  values (
    lower(trim(p_email)),
    nullif(left(trim(coalesce(p_name, '')), 100), ''),
    coalesce(nullif(left(regexp_replace(lower(coalesce(p_source, '')), '[^a-z0-9_.-]', '', 'g'), 40), ''), 'form'),
    true,
    left(p_consent_version, 40),
    now()
  )
  on conflict (lower(email)) do update
    set email_consent = true,
        consent_version = excluded.consent_version,
        consent_at = excluded.consent_at;
end;
$function$;

-- Anonymous research answers from the web evidence-report flow.
create or replace function public.submit_research_response(p_answers jsonb, p_source text default null, p_consent_version text default null)
 returns void
 language plpgsql
 security definer
 set search_path to ''
as $function$
begin
  if p_answers is null or jsonb_typeof(p_answers) <> 'object' or pg_column_size(p_answers) >= 8000 then
    raise exception 'invalid answers';
  end if;
  insert into public.research_responses (answers, source, consent_version)
  values (
    p_answers,
    coalesce(nullif(left(regexp_replace(lower(coalesce(p_source, '')), '[^a-z0-9_.-]', '', 'g'), 40), ''), 'web'),
    left(p_consent_version, 40)
  );
end;
$function$;

grant execute on function public.join_waitlist(text, text, text) to anon, authenticated;
grant execute on function public.join_waitlist_v2(text, text, text, boolean, text) to anon, authenticated;
grant execute on function public.submit_research_response(jsonb, text, text) to anon, authenticated;
