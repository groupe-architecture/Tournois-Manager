# Image du front Tournoi Manager, construite en deux étapes.

# --- Étape 1 : construire le site avec Node ---
FROM node:22-alpine AS build
WORKDIR /app

# On copie d'abord la liste des dépendances seule : tant qu'elle ne change pas,
# Docker réutilise son cache et ne retélécharge pas tout à chaque build.
COPY package.json package-lock.json ./
RUN npm ci

# Puis le reste du code, et on génère le dossier dist/.
COPY . .
RUN npm run build

# --- Étape 2 : servir le résultat avec Nginx ---
# L'image finale ne contient ni Node ni node_modules : seulement Nginx et les fichiers du site.
FROM nginx:1.27-alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist /usr/share/nginx/html
EXPOSE 80
