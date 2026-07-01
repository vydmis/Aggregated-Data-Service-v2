FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /app

# Copy csproj and restore as distinct layers
COPY AggregatedDataService.sln .
COPY AggregatedDataService/*.csproj ./AggregatedDataService/
COPY AggregatedDataDomain/*.csproj ./AggregatedDataDomain/
COPY AggregatedDataInfrastructure/*.csproj ./AggregatedDataInfrastructure/

# Changing to folder where .sln was copied to 
WORKDIR /app

# Restore nuget packages
RUN dotnet restore

# Copy all the rest files
WORKDIR /app
COPY AggregatedDataService/. ./AggregatedDataService/
COPY AggregatedDataDomain/. ./AggregatedDataDomain/
COPY AggregatedDataInfrastructure/. ./AggregatedDataInfrastructure/

# Copy everything else and build
WORKDIR /app/AggregatedDataService
RUN dotnet publish -c Release -o out

# Build runtime image
FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS runtime
WORKDIR /app

ARG API_KEY
ARG UC_KEY
ARG UC_KEY_UVIT
ARG UC_KEY_PRN
ARG UC_KEY_PAW
ARG UC_KEY_LHP

ENV API_KEY=${API_KEY}
ENV UC_KEY=${UC_KEY}
ENV UC_KEY_UVIT=${UC_KEY_UVIT}
ENV UC_KEY_PRN=${UC_KEY_PRN}
ENV UC_KEY_PAW=${UC_KEY_PAW}
ENV UC_KEY_LHP=${UC_KEY_LHP}

COPY --from=build /app/AggregatedDataService/out ./

ENTRYPOINT ["dotnet", "AggregatedDataService.dll"]