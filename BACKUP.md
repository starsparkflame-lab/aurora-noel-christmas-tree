# 部署备份 · 极光圣诞（Aurora Noël）

本仓库是极光圣诞站点的完整源码备份，同时记录线上部署方式。

- 项目说明：极光雪夜 3D 圣诞树，摄像头手势控制、回忆相册、定制祝福，纯静态、可离线运行
- 线上地址：已部署到自有服务器（域名略）
- 备份时间：2026-12-04

> 仅作个人部署备份使用。

## 目录结构

```
index.html                 单页入口（Vite 构建产物，相对路径引用）
assets/                    打包后的 JS / CSS
mediapipe/hands/           手势识别模型（wasm 5.9MB + 5.8MB、tflite 2MB、data 4.2MB）
audio/                     背景音乐 mp3
fonts/                     字体 woff2
camera-test.html           上游自带的摄像头自检页
tree-morph.html            上游附带的形态演示页
serve.mjs                  本地静态服务器（Node 18+）
```

全部资源本地化，**不依赖任何 CDN**。

## 线上怎么部署的（Ubuntu + nginx）

站点目录：

```bash
sudo mkdir -p /var/www/aurora
sudo tar xzf aurora-site.tar.gz -C /var/www/aurora
sudo chown -R www-data:www-data /var/www/aurora
```

nginx vhost（`/etc/nginx/sites-available/aurora`）：

```nginx
server {
    listen 80;
    server_name <你的域名>;

    root /var/www/aurora;
    index index.html;
    client_max_body_size 50m;

    gzip on;
    gzip_comp_level 6;
    gzip_min_length 1024;
    gzip_vary on;
    gzip_proxied any;
    gzip_types text/plain text/css application/json application/javascript
               text/javascript application/wasm image/svg+xml;

    location = /index.html { add_header Cache-Control "no-cache, must-revalidate"; }

    location ~* \.wasm$ {
        types { application/wasm wasm; }
        default_type application/wasm;
        expires 30d;
        add_header Cache-Control "public, max-age=2592000, immutable";
    }

    location ~* \.(?:js|mjs|css|woff2?)$ {
        types { application/javascript js mjs; text/css css; font/woff2 woff2; }
        default_type application/octet-stream;
        expires 30d;
        add_header Cache-Control "public, max-age=2592000, immutable";
    }

    location ~* \.(?:mp3|data|tflite|binarypb|png|jpg|jpeg|svg|ico)$ {
        add_header Accept-Ranges bytes;
        expires 30d;
        add_header Cache-Control "public, max-age=2592000";
    }

    location / { try_files $uri $uri/ /index.html; }
}
```

启用并重载：

```bash
sudo ln -sfn /etc/nginx/sites-available/aurora /etc/nginx/sites-enabled/aurora
sudo nginx -t && sudo systemctl reload nginx
```

## 本地跑起来

```bash
node serve.mjs          # 或 npx serve .
# 打开 http://127.0.0.1:5173
```

注意：摄像头手势必须走 `http://localhost` 或 https，`file://` 打开浏览器不给摄像头。

## 使用要点

- 首屏是「点击任意处 · 进入璀璨圣诞树」，不点只会看到极光开场
- 手势：开启「手势控制」并允许摄像头，食指当作光标，张掌/捏合触发星光
- 音乐、主色、粒子数、祝福语都能在「圣诞布置 / 定制祝福」里改（存在浏览器本地）
