locals {
  web2_user_data = replace(
    replace(
      file("${path.module}/web2-user-data.sh"),
      "__NGINX_MAIN_BASE64__",
      filebase64("${path.module}/web2-nginx-main.conf")
    ),
    "__NGINX_SITE_BASE64__",
    filebase64("${path.module}/web2-nginx.conf")
  )
}
