FROM maven:3.9.11-eclipse-temurin-21@sha256:6fdc855a6ed81d288ca7ca37ac6ff5e9308b612485c0801d70b25a858c83d237 AS build
WORKDIR /workspace
COPY pom.xml .
COPY src ./src
RUN mvn -B -DskipTests package

FROM eclipse-temurin:21-jre@sha256:deee19a121792ea973a52def16ed7c845f981a594df0d6a2720023b0d1ea256b
WORKDIR /app
COPY --from=build --chown=10001:10001 /workspace/target/lms-backend-0.1.0-SNAPSHOT.jar /app/app.jar
COPY --chown=10001:10001 certs/rds-global-bundle.pem /app/certs/rds-global-bundle.pem
ENV SERVER_PORT=8080
EXPOSE 8080
USER 10001:10001
STOPSIGNAL SIGTERM
ENTRYPOINT ["java", "-XX:MaxRAMPercentage=75.0", "-jar", "/app/app.jar"]
