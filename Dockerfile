FROM --platform=$BUILDPLATFORM mcr.microsoft.com/dotnet/sdk:10.0 AS build-env
WORKDIR /App

COPY . ./
ARG TARGETARCH
RUN dotnet restore -a $TARGETARCH
RUN dotnet publish -a $TARGETARCH -c Release -o out

FROM mcr.microsoft.com/dotnet/aspnet:10.0
WORKDIR /App
COPY --from=build-env /App/out .
# /App/data is a volume, so keep the bundled translations outside it and
# install them on every start. Files from the image replace copies of the
# same name in the volume; other translations there are left alone.
COPY data/translations/ /App/bundled-translations/
EXPOSE 8080
CMD ["/bin/sh", "-c", "mkdir -p data/translations && cp -f bundled-translations/*.json data/translations/; exec ./CarCareTracker"]
