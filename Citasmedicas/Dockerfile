# Etapa 1: Compilar el JAR con Maven Wrapper y Java 21
FROM eclipse-temurin:21-jdk-alpine AS build
WORKDIR /app

COPY mvnw pom.xml ./
COPY .mvn .mvn
RUN chmod +x mvnw && ./mvnw -B dependency:go-offline

COPY src src
RUN ./mvnw -B clean package -DskipTests

# Etapa 2: Imagen ligera de ejecucion para Render
FROM eclipse-temurin:21-jre-alpine
WORKDIR /app

COPY --from=build /app/target/*.jar app.jar

EXPOSE 8080

# Limite de memoria pensado para el plan gratuito de Render (512 MB RAM)
ENTRYPOINT ["java", "-Xmx384m", "-jar", "app.jar"]
