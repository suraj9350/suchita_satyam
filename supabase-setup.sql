-- Wedding RSVPs for Suchita & Satyam
-- Paste all of this into Supabase > SQL Editor and press Run. It is safe to run again.

create table if not exists public.rsvps (
  phone_key            text primary key,          -- last 10 digits: one row per phone number
  name                 text not null,
  phone                text not null,
  attending            boolean not null,
  haldi_sangeet        boolean not null default false,
  wedding_reception    boolean not null default false,
  adults               int not null default 0,
  children             int not null default 0,
  arriving             date,
  rooms                int not null default 0,
  message              text,
  created_at           timestamptz not null default now(),
  updated_at           timestamptz not null default now()
);

-- Lock the table: visitors to the website can never read, change or delete replies.
alter table public.rsvps enable row level security;
revoke all on public.rsvps from anon, authenticated;

-- The only thing the website may do: send one reply. The same phone number updates its earlier reply.
create or replace function public.submit_rsvp(reply jsonb)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  k      text    := right(regexp_replace(coalesce(reply->>'phone',''), '\D', '', 'g'), 10);
  n      text    := left(btrim(coalesce(reply->>'name','')), 120);
  yes    boolean := coalesce(reply->>'going','') = 'true';
  days   jsonb   := case when jsonb_typeof(reply->'events') = 'array' then reply->'events' else '[]'::jsonb end;
  d      int     := case when reply->>'arrive' ~ '^[234]$' then (reply->>'arrive')::int end;
  num    text;
  a int := 0; c int := 0; r int := 0;
begin
  if n = '' or length(k) < 10 then return jsonb_build_object('ok', false); end if;
  if (select count(*) from public.rsvps) >= 3000 then return jsonb_build_object('ok', false); end if;   -- stops spam filling the table

  if yes then
    num := reply->>'adults';   if num ~ '^\d{1,2}$' then a := least(num::int, 20); end if;
    num := reply->>'children'; if num ~ '^\d{1,2}$' then c := least(num::int, 20); end if;
    num := reply->>'rooms';    if reply->>'stay' = 'yes' and num ~ '^\d{1,2}$' then r := least(num::int, 20); end if;
  end if;

  insert into public.rsvps as t (phone_key, name, phone, attending, haldi_sangeet, wedding_reception, adults, children, arriving, rooms, message)
  values (k, n, left(reply->>'phone', 30), yes, yes and days ? 'day1', yes and days ? 'day2', a, c,
          case when yes and d is not null then make_date(2027, 2, d) end, r, nullif(left(btrim(coalesce(reply->>'note','')), 1000), ''))
  on conflict (phone_key) do update set
    name = excluded.name, phone = excluded.phone, attending = excluded.attending,
    haldi_sangeet = excluded.haldi_sangeet, wedding_reception = excluded.wedding_reception,
    adults = excluded.adults, children = excluded.children, arriving = excluded.arriving,
    rooms = excluded.rooms, message = excluded.message, updated_at = now();

  return jsonb_build_object('ok', true);
end;
$$;
revoke all on function public.submit_rsvp(jsonb) from public;
grant execute on function public.submit_rsvp(jsonb) to anon, authenticated;

-- Totals for you. Open it in Table Editor, or run: select * from rsvp_totals;
create or replace view public.rsvp_totals with (security_invoker = true) as
select count(*) filter (where attending)                                as families_coming,
       coalesce(sum(adults + children) filter (where haldi_sangeet),0)     as guests_3_feb,
       coalesce(sum(adults + children) filter (where wedding_reception),0) as guests_4_feb,
       coalesce(sum(rooms),0)                                           as rooms_needed,
       count(*) filter (where not attending)                            as sending_blessings
from public.rsvps;
revoke all on public.rsvp_totals from anon, authenticated;

notify pgrst, 'reload schema';
