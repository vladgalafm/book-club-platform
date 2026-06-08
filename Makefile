# Makefile — Book Clubs Platform
#
# Thin wrappers around npm scripts and the Supabase CLI. NOTE: these commands
# assume the Next.js + Supabase bootstrap has already run (package.json scripts
# and `supabase` CLI exist). Until then, targets are documented intent.

.DEFAULT_GOAL := help
.PHONY: help install dev build lint typecheck test migrate

help: ## List available targets
	@echo "Book Clubs Platform — make targets:"
	@echo "  install    Install dependencies (npm install)"
	@echo "  dev        Run the dev server (npm run dev)"
	@echo "  build      Production build (npm run build)"
	@echo "  lint       Lint the codebase"
	@echo "  typecheck  TypeScript type check (no emit)"
	@echo "  test       Run the test suite"
	@echo "  migrate    Apply Supabase migrations"

install: ## Install dependencies
	npm install

dev: ## Run the dev server
	npm run dev

build: ## Production build
	npm run build

lint: ## Lint the codebase
	npm run lint

typecheck: ## TypeScript type check (no emit)
	npm run typecheck

test: ## Run the test suite
	npm run test

migrate: ## Apply Supabase migrations
	supabase migration up
