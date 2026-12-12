FROM nginx:1.27-alpine

# Remove default Nginx welcome page
RUN rm -rf /usr/share/nginx/html/*

# Copy all TemplateMo 550 Highway static assets into Nginx web root
COPY . /usr/share/nginx/html

# Remove DevOps config files from the served web directory
RUN rm -rf /usr/share/nginx/html/Dockerfile \
           /usr/share/nginx/html/Jenkinsfile \
           /usr/share/nginx/html/k8s \
           /usr/share/nginx/html/.git

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]