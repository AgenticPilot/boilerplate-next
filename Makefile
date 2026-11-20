.DEFAULT_GOAL := help

UID := $(shell id -u)
GID := $(shell id -g)
PLAYWRIGHT_VERSION := $(shell node -p "require('./package.json').devDependencies['@playwright/test']" 2>/dev/null)
PLAYWRIGHT_VERSION := $(if $(PLAYWRIGHT_VERSION),$(PLAYWRIGHT_VERSION),1.64.1)
DEV_PORT ?= 3000
# Dossier git commun : monté seulement en worktree (évite les montages invalides sous Windows en dépôt normal)
GIT_DIR_FILE := $(shell if [ -f .git ]; then echo 1; fi 2>/dev/null)
GIT_COMMUN_RAW := $(shell git rev-parse --path-format=absolute --git-common-dir 2>/dev/null)
ifeq ($(GIT_DIR_FILE),1)
GIT_COMMUN := $(GIT_COMMUN_RAW)
GIT_COMMUN_TARGET := $(GIT_COMMUN_RAW)
DC_GIT := -f compose.git-common.yaml
else
GIT_COMMUN :=
GIT_COMMUN_TARGET :=
DC_GIT :=
endif
# Évite les erreurs bake "additional privileges requested" (Docker Compose/buildx) sous Windows
COMPOSE_BAKE ?= false
export UID GID PLAYWRIGHT_VERSION DEV_PORT GIT_COMMUN GIT_COMMUN_TARGET COMPOSE_BAKE
# Compat Windows/Docker Desktop : désactive Bake et BuildKit (évite "failed to execute bake")
DC := DOCKER_BUILDKIT=0 COMPOSE_BAKE=false docker compose $(DC_GIT)
RUN := $(DC) run --rm node

include Makefile.qa.mk

help: ## Affiche cette aide
	@grep -hE '^[a-zA-Z0-9_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-16s\033[0m %s\n", $$1, $$2}'

install: ## Construit l'image de dev (Node, Chromium) et installe les dépendances dans son volume
	$(DC) build node
	$(DC) run --rm -e HUSKY=0 node yarn install --frozen-lockfile

up: ## Lance le serveur de développement en conteneur (http://localhost:$(DEV_PORT), DEV_PORT=3000 par défaut)
	$(DC) run --rm --service-ports node yarn dev --hostname 0.0.0.0 --port $(DEV_PORT)

build: ## Build de production
	$(RUN) yarn build

start: ## Sert le build de production (http://localhost:$(DEV_PORT))
	$(RUN) yarn start --port $(DEV_PORT)

icons: ## Génère public/icons.svg et le type des noms depuis icons.json (noms Lucide)
	$(RUN) node tools/icons.mts

api-types: ## Génère les types TypeScript depuis le schéma OpenAPI (API_SCHEMA_URL)
	$(RUN) yarn api:types

lint-staged: ## Vérifie les fichiers indexés (appelé par le hook pre-commit)
	$(RUN) yarn lint-staged

docker-build: ## Construit l'image Docker de production
	$(DC) build

docker-up: ## Lance l'image de production (port PORT, 4018 par défaut)
	$(DC) up

down: ## Arrête le serveur de développement (conteneurs)
	$(DC) --profile dev down --remove-orphans

docker-down: ## Alias de down
	$(DC) --profile dev down --remove-orphans

.PHONY: help install up down build start icons api-types lint-staged docker-build docker-up docker-down
