-- Copyright 2026 Google LLC
--
-- Licensed under the Apache License, Version 2.0 (the "License");
-- you may not use this file except in compliance with the License.
-- You may obtain a copy of the License at
--
--     http://www.apache.org/licenses/LICENSE-2.0
--
-- Unless required by applicable law or agreed to in writing, software
-- distributed under the License is distributed on an "AS IS" BASIS,
-- WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
-- See the License for the specific language governing permissions and
-- limitations under the License.

-- +goose Up

CREATE TABLE tasks (
    atespace text NOT NULL,
    name text NOT NULL,
    data jsonb NOT NULL,
    saved_at timestamptz NOT NULL,
    PRIMARY KEY (atespace, name)
);
CREATE INDEX tasks_saved_at_idx ON tasks (saved_at DESC, atespace, name);
CREATE INDEX tasks_atespace_saved_at_idx ON tasks (atespace, saved_at DESC, name);
CREATE INDEX tasks_workspace_idx
    ON tasks (atespace, (data #>> '{spec,workspace,name}'), saved_at DESC, name)
    WHERE (data #>> '{spec,workspace,name}') IS NOT NULL;
CREATE INDEX tasks_gateway_idx
    ON tasks (atespace, (data #>> '{spec,gateway,name}'), saved_at DESC, name)
    WHERE (data #>> '{spec,gateway,name}') IS NOT NULL;

CREATE TABLE workspaces (
    atespace text NOT NULL,
    name text NOT NULL,
    data jsonb NOT NULL,
    saved_at timestamptz NOT NULL,
    PRIMARY KEY (atespace, name)
);
CREATE INDEX workspaces_atespace_saved_at_idx ON workspaces (atespace, saved_at DESC, name);

CREATE TABLE gateways (
    atespace text NOT NULL,
    name text NOT NULL,
    data jsonb NOT NULL,
    saved_at timestamptz NOT NULL,
    PRIMARY KEY (atespace, name)
);
CREATE INDEX gateways_atespace_saved_at_idx ON gateways (atespace, saved_at DESC, name);

CREATE TABLE models (
    atespace text NOT NULL,
    name text NOT NULL,
    data jsonb NOT NULL,
    saved_at timestamptz NOT NULL,
    PRIMARY KEY (atespace, name)
);
CREATE INDEX models_atespace_saved_at_idx ON models (atespace, saved_at DESC, name);

CREATE TABLE locks (
    key text NOT NULL,
    token text NOT NULL,
    mode text NOT NULL DEFAULT 'X' CHECK (mode IN ('S', 'X')),
    expires_at timestamptz NOT NULL,
    PRIMARY KEY (key, token)
);
