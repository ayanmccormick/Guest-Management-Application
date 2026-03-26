# ---------- 1) BUILD STAGE ----------
# This stage compiles your Java/Spring app into a single .jar file.

FROM maven:3.9-eclipse-temurin-17 AS build

# Sets the working folder inside the container to /app
WORKDIR /app

# Copy the Maven project file first (helps Docker cache dependencies)
COPY pom.xml .

# Copy the Maven wrapper + Maven config (if they exist in your project)
COPY mvnw .
COPY .mvn .mvn

RUN chmod +x mvnw

# Download dependencies now (so future rebuilds are faster)
RUN ./mvnw -q -DskipTests dependency:go-offline

# Now copy the actual source code
COPY src src

# Build the app into a runnable .jar (tests skipped to speed up builds)
RUN ./mvnw -q -DskipTests package


# ---------- 2) RUN STAGE ----------
# This stage runs the compiled .jar using a smaller Java runtime image.

FROM eclipse-temurin:17-jre

# Sets the working folder inside the container to /app
WORKDIR /app

# Copy ONLY the built jar from the build stage into this smaller image
COPY --from=build /app/target/*.jar app.jar

# Tell Docker "this container listens on port 8080"
EXPOSE 8080

# Start the Spring Boot app
ENTRYPOINT ["java", "-jar", "app.jar"]
