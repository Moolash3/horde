--
-- PostgreSQL database dump
--

\restrict QIWdRw4exKJnRFcapUTGZWDuuCMzYn02cgLfIkDKGpeCqj1VdKLseqUUwLZk5K2

-- Dumped from database version 19.0
-- Dumped by pg_dump version 19.0 (Ubuntu 19.0-2.pgdg24.04+1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: citext; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS citext WITH SCHEMA public;


--
-- Name: EXTENSION citext; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION citext IS 'data type for case-insensitive character strings';


--
-- Name: oban_job_state; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.oban_job_state AS ENUM (
    'available',
    'suspended',
    'scheduled',
    'executing',
    'retryable',
    'completed',
    'discarded',
    'cancelled'
);


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: authors; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.authors (
    id uuid NOT NULL,
    name character varying(255) NOT NULL,
    bio text,
    avatar character varying(255),
    type integer DEFAULT 1 NOT NULL,
    inserted_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL
);


--
-- Name: book_edition_author_joins; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.book_edition_author_joins (
    id uuid NOT NULL,
    book_edition_id uuid NOT NULL,
    author_id uuid NOT NULL,
    inserted_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL
);


--
-- Name: book_editions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.book_editions (
    id uuid NOT NULL,
    book_id uuid NOT NULL,
    title character varying(255) NOT NULL,
    description text,
    format integer DEFAULT 1 NOT NULL,
    page_count numeric,
    published_at timestamp without time zone,
    published_by character varying(255),
    isbn character varying(255),
    asin character varying(255),
    language character varying(255),
    cover character varying(255),
    featured boolean DEFAULT true NOT NULL,
    hidden boolean DEFAULT false NOT NULL,
    inserted_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL
);


--
-- Name: book_genre_joins; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.book_genre_joins (
    id uuid NOT NULL,
    book_id uuid NOT NULL,
    book_genre_id uuid NOT NULL,
    inserted_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL
);


--
-- Name: book_genres; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.book_genres (
    id uuid NOT NULL,
    tag character varying(255) NOT NULL,
    inserted_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL
);


--
-- Name: book_series; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.book_series (
    id uuid NOT NULL,
    title character varying(255) NOT NULL,
    inserted_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL
);


--
-- Name: book_series_author_joins; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.book_series_author_joins (
    id uuid NOT NULL,
    book_series_id uuid NOT NULL,
    author_id uuid NOT NULL,
    inserted_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL
);


--
-- Name: books; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.books (
    id uuid NOT NULL,
    book_series_id uuid,
    title character varying(255) NOT NULL,
    published_at timestamp without time zone,
    "order" numeric,
    hidden boolean DEFAULT false NOT NULL,
    inserted_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL
);


--
-- Name: ecto_schema_migrations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ecto_schema_migrations (
    version bigint NOT NULL,
    inserted_at timestamp(0) without time zone
);


--
-- Name: oban_jobs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.oban_jobs (
    id bigint NOT NULL,
    state public.oban_job_state DEFAULT 'available'::public.oban_job_state NOT NULL,
    queue text DEFAULT 'default'::text NOT NULL,
    worker text NOT NULL,
    args jsonb DEFAULT '{}'::jsonb NOT NULL,
    errors jsonb[] DEFAULT ARRAY[]::jsonb[] NOT NULL,
    attempt integer DEFAULT 0 NOT NULL,
    max_attempts integer DEFAULT 20 NOT NULL,
    inserted_at timestamp without time zone DEFAULT timezone('UTC'::text, now()) NOT NULL,
    scheduled_at timestamp without time zone DEFAULT timezone('UTC'::text, now()) NOT NULL,
    attempted_at timestamp without time zone,
    completed_at timestamp without time zone,
    attempted_by text[],
    discarded_at timestamp without time zone,
    priority integer DEFAULT 0 NOT NULL,
    tags text[] DEFAULT ARRAY[]::text[],
    meta jsonb DEFAULT '{}'::jsonb,
    cancelled_at timestamp without time zone,
    CONSTRAINT attempt_range CHECK (((attempt >= 0) AND (attempt <= max_attempts))),
    CONSTRAINT positive_max_attempts CHECK ((max_attempts > 0)),
    CONSTRAINT queue_length CHECK (((char_length(queue) > 0) AND (char_length(queue) < 128))),
    CONSTRAINT worker_length CHECK (((char_length(worker) > 0) AND (char_length(worker) < 128)))
);


--
-- Name: TABLE oban_jobs; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.oban_jobs IS '14';


--
-- Name: oban_jobs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.oban_jobs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: oban_jobs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.oban_jobs_id_seq OWNED BY public.oban_jobs.id;


--
-- Name: oban_peers; Type: TABLE; Schema: public; Owner: -
--

CREATE UNLOGGED TABLE public.oban_peers (
    name text NOT NULL,
    node text NOT NULL,
    started_at timestamp without time zone NOT NULL,
    expires_at timestamp without time zone NOT NULL
);


--
-- Name: user_credentials; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_credentials (
    id uuid NOT NULL,
    user_id uuid,
    key_id text,
    cose_key text,
    aaguid text,
    inserted_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL
);


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id uuid NOT NULL,
    email public.citext NOT NULL,
    username character varying(255) NOT NULL,
    deleted_at timestamp without time zone,
    inserted_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL
);


