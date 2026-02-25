CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE "users" (
  "id" UUID PRIMARY KEY DEFAULT (gen_random_uuid()),
  "email" VARCHAR(255) UNIQUE,
  "full_name" VARCHAR(100),
  "avatar_url" TEXT,
  "role" VARCHAR(20) DEFAULT 'editor',
  "is_active" BOOLEAN DEFAULT true,
  "created_at" TIMESTAMPTZ DEFAULT (NOW()),
  "updated_at" TIMESTAMPTZ DEFAULT (NOW())
);

CREATE TABLE "user_accounts" (
  "id" UUID PRIMARY KEY DEFAULT (gen_random_uuid()),
  "user_id" UUID,
  "provider" VARCHAR(50) NOT NULL,
  "provider_account_id" VARCHAR(255) NOT NULL,
  "password_hash" TEXT
);

CREATE TABLE "refresh_tokens" (
  "id" UUID PRIMARY KEY DEFAULT (gen_random_uuid()),
  "user_id" UUID,
  "token" TEXT UNIQUE NOT NULL,
  "expires_at" TIMESTAMPTZ NOT NULL,
  "created_at" TIMESTAMPTZ DEFAULT (NOW())
);

CREATE TABLE "languages" (
  "id" SERIAL PRIMARY KEY,
  "code" VARCHAR(5) UNIQUE NOT NULL,
  "name" VARCHAR(50) NOT NULL,
  "is_default" BOOLEAN DEFAULT false
);

CREATE TABLE "categories" (
  "id" SERIAL PRIMARY KEY,
  "slug" VARCHAR(50) UNIQUE NOT NULL,
  "icon_url" VARCHAR(255),
  "display_order" INT DEFAULT 0
);

CREATE TABLE "category_translations" (
  "category_id" INT,
  "language_id" INT,
  "name" VARCHAR(100) NOT NULL,
  PRIMARY KEY ("category_id", "language_id")
);

CREATE TABLE "news_sources" (
  "id" SERIAL PRIMARY KEY,
  "name" VARCHAR(100) NOT NULL,
  "base_url" TEXT NOT NULL,
  "trust_score" INT DEFAULT 50,
  "language_id" INT
);

CREATE TABLE "raw_articles" (
  "id" UUID PRIMARY KEY DEFAULT (gen_random_uuid()),
  "source_id" INT,
  "original_url" TEXT UNIQUE NOT NULL,
  "original_title" TEXT NOT NULL,
  "original_content" TEXT,
  "embedding" DOUBLE PRECISION[],
  "published_at" TIMESTAMPTZ,
  "created_at" TIMESTAMPTZ DEFAULT (NOW())
);

CREATE TABLE "hot_topic_clusters" (
  "id" UUID PRIMARY KEY DEFAULT (gen_random_uuid()),
  "category_id" INT,
  "embedding" DOUBLE PRECISION[],
  "hotness_score" DECIMAL(10,2) DEFAULT 0,
  "status" VARCHAR(20) DEFAULT 'pending',
  "created_at" TIMESTAMPTZ DEFAULT (NOW()),
  "updated_at" TIMESTAMPTZ DEFAULT (NOW())
);

CREATE TABLE "cluster_articles" (
  "cluster_id" UUID,
  "raw_article_id" UUID,
  PRIMARY KEY ("cluster_id", "raw_article_id")
);

CREATE TABLE "ai_articles" (
  "id" UUID PRIMARY KEY DEFAULT (gen_random_uuid()),
  "cluster_id" UUID,
  "category_id" INT,
  "thumbnail_url" TEXT,
  "status" VARCHAR(20) DEFAULT 'draft',
  "approved_by" UUID,
  "published_at" TIMESTAMPTZ,
  "created_at" TIMESTAMPTZ DEFAULT (NOW())
);

CREATE TABLE "ai_article_translations" (
  "article_id" UUID,
  "language_id" INT,
  "title" VARCHAR(255) NOT NULL,
  "summary" JSONB,
  "content" TEXT NOT NULL,
  "slug" VARCHAR(255) UNIQUE NOT NULL,
  "embedding" DOUBLE PRECISION[],
  PRIMARY KEY ("article_id", "language_id")
);

CREATE TABLE "moderation_logs" (
  "id" UUID PRIMARY KEY DEFAULT (gen_random_uuid()),
  "article_id" UUID,
  "user_id" UUID,
  "action" VARCHAR(20),
  "note" TEXT,
  "created_at" TIMESTAMPTZ DEFAULT (NOW())
);

CREATE UNIQUE INDEX ON "user_accounts" ("provider", "provider_account_id");

ALTER TABLE "user_accounts" ADD FOREIGN KEY ("user_id") REFERENCES "users" ("id") ON DELETE CASCADE;

ALTER TABLE "refresh_tokens" ADD FOREIGN KEY ("user_id") REFERENCES "users" ("id") ON DELETE CASCADE;

ALTER TABLE "category_translations" ADD FOREIGN KEY ("category_id") REFERENCES "categories" ("id") ON DELETE CASCADE;

ALTER TABLE "category_translations" ADD FOREIGN KEY ("language_id") REFERENCES "languages" ("id") ON DELETE CASCADE;

ALTER TABLE "news_sources" ADD FOREIGN KEY ("language_id") REFERENCES "languages" ("id");

ALTER TABLE "raw_articles" ADD FOREIGN KEY ("source_id") REFERENCES "news_sources" ("id");

ALTER TABLE "hot_topic_clusters" ADD FOREIGN KEY ("category_id") REFERENCES "categories" ("id");

ALTER TABLE "cluster_articles" ADD FOREIGN KEY ("cluster_id") REFERENCES "hot_topic_clusters" ("id") ON DELETE CASCADE;

ALTER TABLE "cluster_articles" ADD FOREIGN KEY ("raw_article_id") REFERENCES "raw_articles" ("id") ON DELETE CASCADE;

ALTER TABLE "ai_articles" ADD FOREIGN KEY ("cluster_id") REFERENCES "hot_topic_clusters" ("id");

ALTER TABLE "ai_articles" ADD FOREIGN KEY ("category_id") REFERENCES "categories" ("id");

ALTER TABLE "ai_articles" ADD FOREIGN KEY ("approved_by") REFERENCES "users" ("id");

ALTER TABLE "ai_article_translations" ADD FOREIGN KEY ("article_id") REFERENCES "ai_articles" ("id") ON DELETE CASCADE;

ALTER TABLE "ai_article_translations" ADD FOREIGN KEY ("language_id") REFERENCES "languages" ("id") ON DELETE CASCADE;

ALTER TABLE "moderation_logs" ADD FOREIGN KEY ("article_id") REFERENCES "ai_articles" ("id") ON DELETE CASCADE;

ALTER TABLE "moderation_logs" ADD FOREIGN KEY ("user_id") REFERENCES "users" ("id");
