FROM nginx:1.19.10-alpine

# Copy HTML file to nginx default location
COPY index.html /usr/share/nginx/html/

# Expose port 80
EXPOSE 80

# Start nginx
CMD ["nginx", "-g", "daemon off;"]