--
-- Name: oban_jobs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.oban_jobs ALTER COLUMN id SET DEFAULT nextval('public.oban_jobs_id_seq'::regclass);


--
-- Name: authors authors_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.authors
    ADD CONSTRAINT authors_pkey PRIMARY KEY (id);


--
-- Name: book_edition_author_joins book_edition_author_joins_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.book_edition_author_joins
    ADD CONSTRAINT book_edition_author_joins_pkey PRIMARY KEY (id);


--
-- Name: book_editions book_editions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.book_editions
    ADD CONSTRAINT book_editions_pkey PRIMARY KEY (id);


--
-- Name: book_genre_joins book_genre_joins_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.book_genre_joins
    ADD CONSTRAINT book_genre_joins_pkey PRIMARY KEY (id);


--
-- Name: book_genres book_genres_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.book_genres
    ADD CONSTRAINT book_genres_pkey PRIMARY KEY (id);


--
-- Name: book_series_author_joins book_series_author_joins_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.book_series_author_joins
    ADD CONSTRAINT book_series_author_joins_pkey PRIMARY KEY (id);


--
-- Name: book_series book_series_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.book_series
    ADD CONSTRAINT book_series_pkey PRIMARY KEY (id);


--
-- Name: books books_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.books
    ADD CONSTRAINT books_pkey PRIMARY KEY (id);


--
-- Name: ecto_schema_migrations ecto_schema_migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ecto_schema_migrations
    ADD CONSTRAINT ecto_schema_migrations_pkey PRIMARY KEY (version);


--
-- Name: oban_jobs non_negative_priority; Type: CHECK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE public.oban_jobs
    ADD CONSTRAINT non_negative_priority CHECK ((priority >= 0)) NOT VALID;


--
-- Name: oban_jobs oban_jobs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.oban_jobs
    ADD CONSTRAINT oban_jobs_pkey PRIMARY KEY (id);


--
-- Name: oban_peers oban_peers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.oban_peers
    ADD CONSTRAINT oban_peers_pkey PRIMARY KEY (name);


--
-- Name: user_credentials user_credentials_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_credentials
    ADD CONSTRAINT user_credentials_pkey PRIMARY KEY (id);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: book_edition_author_joins_author_id_book_edition_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX book_edition_author_joins_author_id_book_edition_id_index ON public.book_edition_author_joins USING btree (author_id, book_edition_id);


--
-- Name: book_edition_author_joins_book_edition_id_author_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX book_edition_author_joins_book_edition_id_author_id_index ON public.book_edition_author_joins USING btree (book_edition_id, author_id);


--
-- Name: book_editions_asin_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX book_editions_asin_index ON public.book_editions USING btree (asin);


--
-- Name: book_editions_book_id_hidden_featured_published_at_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX book_editions_book_id_hidden_featured_published_at_index ON public.book_editions USING btree (book_id, hidden, featured, published_at);


--
-- Name: book_editions_book_id_hidden_format_published_at_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX book_editions_book_id_hidden_format_published_at_index ON public.book_editions USING btree (book_id, hidden, format, published_at);


--
-- Name: book_editions_isbn_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX book_editions_isbn_index ON public.book_editions USING btree (isbn);


--
-- Name: book_genre_joins_book_genre_id_book_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX book_genre_joins_book_genre_id_book_id_index ON public.book_genre_joins USING btree (book_genre_id, book_id);


