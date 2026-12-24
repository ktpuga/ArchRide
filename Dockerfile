# Stage 1: build the static site (Next.js "output: export" writes plain files to /app/out).
FROM node:24-alpine AS build
WORKDIR /app
RUN corepack enable

# Install dependencies first so Docker can reuse this layer when only source files change.
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
RUN pnpm install --frozen-lockfile

COPY . .

# These two values are baked into the site files at build time.
# Set them as Build Arguments in the hosting panel, not only as runtime environment variables.
ARG NEXT_PUBLIC_SUPABASE_URL
ARG NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY
ENV NEXT_PUBLIC_SUPABASE_URL=$NEXT_PUBLIC_SUPABASE_URL \
    NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY=$NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY

# No NEXT_PUBLIC_BASE_PATH: the site is served from the root of its domain.
RUN pnpm build

# Stage 2: serve the files with nginx. Only the finished site is copied in.
FROM nginx:alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/out /usr/share/nginx/html
EXPOSE 80
