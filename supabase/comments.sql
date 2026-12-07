-- Reader comments for the essays. Run this once in the Supabase SQL editor (Dashboard → SQL Editor → New query).
-- It is safe to run again: nothing is dropped.
--
-- The site never touches the table directly. It calls the two functions at the bottom, which are the only
-- things a visitor is allowed to use. To remove a comment, open Table Editor → comments and either delete
-- the row or tick `hidden`.

create table if not exists public.comments (
  id uuid primary key default gen_random_uuid(),
  slug text not null check (slug ~ '^[a-z0-9][a-z0-9/_-]{0,119}$'),
  name text not null check (char_length(name) between 1 and 40),
  body text not null check (char_length(body) between 1 and 2000),
  created_at timestamptz not null default now(),
  hidden boolean not null default false,
  -- A one-way fingerprint of the sender's address, used only to slow down repeat posting. Never sent to the site.
  ip_hash text
);

create index if not exists comments_slug_idx on public.comments (slug, created_at);
create index if not exists comments_created_idx on public.comments (created_at);

-- Row level security with no policies: visitors cannot read or write the table itself.
alter table public.comments enable row level security;
revoke all on table public.comments from anon, authenticated;

-- Read the visible comments on one essay, oldest first.
create or replace function public.get_comments(p_slug text)
returns table (id uuid, name text, body text, created_at timestamptz)
language sql
stable
security definer
set search_path = ''
as $$
  select c.id, c.name, c.body, c.created_at
  from public.comments c
  where c.slug = p_slug and not c.hidden
  order by c.created_at asc
  limit 500;
$$;

-- Post a comment. Messages raised here are shown to the reader as written.
create or replace function public.add_comment(p_slug text, p_name text, p_body text, p_website text default '')
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_name text := btrim(regexp_replace(coalesce(p_name, ''), '\s+', ' ', 'g'));
  v_body text := btrim(coalesce(p_body, ''), E' \t\r\n');
  v_ip text := btrim(split_part(coalesce(nullif(current_setting('request.headers', true), '')::json ->> 'x-forwarded-for', ''), ',', 1));
  v_hash text;
  v_row public.comments;
begin
  -- The form has a field people cannot see. Only bots fill it in, and they get a fake success.
  if coalesce(p_website, '') <> '' then
    return jsonb_build_object('id', gen_random_uuid(), 'name', v_name, 'body', v_body, 'created_at', now());
  end if;

  if p_slug is null or p_slug !~ '^[a-z0-9][a-z0-9/_-]{0,119}$' then
    raise exception 'This page cannot take comments.';
  end if;
  if char_length(v_name) < 1 or char_length(v_name) > 40 then
    raise exception 'Please enter a name of up to 40 characters.';
  end if;
  if char_length(v_body) < 1 or char_length(v_body) > 2000 then
    raise exception 'Please write a comment of up to 2000 characters.';
  end if;

  if v_ip <> '' then
    v_hash := encode(sha256(convert_to(v_ip, 'UTF8')), 'hex');
    if (select count(*) from public.comments c
        where c.ip_hash = v_hash and c.created_at > now() - interval '10 minutes') >= 3 then
      raise exception 'You are commenting quickly. Please wait a few minutes and try again.';
    end if;
    if (select count(*) from public.comments c
        where c.ip_hash = v_hash and c.created_at > now() - interval '1 day') >= 20 then
      raise exception 'You have reached today''s comment limit. Please come back tomorrow.';
    end if;
  end if;
  -- A ceiling for the whole site, so a flood from many addresses still stops.
  if (select count(*) from public.comments c where c.created_at > now() - interval '1 hour') >= 60 then
    raise exception 'Comments are busy right now. Please try again later.';
  end if;

  insert into public.comments (slug, name, body, ip_hash)
  values (p_slug, v_name, v_body, v_hash)
  returning * into v_row;

  return jsonb_build_object('id', v_row.id, 'name', v_row.name, 'body', v_row.body, 'created_at', v_row.created_at);
end;
$$;

revoke all on function public.get_comments(text) from public;
revoke all on function public.add_comment(text, text, text, text) from public;
grant execute on function public.get_comments(text) to anon, authenticated;
grant execute on function public.add_comment(text, text, text, text) to anon, authenticated;
