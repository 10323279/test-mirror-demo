# sdhaggifs01（10.2.3.230）

| 項目 | 内容 |
|---|---|
| 用途 | 集計サーバ クラウドIFサーバ |
| OS | CentOS Linux 7.9.2009 |
| 環境 | GCP data-aggregation-prod |
| 採取日 | 2026-10-03 |
| 採取方式 | SSH（root・IAP 経由）・**本番への書き込みなし** |
| 収録ファイル数 | 2765 |

## アプリケーション

| 本番アプリパス | 区分 | 実行形態 | GitLab（溯源） | 判定 |
|---|---|---|---|---|
| `/home/creat` | JOB | ジョブ(Hinemos/cron/SQL Agent) | project-trial/md/syukei（固有 5 本 / 5 本中） | 候補（内容一致） |
| `/home/SMART_TRIAL` | シェル | シェル/常駐プロセス | 未特定 | 未特定 |
| `/home/SMART` | シェル | シェル/常駐プロセス | 未特定 | 未特定 |
| `/home/trial/public_html/MISYUKIN` | シェル | Apache(httpd) | 未特定 | 未特定 |
| `/home/trial/public_html/EDISYSTEM` | シェル | Apache(httpd) | 未特定 | 未特定 |
| `/home/trial/public_html/URE_CHECK` | JOB | Apache(httpd) + ジョブ(Hinemos/cron/SQL Agent) | 未特定 | 未特定 |
| `/home/trial/public_html/FCKIKAN` | シェル | Apache(httpd) | 未特定 | 未特定 |
| `/home/trial/public_html/REBATEMANAGE` | シェル | Apache(httpd) | 未特定 | 未特定 |
| `コンテナ cloud-image:/usr/local/bin` | シェル | Docker | 未特定 | 未特定 |
| `コンテナ fcuser:/usr/local/bin` | シェル | Docker | 未特定 | 未特定 |
| `コンテナ jihaif:/home/SMART_TRIAL` | シェル | Docker | 未特定 | 未特定 |
| `コンテナ jihaif:/home/SMART` | シェル | Docker | 未特定 | 未特定 |
| `コンテナ jihaif:/home/trial/public_html/JIHA` | シェル | Docker + Apache(httpd) | project-trial/autoorder/jihaif（固有 9 本 / 11 本中） | 候補（内容一致） |
| `コンテナ jihaif:/usr/local/bin` | シェル | Docker | 未特定 | 未特定 |
| `コンテナ jihaif:/home/SCRIPT` | シェル | Docker | 未特定 | 未特定 |
| `コンテナ jihaif:/home/trial/public_html/SMARTDOCKER` | シェル | Docker + Apache(httpd) | 未特定 | 未特定 |

## 注意

- GCP には同じ名前・同じ IP のインスタンスが別にある（ステージングの複製・移行先の検証機）。ここにあるのは**本番プロジェクト（data-aggregation-prod）の機械**から採ったもの
- パスワード等の値は `__REDACTED__` に置換済み（詳細は上位の README）

## 2026-10-03 の見直し

索引の判定を直した（名前にドットが入る SMART のスクリプトと拡張子の無い SQL を「データ」と誤っていた。TBL・LV・FTP 等の中のデータはファイル単位で外す）。

追加 691 本:

| 本番のパス | 本数 |
|---|---|
| `/ETLCOMMON` | 162 |
| `（単位外）` | 97 |
| `/PACER` | 81 |
| `/SYUKEI6` | 75 |
| `/JANDELETE` | 63 |
| `/SMASTER1` | 57 |
| `/RCV` | 43 |
| `/SYUKEI1` | 36 |
| `/SYUKEI3` | 24 |
| `/MASTER` | 19 |
| `/BAIHEN` | 16 |
| `/home/trial/APDATA` | 11 |
| `/home/trial/public_html/SHELL` | 4 |
| `/SYUKEI2` | 3 |

削除 20 本（データ・退避など。ソースではない）。