--
-- Name: book_genre_joins_book_id_book_genre_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX book_genre_joins_book_id_book_genre_id_index ON public.book_genre_joins USING btree (book_id, book_genre_id);


--
-- Name: book_genres_tag_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX book_genres_tag_index ON public.book_genres USING btree (tag);


--
-- Name: book_series_author_joins_author_id_book_series_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX book_series_author_joins_author_id_book_series_id_index ON public.book_series_author_joins USING btree (author_id, book_series_id);


--
-- Name: book_series_author_joins_book_series_id_author_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX book_series_author_joins_book_series_id_author_id_index ON public.book_series_author_joins USING btree (book_series_id, author_id);


--
-- Name: books_book_series_id_hidden_order_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX books_book_series_id_hidden_order_index ON public.books USING btree (book_series_id, hidden, "order");


--
-- Name: oban_jobs_args_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX oban_jobs_args_index ON public.oban_jobs USING gin (args);


--
-- Name: oban_jobs_meta_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX oban_jobs_meta_index ON public.oban_jobs USING gin (meta);


--
-- Name: oban_jobs_state_cancelled_at_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX oban_jobs_state_cancelled_at_index ON public.oban_jobs USING btree (state, cancelled_at);


--
-- Name: oban_jobs_state_discarded_at_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX oban_jobs_state_discarded_at_index ON public.oban_jobs USING btree (state, discarded_at);


--
-- Name: oban_jobs_state_queue_priority_scheduled_at_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX oban_jobs_state_queue_priority_scheduled_at_id_index ON public.oban_jobs USING btree (state, queue, priority, scheduled_at, id);


--
-- Name: user_credentials_user_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX user_credentials_user_id_index ON public.user_credentials USING btree (user_id);


--
-- Name: users_email_index; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX users_email_index ON public.users USING btree (email);


--
-- Name: users_username_index; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX users_username_index ON public.users USING btree (username);


--
-- Name: book_edition_author_joins book_edition_author_joins_author_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.book_edition_author_joins
    ADD CONSTRAINT book_edition_author_joins_author_id_fkey FOREIGN KEY (author_id) REFERENCES public.authors(id);


--
-- Name: book_edition_author_joins book_edition_author_joins_book_edition_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.book_edition_author_joins
    ADD CONSTRAINT book_edition_author_joins_book_edition_id_fkey FOREIGN KEY (book_edition_id) REFERENCES public.book_editions(id);


--
-- Name: book_editions book_editions_book_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.book_editions
    ADD CONSTRAINT book_editions_book_id_fkey FOREIGN KEY (book_id) REFERENCES public.books(id);


--
-- Name: book_genre_joins book_genre_joins_book_genre_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.book_genre_joins
    ADD CONSTRAINT book_genre_joins_book_genre_id_fkey FOREIGN KEY (book_genre_id) REFERENCES public.book_genres(id);


--
-- Name: book_genre_joins book_genre_joins_book_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.book_genre_joins
    ADD CONSTRAINT book_genre_joins_book_id_fkey FOREIGN KEY (book_id) REFERENCES public.books(id);


--
-- Name: book_series_author_joins book_series_author_joins_author_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.book_series_author_joins
    ADD CONSTRAINT book_series_author_joins_author_id_fkey FOREIGN KEY (author_id) REFERENCES public.authors(id);


--
-- Name: book_series_author_joins book_series_author_joins_book_series_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.book_series_author_joins
    ADD CONSTRAINT book_series_author_joins_book_series_id_fkey FOREIGN KEY (book_series_id) REFERENCES public.book_series(id);


--
-- Name: books books_book_series_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.books
    ADD CONSTRAINT books_book_series_id_fkey FOREIGN KEY (book_series_id) REFERENCES public.book_series(id);


--
-- Name: user_credentials user_credentials_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_credentials
    ADD CONSTRAINT user_credentials_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- PostgreSQL database dump complete
--

\unrestrict QIWdRw4exKJnRFcapUTGZWDuuCMzYn02cgLfIkDKGpeCqj1VdKLseqUUwLZk5K2

INSERT INTO public."ecto_schema_migrations" (version) VALUES (20261218013131);
INSERT INTO public."ecto_schema_migrations" (version) VALUES (20261224004053);
INSERT INTO public."ecto_schema_migrations" (version) VALUES (20270101181232);
