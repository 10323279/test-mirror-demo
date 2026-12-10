# sdhmdifsv01（10.2.3.221）

| 項目 | 内容 |
|---|---|
| 用途 | MD 基幹クラウド　IFサーバ |
| OS | CentOS Linux 7.9.2009 |
| 環境 | GCP data-aggregation-prod |
| 採取日 | 2026-10-03 |
| 採取方式 | SSH（root・IAP 経由）・**本番への書き込みなし** |
| 収録ファイル数 | 19055 |

## アプリケーション

| 本番アプリパス | 区分 | 実行形態 | GitLab（溯源） | 判定 |
|---|---|---|---|---|
| `/opt/TCMD` | JOB | ジョブ(Hinemos/cron/SQL Agent) | 未特定 | 未特定 |
| `/home/manager/gcloud-syukei` | シェル | シェル/常駐プロセス | 未特定 | 未特定 |
| `/home/manager/gcloud-sdk` | シェル | シェル/常駐プロセス | project-trial/fresh-definite-number-system/seikapi-batch（固有 3 本 / 7 本中） | 候補（内容一致） |
| `/home/manager/netlog` | シェル | シェル/常駐プロセス | 未特定 | 未特定 |
| `コンテナ cloud-syukei:/usr/local/bin` | シェル | Docker | 未特定 | 未特定 |

## 注意

- GCP には同じ名前・同じ IP のインスタンスが別にある（ステージングの複製・移行先の検証機）。ここにあるのは**本番プロジェクト（data-aggregation-prod）の機械**から採ったもの
- パスワード等の値は `__REDACTED__` に置換済み（詳細は上位の README）

## 2026-10-03 の見直し

索引の判定を直した（名前にドットが入る SMART のスクリプトと拡張子の無い SQL を「データ」と誤っていた。TBL・LV・FTP 等の中のデータはファイル単位で外す）。

追加 4 本:

| 本番のパス | 本数 |
|---|---|
| `/home/tcmd` | 4 |
