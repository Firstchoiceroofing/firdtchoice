-- =====================================================================
-- First Choice Roofing Services — Neon Postgres Schema
-- Run this in your Neon SQL Editor or via psql connection.
-- =====================================================================

-- Extensions ----------------------------------------------------------
create extension if not exists "pgcrypto";

-- Helper: auto-update updated_at -------------------------------------
create or replace function public.set_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- =====================================================================
-- profiles: admin user credentials and role
-- =====================================================================
create table if not exists public.profiles (
  id            uuid primary key default gen_random_uuid(),
  email         text not null unique,
  password_hash text not null,
  full_name     text,
  role          text not null default 'admin' check (role in ('admin')),
  created_at    timestamptz not null default now()
);

-- =====================================================================
-- site_settings: singleton row (id = 1) — brand + business + SEO
-- =====================================================================
create table if not exists public.site_settings (
  id                  int primary key default 1 check (id = 1),
  business_name       text not null default 'First Choice Roofing Services',
  tagline             text default 'Nigeria''s #1 Aluminium Roofing Sheet Supplier',
  logo_url            text,
  logo_public_id      text,
  primary_color       text not null default '#E10600',
  secondary_color     text not null default '#FFFFFF',
  default_hero_color  text not null default '#E10600',
  phone               text default '',
  whatsapp            text default '',
  email               text default '',
  address             text default 'Lagos, Nigeria',
  city                text default 'Lagos',
  state               text default 'Lagos',
  country             text default 'Nigeria',
  lat                 double precision,
  lng                 double precision,
  facebook_url        text default '',
  instagram_url       text default '',
  twitter_url         text default '',
  linkedin_url        text default '',
  default_meta_title  text default 'First Choice Roofing Services — Aluminium Roofing Sheets in Lagos, Nigeria',
  default_meta_description text default 'First Choice Roofing Services is Lagos, Nigeria''s leading supplier of premium aluminium roofing sheets. Quality, durability and expert installation.',
  copyright_text      text default '',
  updated_at          timestamptz not null default now()
);

drop trigger if exists trg_site_settings_updated on public.site_settings;
create trigger trg_site_settings_updated before update on public.site_settings
  for each row execute function public.set_updated_at();

-- =====================================================================
-- hero_settings: singleton row (id = 1) — admin-designed hero
-- =====================================================================
create table if not exists public.hero_settings (
  id                int primary key default 1 check (id = 1),
  heading           text not null default 'Premium Aluminium Roofing Sheets in Lagos',
  subheading        text not null default 'Durable, weather-proof and affordable roofing solutions — supplied and installed across Nigeria.',
  cta_label         text default 'Get a Free Quote',
  cta_href          text default '/about',
  secondary_cta_label text default 'Read Our Blog',
  secondary_cta_href  text default '/articles',
  background_type   text not null default 'color' check (background_type in ('image', 'color')),
  background_color  text not null default '#E10600',
  text_color        text not null default '#FFFFFF',
  overlay_opacity   numeric not null default 0.45 check (overlay_opacity >= 0 and overlay_opacity <= 1),
  image_url         text,
  image_public_id   text,
  updated_at        timestamptz not null default now()
);

drop trigger if exists trg_hero_updated on public.hero_settings;
create trigger trg_hero_updated before update on public.hero_settings
  for each row execute function public.set_updated_at();

-- =====================================================================
-- carousel_images: admin-uploaded slides
-- =====================================================================
create table if not exists public.carousel_images (
  id          uuid primary key default gen_random_uuid(),
  image_url   text not null,
  public_id   text,
  alt         text default '',
  caption     text default '',
  sort_order  int not null default 0,
  active      boolean not null default true,
  created_at  timestamptz not null default now()
);

create index if not exists idx_carousel_order on public.carousel_images (sort_order);

-- =====================================================================
-- categories + articles
-- =====================================================================
create table if not exists public.categories (
  id          uuid primary key default gen_random_uuid(),
  name        text not null,
  slug        text not null unique,
  description text default '',
  created_at  timestamptz not null default now()
);

create table if not exists public.articles (
  id                uuid primary key default gen_random_uuid(),
  slug              text not null unique,
  title             text not null,
  excerpt           text default '',
  content_html      text default '',
  cover_image_url   text,
  cover_public_id   text,
  meta_title        text default '',
  meta_description  text default '',
  keywords          text[] not null default '{}',
  status            text not null default 'draft' check (status in ('draft', 'published')),
  featured          boolean not null default false,
  author            text default 'First Choice Roofing Services',
  reading_minutes   int not null default 3,
  published_at      timestamptz,
  created_at        timestamptz not null default now(),
  updated_at        timestamptz not null default now()
);

