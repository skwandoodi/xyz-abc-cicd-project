# Task 3: package the WAR into a Tomcat server image
FROM tomcat:9.0-jdk17-temurin
LABEL maintainer="Lambert Mbunya" project="XYZ/ABC Technologies CI/CD"
# Remove the default Tomcat apps and deploy our WAR as the root application
RUN rm -rf /usr/local/tomcat/webapps/*
COPY target/xyz-abc-app.war /usr/local/tomcat/webapps/ROOT.war
EXPOSE 8080
CMD ["catalina.sh", "run"]
