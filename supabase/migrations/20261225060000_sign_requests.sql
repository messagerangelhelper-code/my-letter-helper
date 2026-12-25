-- E-signatures for My Letter Helper agreements. Only the CashCow API (service role) touches this table;
-- RLS is on with no policies. parties: [{role, name, email, token, signed_at, typed_name, signature, ip, device}]
create table if not exists public.sign_requests (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  body text not null,
  body_hash text not null,
  parties jsonb not null default '[]'::jsonb,
  status text not null default 'sent' check (status in ('sent', 'completed', 'cancelled')),
  created_at timestamptz not null default now(),
  completed_at timestamptz
);
create index if not exists sign_requests_owner on public.sign_requests (owner_id, created_at desc);
create index if not exists sign_requests_parties on public.sign_requests using gin (parties jsonb_path_ops);
alter table public.sign_requests enable row level security;
