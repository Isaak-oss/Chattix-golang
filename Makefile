MAKEFLAGS += --no-print-directory

include .env
export

run-golang:
	@go run ./cmd/main.go

migrate-create:
	@if [ -z "$(seq)" ]; then \
		echo "Error: migration name is empty"; \
		exit 1; \
	fi
	migrate create -ext sql -dir migrations -seq "$(seq)"

migrate-up:
	@$(MAKE) migrate-action action=up

migrate-down:
	@$(MAKE) migrate-action action=down

migrate-action:
	@if [ -z "$(action)" ]; then \
		echo "Error: action name is empty"; \
		exit 1; \
	fi
	@migrate \
    	-path ./migrations \
    	-database "postgres://${PG_USER}:${PG_PASSWORD}@${PG_HOST}:5432/${PG_DB}?sslmode=disable" \
    	$(action)