FROM node:22-alpine AS web
WORKDIR /web
COPY frontend/package*.json ./
RUN npm ci
COPY frontend/ ./
RUN npm run build

FROM mcr.microsoft.com/dotnet/sdk:8.0 AS api
WORKDIR /src
COPY backend/Directory.Build.props ./
COPY backend/src/ ./src/
RUN dotnet publish src/DevPath.Api -c Release -o /out

FROM mcr.microsoft.com/dotnet/aspnet:8.0
WORKDIR /app
COPY --from=api /out ./
COPY --from=web /web/dist ./wwwroot
USER $APP_UID
ENTRYPOINT ["dotnet", "DevPath.Api.dll"]
