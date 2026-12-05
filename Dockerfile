# Back-end GAKKI STORE - salve este arquivo em backend/Dockerfile

# Etapa 1: gera o .jar
FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /app
COPY pom.xml .
COPY src ./src
RUN mvn -B clean package -Dmaven.test.skip=true

# Etapa 2: executa
FROM eclipse-temurin:21-jre
WORKDIR /app
COPY --from=build /app/target/gakki-store-0.0.1-SNAPSHOT.jar app.jar
ENV TZ=America/Sao_Paulo
EXPOSE 8080
ENTRYPOINT ["java", "-XX:MaxRAMPercentage=70", "-jar", "app.jar"]
