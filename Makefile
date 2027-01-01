COMPOSE  = docker compose -f srcs/docker-compose.yml
DATA_DIR = /home/mdakni/data
MARIADB_VOLUME= $(DATA_DIR)/mariadb
WORDPRESS_VOLUME= $(DATA_DIR)/wordpress
PORTAINER_VOLUME= $(DATA_DIR)/portainer

GREEN  = \033[1;32m
YELLOW = \033[1;33m
BLUE   = \033[1;34m
U_BLUE = \033[1;4;34m
RED    = \033[1;31m
RESET  = \033[0m
INTRO  = ╔════════════════════════════════════════╗\n\
║               $(U_BLUE)Inception$(RESET)                ║\n\
		 ║                                        ║\n\
		 ║ $(YELLOW)Wordpress:$(RESET) $(GREEN)https://mdakni.42.fr$(RESET)        ║\n\
		 ║ $(YELLOW)Portainer:$(RESET) $(GREEN)https://mdakni.42.fr:9443$(RESET)   ║\n\
		 ║ $(YELLOW)Website  :$(RESET) $(GREEN)http://mdakni.42.fr:3901$(RESET)    ║\n\
		 ║ $(YELLOW)Adminer  :$(RESET) $(GREEN)http://mdakni.42.fr:8080$(RESET)    ║\n\
		 ║                                        ║\n\
		 ╚════════════════════════════════════════╝\n

all: up

$(MARIADB_VOLUME) $(WORDPRESS_VOLUME) $(PORTAINER_VOLUME):
	@printf "$(YELLOW)Making volume directories$(RESET)\n"
	@mkdir -p $@


shell: 
	@if [ -z "$(SERVICE)" ]; then \
		echo "Use make shell SERVICE=service_name"; \
		exit 1; \
	fi
	@$(COMPOSE) exec "$(SERVICE)" /bin/bash

up: $(MARIADB_VOLUME) $(WORDPRESS_VOLUME) $(PORTAINER_VOLUME)
	@printf "$(BLUE)Running Docker Compose up$(RESET)\n"
	@$(COMPOSE) up -d
	@printf " $(INTRO)"	
	

down:
	@printf "$(RED)Running Docker Compose down$(RESET)\n"
	@$(COMPOSE) down

stop:
	@printf "$(RED)Running Docker Compose stop$(RESET)\n"
	@$(COMPOSE) stop

start:
	@printf "$(GREEN)Running Docker Compose start$(RESET)\n"
	@$(COMPOSE) start

logs:
	@printf "$(YELLOW)Displaying Docker Compose logs$(RESET)\n"
	@$(COMPOSE) logs -f

help:
	@printf " $(INTRO)"

ps:
	@printf "$(YELLOW)Running Docker Compose ps$(RESET)\n"
	@$(COMPOSE) ps -a

clean:
	@printf "$(YELLOW)Cleaning images$(RESET)\n"
	@$(COMPOSE) down -v --rmi all

fclean: clean
	@printf "$(RED)Cleaning named volumes$(RESET)\n"
	@sudo rm -rf $(MARIADB_VOLUME) $(WORDPRESS_VOLUME) $(PORTAINER_VOLUME)

re: clean up

.PHONY: all up down help shell stop start logs ps clean fclean re
