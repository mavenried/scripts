#!/bin/sh
for origin in $(git remote); do
  printf "\npushing to \x1b[33m%s\x1b[36m [%s]\x1b[0m\n" "$origin" $(git remote -v | rg push | rg "\b$origin\b" | awk '{print $2}')
  if ! git push "$origin" "$(git branch --show-current)"; then
     printf "\x1b[31mError.\x1b[0m\n"
     exit 1
  fi
done
