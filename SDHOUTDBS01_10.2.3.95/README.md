# SDHOUTDBS01（10.2.3.95）

| 項目 | 内容 |
|---|---|
| 用途 | 基幹外部システム用 DB/APサーバ（未収金・仕入売上） |
| OS | CentOS release 6.7 |
| 環境 | オンプレ仮想 |
| 採取日 | 2026-09-30 |
| 採取方式 | SSH（root・ssh-rsa 互換）・**本番への書き込みなし** |
| 収録ファイル数 | 159 |

## アプリケーション

| 本番アプリパス | 区分 | 実行形態 | GitLab（溯源） | 判定 |
|---|---|---|---|---|
| `/usr/local/apache-tomcat-7.0.65/webapps/JDevSchedule` | アプリケーション | Tomcat | 未特定 | 未特定 |
| `/usr/local/apache-tomcat-7.0.65/webapps/GetSlipNoWSMD` | アプリケーション | Tomcat | 未特定 | 未特定 |
| `/home/manager` | シェル | シェル/常駐プロセス | 未特定 | 未特定 |
| `/usr/local/apache-tomcat-7.0.65/webapps/OCOM` | アプリケーション | Tomcat | 未特定 | 未特定 |
| `/usr/local/apache-tomcat-7.0.65/webapps/misyukin` | アプリケーション | Tomcat | 未特定 | 未特定 |
| `/usr/local/apache-tomcat-7.0.65/webapps/salepurchase` | アプリケーション | Tomcat | 未特定 | 未特定 |
| `/usr/local/apache-tomcat-7.0.65/webapps/testAPI` | アプリケーション | Tomcat | 未特定 | 未特定 |
| `/usr/local/apache-tomcat-7.0.65/webapps/yokomo` | アプリケーション | Tomcat | 未特定 | 未特定 |

## 注意

- Tomcat 7.0.65 の業務アプリ 7 本を補足採取で回収

- パスワード等の値は `__REDACTED__` に置換済み（詳細は上位の README）
