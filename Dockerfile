
# Etapa Base
FROM mcr.microsoft.com/dotnet/aspnet:9.0 AS base
WORKDIR /app
EXPOSE 8080
ENV ASPNETCORE_URLS=http://+:8080

# Etapa Build
FROM mcr.microsoft.com/dotnet/sdk:9.0 AS build
WORKDIR /src

# Copiar los proyectos para restaurar sus dependencias
COPY ["OmniReserve.Api/OmniReserve.Api.csproj", "OmniReserve.Api/"]
COPY ["OmniReserve.Application/OmniReserve.Application.csproj", "OmniReserve.Application/"]
COPY ["OmniReserve.Domain/OmniReserve.Domain.csproj", "OmniReserve.Domain/"]
COPY ["OmniReserve.Infrastructure/OmniReserve.Infrastructure.csproj", "OmniReserve.Infrastructure/"]

# Restaurar dependencias
RUN dotnet restore "OmniReserve.Api/OmniReserve.Api.csproj"

# Copiar el resto del código
COPY . .

# Compilar la API
WORKDIR /src/OmniReserve.Api
RUN dotnet build "OmniReserve.Api.csproj" -c Release -o /app/build

# Etapa Publish
FROM build AS publish
RUN dotnet publish "OmniReserve.Api.csproj" -c Release -o /app/publish --no-restore

# Etapa Final
FROM base AS final
WORKDIR /app
COPY --from=publish /app/publish .
ENTRYPOINT ["dotnet", "OmniReserve.Api.dll"]