create index if not exists idx_articles_status on public.articles (status);
create index if not exists idx_articles_published_at on public.articles (published_at desc);

drop trigger if exists trg_articles_updated on public.articles;
create trigger trg_articles_updated before update on public.articles
  for each row execute function public.set_updated_at();

create table if not exists public.article_categories (
  article_id  uuid references public.articles(id) on delete cascade,
  category_id uuid references public.categories(id) on delete cascade,
  primary key (article_id, category_id)
);

-- =====================================================================
-- about_content: singleton row (id = 1)
-- =====================================================================
create table if not exists public.about_content (
  id          int primary key default 1 check (id = 1),
  headline    text not null default 'About {business_name}',
  subheading  text default 'Lagos, Nigeria''s Premier Supplier & Installer of Premium Long-Span, Stone-Coated, and Custom Aluminium Roofing Sheets',
  body_html   text default '<p>Welcome to <strong>{business_name}</strong>, your premier partner for high-grade aluminium roofing solutions in Lagos and across Nigeria. Built on uncompromised structural integrity and modern architectural aesthetics, <strong>{business_name}</strong> supplies and installs top-quality aluminium roofing sheets engineered for tropical weather resilience.</p><h3>Our Core Products &amp; Capabilities</h3><p>At <strong>{business_name}</strong>, we provide a complete spectrum of roofing sheet designs tailored for residential homes, commercial complexes, and industrial developments:</p><ul><li><strong>Long-Span Aluminium Sheets:</strong> Precision-milled, rust-proof, and lightweight sheets ideal for modern homes and commercial buildings.</li><li><strong>Step-Tiles &amp; Metcoppo Profiles:</strong> Architecturally sophisticated roofing sheets that blend classic tile aesthetics with heavy-duty aluminium durability.</li><li><strong>Stone-Coated Roof Tiles:</strong> Premium stone-chip coated roofing tiles offering superior acoustic insulation and heat resistance.</li><li><strong>Custom Accessories &amp; Flashing:</strong> Matching gutters, ridge caps, fascia boards, and specialized flashing components engineered for zero-leakage protection.</li></ul><h3>Why Work With {business_name}?</h3><p>Selecting the right roof is a vital structural investment. Here is why property developers, site engineers, and homeowners across Lagos rely on <strong>{business_name}</strong>:</p><ul><li><strong>Certified Gauge Integrity:</strong> We guarantee true gauge thickness (0.45mm, 0.55mm, 0.70mm+) without compromises, ensuring maximum wind and corrosion resistance.</li><li><strong>Factory-Direct Rates:</strong> Direct partnerships with top aluminium coil manufacturers allow <strong>{business_name}</strong> to offer factory-direct pricing with no middleman markup.</li><li><strong>Turnkey Professional Installation:</strong> Certified roofing installers ensure precise structural alignment, watertight sealing, and long-lasting durability.</li><li><strong>Nationwide Logistics:</strong> Headquartered in Lagos, <strong>{business_name}</strong> delivers materials directly to project sites throughout Nigeria.</li></ul><h3>Our Quality Commitment</h3><p>Whether you are building your personal residence, renovating a commercial property, or managing a large housing development, <strong>{business_name}</strong> is committed to delivering roofing solutions that combine strength, beauty, and lasting value.</p>',
  image_url   text,
  image_public_id text,
  stats       jsonb not null default '[{"label": "Industry Experience", "value": "15+ Years"}, {"label": "Projects Delivered", "value": "2,500+"}, {"label": "Leak-Free Guarantee", "value": "100%"}, {"label": "States Covered", "value": "36"}]'::jsonb,
  team        jsonb not null default '[]'::jsonb,
  updated_at  timestamptz not null default now()
);

drop trigger if exists trg_about_updated on public.about_content;
create trigger trg_about_updated before update on public.about_content
  for each row execute function public.set_updated_at();

-- =====================================================================
-- Seed singleton rows
-- =====================================================================
insert into public.site_settings (id) values (1) on conflict (id) do nothing;
insert into public.hero_settings (id) values (1) on conflict (id) do nothing;
insert into public.about_content (id) values (1) on conflict (id) do nothing;
