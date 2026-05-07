FROM amazoncorretto:17-alpine
WORKDIR /app
ARG JAR_FILE=target/*.jar
COPY ${JAR_FILE} app.jar
RUN ls
EXPOSE 8080
ENTRYPOINT ["java","-jar","app.jar"]