COMPOSE = docker compose -p mdakni-fpm-lab --env-file srcs/.env -f srcs/docker-compose.yml

.PHONY: up test sync logs down

up: srcs/.env
	$(COMPOSE) up -d --build

srcs/.env:
	cp srcs/.env.example srcs/.env

test: srcs/.env
	$(COMPOSE) exec -T wordpress php-fpm8.2 -t
	@sh tests/https.sh
	$(COMPOSE) exec -T nginx nginx -t

sync: srcs/.env
	$(COMPOSE) cp srcs/requirements/wordpress/tools/index.php wordpress:/var/www/html/index.php

logs: srcs/.env
	$(COMPOSE) logs --tail 50

down: srcs/.env
	$(COMPOSE) down
