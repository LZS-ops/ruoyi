# 阶段1：构建jar包（用maven镜像，自带Java环境）
FROM maven:3-eclipse-temurin-17 AS build
# 设置工作目录
WORKDIR /app
# 复制所有源码到容器（注意这里改为 COPY）
COPY . .
# 打包（跳过测试，加速构建）
RUN mvn clean package -DskipTests

# 阶段2：运行jar包（用轻量的jdk镜像）
FROM eclipse-temurin:17-jre-alpine
# 设置工作目录
WORKDIR /opt/ruoyi
# 创建config目录
RUN mkdir -p /opt/ruoyi/config
# 从构建阶段复制jar包到运行阶段
COPY --from=build /app/ruoyi-admin/target/ruoyi-admin.jar ./ruoyi-admin.jar
COPY --from=build /app/ruoyi-admin/src/main/resources/*.yml /opt/ruoyi/config/
# 暴露端口（容器内端口）
EXPOSE 8080
# 启动命令
ENTRYPOINT ["java", "-jar", "ruoyi-admin.jar", "--spring.config.location=/opt/ruoyi/config/"]
