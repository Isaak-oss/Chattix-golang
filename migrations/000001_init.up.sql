CREATE
EXTENSION IF NOT EXISTS pgcrypto;

CREATE SCHEMA IF NOT EXISTS chattix_v2;

CREATE TYPE chattix_v2.profile_visibility AS ENUM (
    'public',
    'friends_only',
    'private'
);

CREATE TYPE chattix_v2.message_access AS ENUM (
    'everyone',
    'friends_only'
);

CREATE TYPE chattix_v2.friends_status AS ENUM (
    'accepted',
    'pending',
    'rejected'
);

-- Users
CREATE TABLE chattix_v2.users
(
    id                 UUID PRIMARY KEY                       DEFAULT gen_random_uuid(),
    version            BIGINT                        NOT NULL DEFAULT 1,
    email              VARCHAR(255)                  NOT NULL UNIQUE CHECK ( char_length(email) BETWEEN 3 AND 255),
    username           VARCHAR(100)                  NOT NULL UNIQUE CHECK ( char_length(username) BETWEEN 3 AND 100),
    password_hash      TEXT                          NOT NULL,
    name               VARCHAR(100) CHECK ( char_length(name) BETWEEN 3 AND 100),
    bio                TEXT,
    profile_visibility chattix_v2.profile_visibility NOT NULL DEFAULT 'public',
    message_access     chattix_v2.message_access     NOT NULL DEFAULT 'everyone',
    last_seen_at       TIMESTAMPTZ,
    created_at         TIMESTAMPTZ                   NOT NULL DEFAULT NOW(),
    updated_at         TIMESTAMPTZ                   NOT NULL DEFAULT NOW()
);

-- Friendships
CREATE TABLE chattix_v2.friendships
(
    id           UUID PRIMARY KEY                   DEFAULT gen_random_uuid(),
    version      BIGINT                    NOT NULL DEFAULT 1,
    status       chattix_v2.friends_status NOT NULL DEFAULT 'pending',
    requester_id UUID                      NOT NULL REFERENCES chattix_v2.users (id),
    receiver_id  UUID                      NOT NULL REFERENCES chattix_v2.users (id),
    created_at   TIMESTAMPTZ               NOT NULL DEFAULT NOW(),
    CHECK (requester_id <> receiver_id)
);

CREATE UNIQUE INDEX friendships_unique_pair
    ON chattix_v2.friendships (
                               LEAST(requester_id, receiver_id),
                               GREATEST(requester_id, receiver_id)
        );

-- Posts
CREATE TABLE chattix_v2.posts
(
    id           UUID PRIMARY KEY     DEFAULT gen_random_uuid(),
    version      BIGINT      NOT NULL DEFAULT 1,
    content      TEXT        NOT NULL,
    is_published BOOLEAN     NOT NULL DEFAULT FALSE,
    created_at   TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at   TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    author_id    UUID        NOT NULL REFERENCES chattix_v2.users (id)
);

CREATE INDEX idx_posts_author_created
    ON chattix_v2.posts (author_id, created_at DESC);

-- chat_rooms
CREATE TYPE chattix_v2.chat_room_type AS ENUM (
    'direct',
    'group'
);

CREATE TABLE chattix_v2.chat_rooms
(
    id         UUID PRIMARY KEY                   DEFAULT gen_random_uuid(),
    type       chattix_v2.chat_room_type NOT NULL,
    name       VARCHAR(100),
    created_by UUID REFERENCES chattix_v2.users (id),
    created_at TIMESTAMPTZ               NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ               NOT NULL DEFAULT NOW()
);

CREATE TABLE chattix_v2.chat_room_participants
(
    chat_room_id         UUID NOT NULL REFERENCES chattix_v2.chat_rooms (id) ON DELETE CASCADE,
    user_id              UUID NOT NULL REFERENCES chattix_v2.users (id) ON DELETE CASCADE,
    last_read_message_id UUID,
    last_read_at         TIMESTAMPTZ,

    PRIMARY KEY (chat_room_id, user_id)
);

CREATE INDEX idx_chat_room_participants_user
    ON chattix_v2.chat_room_participants (user_id);

CREATE TABLE chattix_v2.messages
(
    id           UUID PRIMARY KEY     DEFAULT gen_random_uuid(),
    chat_room_id UUID        NOT NULL REFERENCES chattix_v2.chat_rooms (id),
    sender_id    UUID        NOT NULL REFERENCES chattix_v2.users (id),
    content      TEXT        NOT NULL,
    created_at   TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at   TIMESTAMPTZ,

    UNIQUE (chat_room_id, id)
);

ALTER TABLE chattix_v2.chat_room_participants
    ADD CONSTRAINT fk_chat_room_participants_last_read_message
        FOREIGN KEY (last_read_message_id)
            REFERENCES chattix_v2.messages (id)
            ON DELETE SET NULL;

CREATE INDEX idx_messages_room_created
    ON chattix_v2.messages (chat_room_id, created_at DESC);

-- notifications
CREATE TYPE chattix_v2.notification_type AS ENUM (
    'friend_request',
    'friend_accepted',
    'friend_rejected',
    'friend_removed',
    'system'
);

CREATE TABLE chattix_v2.notifications
(
    id           UUID PRIMARY KEY                      DEFAULT gen_random_uuid(),
    recipient_id UUID                         NOT NULL REFERENCES chattix_v2.users (id) ON DELETE CASCADE,
    actor_id     UUID                         REFERENCES chattix_v2.users (id) ON DELETE SET NULL,
    type         chattix_v2.notification_type NOT NULL,
    entity_type  VARCHAR(50),
    entity_id    UUID,
    title        VARCHAR(255)                 NOT NULL CHECK ( char_length(title) BETWEEN 3 AND 255),
    message      TEXT                         NOT NULL,
    read_at      TIMESTAMPTZ,
    created_at   TIMESTAMPTZ                  NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_notifications_recipient_created
    ON chattix_v2.notifications (recipient_id, created_at DESC);

CREATE INDEX idx_notifications_unread
    ON chattix_v2.notifications (recipient_id, created_at DESC) WHERE read_at IS NULL;